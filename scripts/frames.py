import argparse
import html
import json
import os
import shutil
import subprocess
import sys
import tempfile
import time
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parent.parent
DEVELOPER_DIR = "/Applications/Xcode.app/Contents/Developer"
XCODE_TOOLS_DIR = f"{DEVELOPER_DIR}/usr/bin"
APPROVED_DIR = REPO_ROOT / "frames" / "approved"
WORK_DIR = REPO_ROOT / "build" / "frames"
RAW_DIR = WORK_DIR / "raw"
LATEST_DIR = WORK_DIR / "latest"
DERIVED_DATA_DIR = WORK_DIR / "derived-data"
REPORT_JSON = WORK_DIR / "report.json"
REVIEW_HTML = WORK_DIR / "review.html"
CATALOGUE_FILE = "catalogue.json"
CATALOGUE_PART_PATTERN = "catalogue*.json"
PRODUCTS_DIR = DERIVED_DATA_DIR / "Build" / "Products"
RESULTS_DIR = WORK_DIR / "results"
UI_TEST = "audio_listenUITests/FrameWalkUITests/testCaptureCatalogue"
SIMULATOR_DEVICE_TYPE = "iPhone 17 Pro"
DEFAULT_SIMULATOR_NAME_PREFIX = "Frame Walk"
DEFAULT_SIMULATORS_PER_APPEARANCE = 2
IMAGE_WORKERS = 8
APPEARANCES = ("light", "dark")
FRAME_WIDTH = 1000
JPEG_QUALITY = "82"
LANDSCAPE_ROTATION = "270"
PNG_SIGNATURE_LENGTH = 8
PNG_METADATA_CHUNKS = (b"eXIf", b"iTXt")
CHANNEL_DIFFERENCE_FLOOR = 40
CHANGED_CHANNEL_LIMIT = 60
BMP_PIXEL_OFFSET_FIELD = slice(10, 14)
BMP_WIDTH_FIELD = slice(18, 22)
BMP_HEIGHT_FIELD = slice(22, 26)
BMP_BITS_PER_PIXEL_FIELD = slice(28, 30)
BMP_ROW_ALIGNMENT_BYTES = 4
HOME_INDICATOR_ROWS = range(445, 450)
ROWS_AROUND_HOME_INDICATOR = (440, 441, 442, 443, 452, 453, 454, 455)
HOME_INDICATOR_COLUMNS = range(378, 623, 2)
COLUMNS_LEFT_OF_HOME_INDICATOR = range(346, 367, 2)
COLUMNS_RIGHT_OF_HOME_INDICATOR = range(634, 655, 2)
HOME_INDICATOR_CONTRAST = 2
HOME_INDICATOR_COLUMN_SHARE = 0.5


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


