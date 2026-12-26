import pytest

import walkthroughs

CATALOGUE_SOURCE = """
    static let walkthroughs: [Walkthrough] = [
        Walkthrough(name: "first-launch", fixture: recorded(startingTab: nil), steps: [
            .pause(read)
        ]),
        Walkthrough(
            name: "path-session",
            fixture: recorded(progress: .pathStarted),
            steps: []
        )
    ]
"""


def test_declared_names_reads_every_walkthrough_in_order():
    assert walkthroughs.declared_names(CATALOGUE_SOURCE) == ["first-launch", "path-session"]


def test_selected_names_is_everything_when_nothing_is_asked_for():
    assert walkthroughs.selected_names(["a", "b"], "") == ["a", "b"]


def test_selected_names_keeps_the_declared_order():
    assert walkthroughs.selected_names(["a", "b", "c"], "c,a") == ["a", "c"]


def test_selected_names_refuses_a_name_the_catalogue_does_not_declare():
    with pytest.raises(SystemExit, match="no walkthroughs named nope"):
        walkthroughs.selected_names(["a", "b"], "a,nope")


def test_recording_command_asks_for_h264_into_the_given_file():
    command = walkthroughs.recording_command("ABC-123", "/tmp/out/first-launch-sideways.mp4")

    assert command == [
        "xcrun", "simctl", "io", "ABC-123", "recordVideo", "--codec", "h264", "--force",
        "/tmp/out/first-launch-sideways.mp4",
    ]


def test_still_times_are_spread_inside_the_video():
    assert walkthroughs.still_times(duration_seconds=30, count=5) == [5, 10, 15, 20, 25]


def test_duration_verdict_accepts_the_agreed_range_only():
    assert walkthroughs.duration_problem("a", 20) is None
    assert walkthroughs.duration_problem("a", 60) is None
    assert "19" in walkthroughs.duration_problem("a", 19)
    assert "61" in walkthroughs.duration_problem("a", 61)


def test_app_is_running_only_when_the_app_itself_is_listed():
    running = "71198\t0\tUIKitApplication:com.example.app[0482][rb-legacy]\n"
    only_the_test_runner = "71200\t0\tUIKitApplication:com.example.app.uitests.xctrunner[0483][rb-legacy]\n"

    assert walkthroughs.app_is_running(running, "com.example.app")
    assert not walkthroughs.app_is_running(only_the_test_runner, "com.example.app")
