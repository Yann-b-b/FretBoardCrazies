import argparse
import concurrent.futures
import os
import re
import shutil
import signal
import subprocess
import sys
import time
from pathlib import Path

import frames

CATALOGUE_SWIFT = frames.REPO_ROOT / "audio_listenUITests" / "Frames" / "WalkthroughCatalogue.swift"
VIDEO_TOOL = Path(__file__).resolve().parent / "video_tool.swift"
OUTPUT_DIR = frames.REPO_ROOT / "build" / "walkthroughs"
STILLS_DIR = OUTPUT_DIR / "stills"
RESULTS_DIR = OUTPUT_DIR / "results"
UI_TEST = "audio_listenUITests/WalkthroughUITests/testPerformWalkthrough"
DEFAULT_SIMULATOR_NAME = "Walkthrough 1"
APPEARANCE = "light"
NAME_PATTERN = re.compile(r'Walkthrough\(\s*name:\s*"([^"]+)"')
RECORDING_STARTED_MARK = "Recording started"
RECORDER_START_TIMEOUT_SECONDS = 30
RECORDER_STOP_TIMEOUT_SECONDS = 60
SHORTEST_SECONDS = 20
LONGEST_SECONDS = 60
STILLS_PER_VIDEO = 6
APP_BUNDLE_IDENTIFIER = "com.yannbaglinbunod.fretboardmastery"
APP_LAUNCH_TIMEOUT_SECONDS = 180
APP_LAUNCH_POLL_SECONDS = 0.2


def declared_names(catalogue_source):
    return NAME_PATTERN.findall(catalogue_source)


def selected_names(declared, comma_separated_only):
    asked_for = [name for name in comma_separated_only.split(",") if name]
    unknown = sorted(set(asked_for) - set(declared))
    if unknown:
        raise SystemExit(f"The catalogue has no walkthroughs named {', '.join(unknown)}")
    return [name for name in declared if not asked_for or name in asked_for]


def recording_command(simulator_identifier, video_path):
    return ["xcrun", "simctl", "io", simulator_identifier, "recordVideo", "--codec", "h264", "--force", str(video_path)]


def still_times(duration_seconds, count):
    return [duration_seconds * (index + 1) / (count + 1) for index in range(count)]


def duration_problem(name, duration_seconds):
    if SHORTEST_SECONDS <= duration_seconds <= LONGEST_SECONDS:
        return None
    return f"{name} lasts {duration_seconds:.0f} s; a walkthrough runs {SHORTEST_SECONDS} to {LONGEST_SECONDS} s"


def app_is_running(launchctl_listing, bundle_identifier=APP_BUNDLE_IDENTIFIER):
    return f"UIKitApplication:{bundle_identifier}[" in launchctl_listing


def _wait_for_app_launch(simulator_identifier, performance):
    deadline = time.monotonic() + APP_LAUNCH_TIMEOUT_SECONDS
    while time.monotonic() < deadline and not performance.done():
        listing = frames._run(["xcrun", "simctl", "spawn", simulator_identifier, "launchctl", "list"]).stdout
        if app_is_running(listing):
            return
        time.sleep(APP_LAUNCH_POLL_SECONDS)
    failure = performance.result() if performance.done() else None
    raise SystemExit(failure or "The app did not launch for the walkthrough")


def _started_recorder(simulator_identifier, video_path):
    recorder = subprocess.Popen(
        recording_command(simulator_identifier, video_path),
        env=frames.xcode_environment(os.environ),
        stderr=subprocess.PIPE,
        text=True,
    )
    deadline = time.monotonic() + RECORDER_START_TIMEOUT_SECONDS
    while time.monotonic() < deadline:
        line = recorder.stderr.readline()
        if RECORDING_STARTED_MARK in line:
            return recorder
        if recorder.poll() is not None:
            break
    recorder.kill()
    raise SystemExit(f"The simulator recorder did not start for {video_path}")