def brightness_reader(bitmap):
    width = int.from_bytes(bitmap[BMP_WIDTH_FIELD], "little", signed=True)
    signed_height = int.from_bytes(bitmap[BMP_HEIGHT_FIELD], "little", signed=True)
    bytes_per_pixel = int.from_bytes(bitmap[BMP_BITS_PER_PIXEL_FIELD], "little") // 8
    row_length = -(-width * bytes_per_pixel // BMP_ROW_ALIGNMENT_BYTES) * BMP_ROW_ALIGNMENT_BYTES
    first_pixel = int.from_bytes(bitmap[BMP_PIXEL_OFFSET_FIELD], "little")
    rows_run_bottom_up = signed_height > 0

    def brightness(column, row_from_top):
        stored_row = abs(signed_height) - 1 - row_from_top if rows_run_bottom_up else row_from_top
        start = first_pixel + stored_row * row_length + column * bytes_per_pixel
        return sum(bitmap[start : start + 3]) / 3

    return brightness


def shows_home_indicator(bitmap):
    brightness = brightness_reader(bitmap)

    def holds_a_bar(column):
        bar = [brightness(column, row) for row in HOME_INDICATOR_ROWS]
        around = [brightness(column, row) for row in ROWS_AROUND_HOME_INDICATOR]
        lighter_than_all_around = min(bar) > max(around) + HOME_INDICATOR_CONTRAST
        darker_than_all_around = max(bar) < min(around) - HOME_INDICATOR_CONTRAST
        return lighter_than_all_around or darker_than_all_around

    def mostly_holds_a_bar(columns):
        return sum(1 for column in columns if holds_a_bar(column)) >= HOME_INDICATOR_COLUMN_SHARE * len(columns)

    bar_runs_past_the_indicator = mostly_holds_a_bar(COLUMNS_LEFT_OF_HOME_INDICATOR) or mostly_holds_a_bar(
        COLUMNS_RIGHT_OF_HOME_INDICATOR
    )
    return mostly_holds_a_bar(HOME_INDICATOR_COLUMNS) and not bar_runs_past_the_indicator


def jobs_that_captured(frame_names_by_appearance, shard_files_by_job):
    return [
        job_index
        for job_index, (appearance, files) in enumerate(shard_files_by_job)
        if set(files) & set(frame_names_by_appearance.get(appearance, ()))
    ]


def classify(changed_channel_count):
    if changed_channel_count is None:
        return "new"
    return "changed" if changed_channel_count > CHANGED_CHANNEL_LIMIT else "unchanged"


def selected_for_approval(entry, requested_names):
    if entry["status"] == "unchanged":
        return False
    return not requested_names or f'{entry["appearance"]}/{entry["name"]}' in requested_names


def _sips(*arguments):
    result = subprocess.run(["sips", *arguments], capture_output=True, text=True)
    if result.returncode != 0:
        raise SystemExit(f"sips {' '.join(arguments)} failed: {result.stderr}")


def _bitmap(image_path, scratch_dir):
    bitmap_path = Path(scratch_dir) / f"{image_path.parent.name}-{image_path.stem}.bmp"
    _sips("-s", "format", "bmp", str(image_path), "--out", str(bitmap_path))
    return bitmap_path.read_bytes()


def _pixels(image_path, scratch_dir):
    bitmap = _bitmap(image_path, scratch_dir)
    return bitmap[int.from_bytes(bitmap[BMP_PIXEL_OFFSET_FIELD], "little") :]


def xcode_environment(inherited, extra=None):
    return {
        **inherited,
        "DEVELOPER_DIR": DEVELOPER_DIR,
        "PATH": os.pathsep.join([XCODE_TOOLS_DIR, inherited.get("PATH", "")]),
        **(extra or {}),
    }


def _run(command, extra_environment=None):
    return subprocess.run(
        command, cwd=REPO_ROOT, env=xcode_environment(os.environ, extra_environment), capture_output=True, text=True
    )


def _simctl(*arguments):
    result = _run(["xcrun", "simctl", *arguments])
    if result.returncode != 0:
        raise SystemExit(f"simctl {' '.join(arguments)} failed: {result.stderr}")
    return result.stdout


def capture_jobs(simulators_per_appearance, simulator_name_prefix=DEFAULT_SIMULATOR_NAME_PREFIX):
    return [
        {
            "simulator": f"{simulator_name_prefix} {appearance_index * simulators_per_appearance + shard + 1}",
            "appearance": appearance,
            "shard": shard,
            "shard_count": simulators_per_appearance,
        }
        for appearance_index, appearance in enumerate(APPEARANCES)
        for shard in range(simulators_per_appearance)
    ]


def simulator_identifier(name, devices_by_runtime):
    matches = [
        device["udid"]
        for devices in devices_by_runtime.values()
        for device in devices
        if device["name"] == name and device["isAvailable"]
    ]
    return matches[0] if matches else None


def _prepared_simulator(job, restart):
    devices = json.loads(_simctl("list", "devices", "--json"))["devices"]
    identifier = simulator_identifier(job["simulator"], devices)
    if identifier is None:
        identifier = _simctl("create", job["simulator"], SIMULATOR_DEVICE_TYPE).strip()
    elif restart:
        _run(["xcrun", "simctl", "shutdown", identifier])
    _simctl("bootstatus", identifier, "-b")
    _simctl("ui", identifier, "appearance", job["appearance"])
    return identifier


def _build_for_testing():
    command = [
        "xcodebuild", "build-for-testing",
        "-project", "audio_listen.xcodeproj",
        "-scheme", "audio_listen",
        "-destination", "generic/platform=iOS Simulator",
        "-derivedDataPath", str(DERIVED_DATA_DIR),
        "-skipPackagePluginValidation",
        "-skipMacroValidation",
    ]
    for stale in PRODUCTS_DIR.glob("*.xctestrun"):
        stale.unlink()
    result = _run(command)
    test_runs = list(PRODUCTS_DIR.glob("*.xctestrun"))
    if result.returncode != 0 or len(test_runs) != 1:
        errors = [line for line in result.stdout.splitlines() if "error:" in line]
        raise SystemExit(f"Build for the frame walk failed (xcodebuild exit {result.returncode}):\n" + "\n".join(errors or result.stdout.splitlines()[-15:]))
    return test_runs[0]


def _walk(job, test_run, only_scenarios, restart_simulator):
    identifier = _prepared_simulator(job, restart_simulator)
    result_bundle = RESULTS_DIR / f'{job["appearance"]}-{job["shard"]}.xcresult'
    shutil.rmtree(result_bundle, ignore_errors=True)
    command = [
        "xcodebuild", "test-without-building",
        "-xctestrun", str(test_run),
        "-destination", f"platform=iOS Simulator,id={identifier}",
        "-resultBundlePath", str(result_bundle),
        f"-only-testing:{UI_TEST}",
        "-parallel-testing-enabled", "NO",
    ]
    environment = {
        "TEST_RUNNER_FRAME_WALK_DIR": str(RAW_DIR),
        "TEST_RUNNER_FRAME_WALK_APPEARANCE": job["appearance"],
        "TEST_RUNNER_FRAME_WALK_SHARD": f'{job["shard"]}/{job["shard_count"]}',
        "TEST_RUNNER_FRAME_WALK_ONLY": ",".join(only_scenarios),
    }
    result = _run(command, environment)
    problems = [line for line in result.stdout.splitlines() if "stopped early" in line or "error:" in line]
    if result.returncode == 0 and not problems:
        return None
    tail = result.stdout.splitlines()[-15:] + result.stderr.splitlines()[-15:]
    return f'{job["simulator"]} ({job["appearance"]}) failed, xcodebuild exit {result.returncode}:\n' + "\n".join(problems or tail)


def _walk_all(jobs, test_run, only_scenarios, restart_simulators):
    with ThreadPoolExecutor(max_workers=len(jobs)) as pool:
        walks = pool.map(lambda job: _walk(job, test_run, only_scenarios, restart_simulators), jobs)
        failures = [failure for failure in walks if failure]
    if failures:
        raise SystemExit("Frame walk failed:\n" + "\n\n".join(failures))


def _frames_showing_home_indicator():
    with tempfile.TemporaryDirectory() as scratch_dir, ThreadPoolExecutor(max_workers=IMAGE_WORKERS) as pool:
        frames = sorted(LATEST_DIR.glob("*/*.jpg"))
        verdicts = pool.map(lambda frame: shows_home_indicator(_bitmap(frame, scratch_dir)), frames)
        offenders = [frame for frame, shows_it in zip(frames, verdicts) if shows_it]
    return {
        appearance: [frame.with_suffix(".png").name for frame in offenders if frame.parent.name == appearance]
        for appearance in APPEARANCES
    }


def _shard_files(job):
    part = RAW_DIR / job["appearance"] / f'catalogue-{job["shard"]}.json'
    return job["appearance"], [record["file"] for record in json.loads(part.read_text())]


def capture(simulators_per_appearance, simulator_name_prefix, only_scenarios):
    for stale_dir in (RAW_DIR, RESULTS_DIR):
        shutil.rmtree(stale_dir, ignore_errors=True)
    RAW_DIR.mkdir(parents=True)
    test_run = _build_for_testing()
    jobs = capture_jobs(simulators_per_appearance, simulator_name_prefix)
    _walk_all(jobs, test_run, only_scenarios, restart_simulators=False)
    normalise(RAW_DIR)
    spoiled = jobs_that_captured(_frames_showing_home_indicator(), [_shard_files(job) for job in jobs])
    if not spoiled:
        return
    _walk_all([jobs[index] for index in spoiled], test_run, only_scenarios, restart_simulators=True)
    normalise(RAW_DIR)
    still_spoiled = _frames_showing_home_indicator()
    if any(still_spoiled.values()):
        raise SystemExit(
            "The simulator drew the home indicator over these frames, again after a restart, "
            f"although the app asks for it to be hidden: {still_spoiled}"
        )


def merged_catalogue(parts):
    return [record for part in parts for record in part]


def _normalise_frame(source, target_dir):
    upright = target_dir / source.name
    upright.write_bytes(without_metadata_chunks(source.read_bytes()))
    _sips("-r", LANDSCAPE_ROTATION, str(upright))
    _sips("--resampleWidth", str(FRAME_WIDTH), str(upright))
    _sips("-s", "format", "jpeg", "-s", "formatOptions", JPEG_QUALITY, str(upright), "--out", str(upright.with_suffix(".jpg")))
    upright.unlink()


def normalise(raw_dir):
    shutil.rmtree(LATEST_DIR, ignore_errors=True)
    for appearance in APPEARANCES:
        source_dir = Path(raw_dir) / appearance
        target_dir = LATEST_DIR / appearance
        target_dir.mkdir(parents=True)
        parts = [json.loads(part.read_text()) for part in sorted(source_dir.glob(CATALOGUE_PART_PATTERN))]
        if not parts:
            raise SystemExit(f"No catalogue was written to {source_dir}; the {appearance} walk did not run")
        (target_dir / CATALOGUE_FILE).write_text(json.dumps(merged_catalogue(parts)))
        with ThreadPoolExecutor(max_workers=IMAGE_WORKERS) as pool:
            list(pool.map(lambda source: _normalise_frame(source, target_dir), sorted(source_dir.glob("*.png"))))


def _compared(appearance, record, scratch_dir):
    name = Path(record["file"]).with_suffix(".jpg").name
    latest = LATEST_DIR / appearance / name
    approved = APPROVED_DIR / appearance / name
    difference = None
    if approved.exists():
        difference = changed_channels(_pixels(approved, scratch_dir), _pixels(latest, scratch_dir))
    return {
        "appearance": appearance,
        "name": name,
        "scenario": record["scenario"],
        "frame": record["frame"],
        "expect": record["expect"],
        "status": classify(difference),
        "changedChannels": difference,
        "latest": str(latest),
        "approved": str(approved) if approved.exists() else None,
    }


def removed_entries(appearance, captured_names):
    approved_dir = APPROVED_DIR / appearance
    return [
        {
            "appearance": appearance, "name": orphan.name, "scenario": orphan.stem, "frame": "",
            "expect": "", "status": "removed", "changedChannels": None, "latest": None,
            "approved": str(orphan),
        }
        for orphan in (sorted(approved_dir.glob("*.jpg")) if approved_dir.exists() else [])
        if orphan.name not in captured_names
    ]


def compare(whole_catalogue_was_captured):
    entries = []
    with tempfile.TemporaryDirectory() as scratch_dir, ThreadPoolExecutor(max_workers=IMAGE_WORKERS) as pool:
        for appearance in APPEARANCES:
            records = json.loads((LATEST_DIR / appearance / CATALOGUE_FILE).read_text())
            compared = list(pool.map(lambda record: _compared(appearance, record, scratch_dir), records))
            entries.extend(compared)
            if whole_catalogue_was_captured:
                entries.extend(removed_entries(appearance, {entry["name"] for entry in compared}))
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
    parser.add_argument(
        "--simulators-per-appearance",
        type=int,
        default=DEFAULT_SIMULATORS_PER_APPEARANCE,
        help="How many simulators share the scenarios of each appearance",
    )
    parser.add_argument(
        "--simulator-prefix",
        default=DEFAULT_SIMULATOR_NAME_PREFIX,
        help="Simulators are named '<prefix> 1', '<prefix> 2'...; give each checkout its own prefix to capture side by side",
    )
    parser.add_argument(
        "--only",
        default="",
        metavar="SCENARIO,SCENARIO",
        help="Capture and compare only these scenarios; frames of other scenarios are left alone",
    )
    parser.add_argument("--raw-dir", help="Use frames already captured in this folder and skip the simulator run")
    parser.add_argument(
        "--approve",
        nargs="*",
        metavar="APPEARANCE/FRAME.jpg",
        help="Accept the named frames as approved; with no names, accept every new, changed and removed frame",
    )
    options = parser.parse_args(arguments)

    only_scenarios = [name for name in options.only.split(",") if name]
    started = time.monotonic()
    if options.raw_dir:
        normalise(options.raw_dir)
    else:
        capture(options.simulators_per_appearance, options.simulator_prefix, only_scenarios)
    entries = compare(whole_catalogue_was_captured=not only_scenarios)
    REPORT_JSON.write_text(json.dumps(entries, indent=2))
    write_review_page(entries)
    needs_review = [entry for entry in entries if entry["status"] != "unchanged"]
    for entry in needs_review:
        print(f'{entry["status"]:9} {entry["appearance"]}/{entry["name"]}  {entry["expect"]}')
    print(
        f"{len(entries)} frames, {len(needs_review)} need review, {time.monotonic() - started:.0f} s. "
        f"Report: {REPORT_JSON}  Page: {REVIEW_HTML}"
    )
    if options.approve is not None:
        accepted = approve(entries, set(options.approve))
        print(f"Approved {len(accepted)} frames into {APPROVED_DIR}")
        return 0
    return 1 if needs_review else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
