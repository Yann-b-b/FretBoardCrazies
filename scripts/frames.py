import argparse
import html
import json
import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parent.parent
DEVELOPER_DIR = "/Applications/Xcode.app/Contents/Developer"
APPROVED_DIR = REPO_ROOT / "frames" / "approved"
WORK_DIR = REPO_ROOT / "build" / "frames"
RAW_DIR = WORK_DIR / "raw"
LATEST_DIR = WORK_DIR / "latest"
DERIVED_DATA_DIR = WORK_DIR / "derived-data"
REPORT_JSON = WORK_DIR / "report.json"
REVIEW_HTML = WORK_DIR / "review.html"
CATALOGUE_FILE = "catalogue.json"
APPEARANCES = ("light", "dark")
FRAME_WIDTH = 1000
JPEG_QUALITY = "82"
LANDSCAPE_ROTATION = "270"
PNG_SIGNATURE_LENGTH = 8
PNG_METADATA_CHUNKS = (b"eXIf", b"iTXt")
CHANNEL_DIFFERENCE_FLOOR = 40
CHANGED_CHANNEL_LIMIT = 60
BMP_PIXEL_OFFSET_FIELD = slice(10, 14)


def without_metadata_chunks(png_bytes):
    kept = [png_bytes[:PNG_SIGNATURE_LENGTH]]
    position = PNG_SIGNATURE_LENGTH
    while position < len(png_bytes):
        length = int.from_bytes(png_bytes[position : position + 4], "big")
        chunk_end = position + 12 + length
        if png_bytes[position + 4 : position + 8] not in PNG_METADATA_CHUNKS:
            kept.append(png_bytes[position:chunk_end])
        position = chunk_end
    return b"".join(kept)


def changed_channels(first_pixels, second_pixels):
    if len(first_pixels) != len(second_pixels):
        return max(len(first_pixels), len(second_pixels))
    return sum(1 for first, second in zip(first_pixels, second_pixels) if abs(first - second) > CHANNEL_DIFFERENCE_FLOOR)


def classify(changed_channel_count, motion_allowance=0):
    if changed_channel_count is None:
        return "new"
    return "changed" if changed_channel_count > CHANGED_CHANNEL_LIMIT + motion_allowance else "unchanged"


def selected_for_approval(entry, requested_names):
    if entry["status"] == "unchanged":
        return False
    return not requested_names or f'{entry["appearance"]}/{entry["name"]}' in requested_names


def _sips(*arguments):
    result = subprocess.run(["sips", *arguments], capture_output=True, text=True)
    if result.returncode != 0:
        raise SystemExit(f"sips {' '.join(arguments)} failed: {result.stderr}")


def _pixels(image_path, scratch_dir):
    bitmap_path = Path(scratch_dir) / f"{image_path.parent.name}-{image_path.stem}.bmp"
    _sips("-s", "format", "bmp", str(image_path), "--out", str(bitmap_path))
    bitmap = bitmap_path.read_bytes()
    return bitmap[int.from_bytes(bitmap[BMP_PIXEL_OFFSET_FIELD], "little") :]


def capture(simulator_name):
    shutil.rmtree(RAW_DIR, ignore_errors=True)
    RAW_DIR.mkdir(parents=True)
    command = [
        "xcodebuild", "test",
        "-project", "audio_listen.xcodeproj",
        "-scheme", "audio_listen",
        "-destination", f"platform=iOS Simulator,name={simulator_name}",
        "-derivedDataPath", str(DERIVED_DATA_DIR),
        "-only-testing:audio_listenUITests/FrameWalkUITests",
        "-parallel-testing-enabled", "NO",
        "-skipPackagePluginValidation",
        "-skipMacroValidation",
    ]
    environment = {**os.environ, "DEVELOPER_DIR": DEVELOPER_DIR, "TEST_RUNNER_FRAME_WALK_DIR": str(RAW_DIR)}
    result = subprocess.run(command, cwd=REPO_ROOT, env=environment, capture_output=True, text=True)
    problems = [line for line in result.stdout.splitlines() if "stopped early" in line or "error:" in line]
    if result.returncode != 0 or problems:
        tail = result.stdout.splitlines()[-15:] + result.stderr.splitlines()[-15:]
        raise SystemExit(f"Frame walk failed (xcodebuild exit {result.returncode}):\n" + "\n".join(problems or tail))


def normalise(raw_dir):
    shutil.rmtree(LATEST_DIR, ignore_errors=True)
    for appearance in APPEARANCES:
        source_dir = Path(raw_dir) / appearance
        target_dir = LATEST_DIR / appearance
        target_dir.mkdir(parents=True)
        shutil.copy(source_dir / CATALOGUE_FILE, target_dir / CATALOGUE_FILE)
        for source in sorted(source_dir.glob("*.png")):
            upright = target_dir / source.name
            upright.write_bytes(without_metadata_chunks(source.read_bytes()))
            _sips("-r", LANDSCAPE_ROTATION, str(upright))
            _sips("--resampleWidth", str(FRAME_WIDTH), str(upright))
            _sips("-s", "format", "jpeg", "-s", "formatOptions", JPEG_QUALITY, str(upright), "--out", str(upright.with_suffix(".jpg")))
            upright.unlink()