def _finalised(recorder, video_path):
    recorder.send_signal(signal.SIGINT)
    try:
        recorder.wait(timeout=RECORDER_STOP_TIMEOUT_SECONDS)
    except subprocess.TimeoutExpired:
        recorder.kill()
        raise SystemExit(f"The simulator recorder did not finish writing {video_path}")
    if not video_path.exists() or video_path.stat().st_size == 0:
        raise SystemExit(f"The simulator recorder left no video at {video_path}")


def _perform(name, test_run, simulator_identifier):
    result_bundle = RESULTS_DIR / f"{name}.xcresult"
    shutil.rmtree(result_bundle, ignore_errors=True)
    command = [
        "xcodebuild", "test-without-building",
        "-xctestrun", str(test_run),
        "-destination", f"platform=iOS Simulator,id={simulator_identifier}",
        "-resultBundlePath", str(result_bundle),
        f"-only-testing:{UI_TEST}",
        "-parallel-testing-enabled", "NO",
    ]
    result = frames._run(command, {"TEST_RUNNER_WALKTHROUGH_NAME": name})
    if result.returncode == 0:
        return None
    problems = [line for line in result.stdout.splitlines() if "error:" in line]
    return f"Walkthrough {name} failed, xcodebuild exit {result.returncode}:\n" + "\n".join(problems or result.stdout.splitlines()[-15:])


def _video_tool(*arguments):
    result = frames._run(["xcrun", "swift", str(VIDEO_TOOL), *[str(argument) for argument in arguments]])
    if result.returncode != 0:
        raise SystemExit(f"video_tool {' '.join(str(argument) for argument in arguments)} failed:\n{result.stderr}")
    return result.stdout.strip()


def record(name, test_run, simulator_identifier):
    sideways = OUTPUT_DIR / f"{name}-sideways.mp4"
    upright = OUTPUT_DIR / f"{name}.mp4"
    frames._run(["xcrun", "simctl", "terminate", simulator_identifier, APP_BUNDLE_IDENTIFIER])
    with concurrent.futures.ThreadPoolExecutor(max_workers=1) as executor:
        performance = executor.submit(_perform, name, test_run, simulator_identifier)
        _wait_for_app_launch(simulator_identifier, performance)
        recorder = _started_recorder(simulator_identifier, sideways)
        failure = performance.result()
    _finalised(recorder, sideways)
    if failure:
        raise SystemExit(failure)
    upright.unlink(missing_ok=True)
    duration = float(_video_tool("upright", sideways, upright))
    sideways.unlink()
    stills_dir = STILLS_DIR / name
    shutil.rmtree(stills_dir, ignore_errors=True)
    stills_dir.mkdir(parents=True)
    _video_tool("stills", upright, stills_dir, *still_times(duration, STILLS_PER_VIDEO))
    return upright, duration, stills_dir


def main(arguments):
    parser = argparse.ArgumentParser(description="Record the walkthrough catalogue as videos of the running app.")
    parser.add_argument("--only", default="", metavar="NAME,NAME", help="Record only these walkthroughs")
    parser.add_argument("--simulator-name", default=DEFAULT_SIMULATOR_NAME, help="The simulator to record on; it is created when missing")
    options = parser.parse_args(arguments)

    names = selected_names(declared_names(CATALOGUE_SWIFT.read_text()), options.only)
    OUTPUT_DIR.mkdir(parents=True, exist_ok=True)
    RESULTS_DIR.mkdir(parents=True, exist_ok=True)
    test_run = frames._build_for_testing()
    simulator_identifier = frames._prepared_simulator({"simulator": options.simulator_name, "appearance": APPEARANCE}, restart=False)
    problems = []
    for name in names:
        video, duration, stills_dir = record(name, test_run, simulator_identifier)
        print(f"{video}  {duration:.0f} s  stills in {stills_dir}")
        problem = duration_problem(name, duration)
        if problem:
            problems.append(problem)
    for problem in problems:
        print(problem)
    print(f"{len(names)} walkthroughs recorded into {OUTPUT_DIR}, {len(problems)} outside the agreed length")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