def compare():
    entries = []
    with tempfile.TemporaryDirectory() as scratch_dir:
        for appearance in APPEARANCES:
            records = json.loads((LATEST_DIR / appearance / CATALOGUE_FILE).read_text())
            captured = set()
            for record in records:
                name = Path(record["file"]).with_suffix(".jpg").name
                captured.add(name)
                latest = LATEST_DIR / appearance / name
                approved = APPROVED_DIR / appearance / name
                difference = None
                if approved.exists():
                    difference = changed_channels(_pixels(approved, scratch_dir), _pixels(latest, scratch_dir))
                entries.append({
                    "appearance": appearance,
                    "name": name,
                    "scenario": record["scenario"],
                    "frame": record["frame"],
                    "expect": record["expect"],
                    "status": classify(difference, record.get("motionAllowance", 0)),
                    "changedChannels": difference,
                    "latest": str(latest),
                    "approved": str(approved) if approved.exists() else None,
                })
            approved_dir = APPROVED_DIR / appearance
            for orphan in sorted(approved_dir.glob("*.jpg")) if approved_dir.exists() else []:
                if orphan.name not in captured:
                    entries.append({
                        "appearance": appearance, "name": orphan.name, "scenario": orphan.stem, "frame": "",
                        "expect": "", "status": "removed", "changedChannels": None, "latest": None,
                        "approved": str(orphan),
                    })
    return entries


def write_review_page(entries):
    rows = []
    for entry in entries:
        images = "".join(
            f'<figure><img src="{html.escape(Path(path).as_uri())}"><figcaption>{label}</figcaption></figure>'
            for label, path in (("Approved", entry["approved"]), ("Latest", entry["latest"]))
            if path
        )
        rows.append(
            f'<section class="{entry["status"]}"><h2>{html.escape(entry["appearance"])} · '
            f'{html.escape(entry["scenario"])} · {html.escape(entry["frame"])} '
            f'<span>{entry["status"]}</span></h2><p>{html.escape(entry["expect"])}</p>'
            f'<div class="pair">{images}</div></section>'
        )
    REVIEW_HTML.write_text(
        "<!doctype html><meta charset='utf-8'><title>Frame review</title><style>"
        "body{font:15px -apple-system,sans-serif;margin:24px;background:#f4f1ea;color:#222}"
        "section{margin-bottom:32px}h2{font-size:16px;margin:0 0 4px}"
        "span{font-size:12px;padding:2px 8px;border-radius:9px;background:#ddd;margin-left:8px}"
        ".new span,.changed span,.removed span{background:#d8481f;color:#fff}"
        ".pair{display:flex;gap:12px}figure{margin:0;flex:1}img{width:100%;border-radius:8px}"
        "figcaption{font-size:12px;color:#666}p{margin:0 0 8px;color:#555}"
        "</style><h1>Frame review</h1>" + "".join(rows)
    )


def approve(entries, requested_names):
    accepted = [entry for entry in entries if selected_for_approval(entry, requested_names)]
    for entry in accepted:
        if entry["status"] == "removed":
            Path(entry["approved"]).unlink()
        else:
            target = APPROVED_DIR / entry["appearance"] / entry["name"]
            target.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy(entry["latest"], target)
    return accepted


def main(arguments):
    parser = argparse.ArgumentParser(description="Capture the frame catalogue and compare it with the approved frames.")
    parser.add_argument("--simulator", default="iPhone 17 Pro", help="Simulator to capture on")
    parser.add_argument("--raw-dir", help="Use frames already captured in this folder and skip the simulator run")
    parser.add_argument(
        "--approve",
        nargs="*",
        metavar="APPEARANCE/FRAME.jpg",
        help="Accept the named frames as approved; with no names, accept every new, changed and removed frame",
    )
    options = parser.parse_args(arguments)

    if not options.raw_dir:
        capture(options.simulator)
    normalise(options.raw_dir or RAW_DIR)
    entries = compare()
    REPORT_JSON.write_text(json.dumps(entries, indent=2))
    write_review_page(entries)
    needs_review = [entry for entry in entries if entry["status"] != "unchanged"]
    for entry in needs_review:
        print(f'{entry["status"]:9} {entry["appearance"]}/{entry["name"]}  {entry["expect"]}')
    print(f"{len(entries)} frames, {len(needs_review)} need review. Report: {REPORT_JSON}  Page: {REVIEW_HTML}")
    if options.approve is not None:
        accepted = approve(entries, set(options.approve))
        print(f"Approved {len(accepted)} frames into {APPROVED_DIR}")
        return 0
    return 1 if needs_review else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
