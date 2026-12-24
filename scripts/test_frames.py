import frames


def png_chunk(kind, payload):
    return len(payload).to_bytes(4, "big") + kind + payload + b"\x00\x00\x00\x00"


def test_without_metadata_chunks_drops_orientation_and_keeps_pixels():
    signature = b"\x89PNG\r\n\x1a\n"
    header = png_chunk(b"IHDR", b"h" * 13)
    pixels = png_chunk(b"IDAT", b"pixels")
    end = png_chunk(b"IEND", b"")
    tagged = signature + header + png_chunk(b"eXIf", b"rotate") + png_chunk(b"iTXt", b"xmp") + pixels + end

    assert frames.without_metadata_chunks(tagged) == signature + header + pixels + end


def test_changed_channels_is_zero_for_identical_pixels():
    assert frames.changed_channels(bytes([10, 20, 30, 40]), bytes([10, 20, 30, 40])) == 0


def test_changed_channels_ignores_differences_at_the_floor():
    first = bytes([100, 100, 100, 100])
    second = bytes([100 + frames.CHANNEL_DIFFERENCE_FLOOR, 100, 100, 100])

    assert frames.changed_channels(first, second) == 0


def test_changed_channels_counts_each_channel_past_the_floor():
    assert frames.changed_channels(bytes([0, 0, 0, 0]), bytes([255, 0, 255, 0])) == 2


def test_changed_channels_treats_a_size_change_as_fully_changed():
    assert frames.changed_channels(bytes([1, 2]), bytes([1, 2, 3])) == 3


def test_classify_marks_a_frame_without_a_baseline_as_new():
    assert frames.classify(None) == "new"


def test_classify_flags_a_single_changed_letter():
    one_letter_of_text = 900

    assert frames.classify(one_letter_of_text) == "changed"


def test_classify_separates_changed_from_unchanged_at_the_limit():
    assert frames.classify(frames.CHANGED_CHANNEL_LIMIT) == "unchanged"
    assert frames.classify(frames.CHANGED_CHANNEL_LIMIT + 1) == "changed"


def test_classify_tolerates_motion_up_to_the_frame_allowance():
    assert frames.classify(frames.CHANGED_CHANNEL_LIMIT + 500, motion_allowance=500) == "unchanged"
    assert frames.classify(frames.CHANGED_CHANNEL_LIMIT + 501, motion_allowance=500) == "changed"


def test_selected_for_approval_skips_unchanged_frames():
    entry = {"status": "unchanged", "appearance": "light", "name": "a.jpg"}

    assert not frames.selected_for_approval(entry, set())


def test_selected_for_approval_takes_everything_when_no_names_are_given():
    entry = {"status": "changed", "appearance": "light", "name": "a.jpg"}

    assert frames.selected_for_approval(entry, set())


def test_selected_for_approval_takes_only_named_frames():
    named = {"status": "changed", "appearance": "light", "name": "a.jpg"}
    other = {"status": "new", "appearance": "dark", "name": "a.jpg"}

    assert frames.selected_for_approval(named, {"light/a.jpg"})
    assert not frames.selected_for_approval(other, {"light/a.jpg"})


def test_capture_jobs_give_every_appearance_its_own_simulators():
    jobs = frames.capture_jobs(simulators_per_appearance=2)

    assert [(job["appearance"], job["shard"], job["shard_count"]) for job in jobs] == [
        ("light", 0, 2), ("light", 1, 2), ("dark", 0, 2), ("dark", 1, 2),
    ]
    assert len({job["simulator"] for job in jobs}) == 4


def test_simulator_identifier_finds_an_available_simulator_by_name():
    devices = {
        "runtime": [
            {"name": "Frame Walk 1", "udid": "gone", "isAvailable": False},
            {"name": "Frame Walk 1", "udid": "ready", "isAvailable": True},
        ]
    }

    assert frames.simulator_identifier("Frame Walk 1", devices) == "ready"
    assert frames.simulator_identifier("Frame Walk 2", devices) is None


def test_merged_catalogue_joins_the_parts_each_simulator_wrote():
    assert frames.merged_catalogue([[{"file": "a.png"}], [{"file": "b.png"}]]) == [{"file": "a.png"}, {"file": "b.png"}]


def test_removed_entries_reports_approved_frames_that_were_not_captured(tmp_path, monkeypatch):
    monkeypatch.setattr(frames, "APPROVED_DIR", tmp_path)
    (tmp_path / "light").mkdir()
    (tmp_path / "light" / "kept.jpg").touch()
    (tmp_path / "light" / "dropped.jpg").touch()

    removed = frames.removed_entries("light", {"kept.jpg"})

    assert [(entry["name"], entry["status"]) for entry in removed] == [("dropped.jpg", "removed")]


def test_capture_jobs_name_simulators_after_the_given_prefix():
    jobs = frames.capture_jobs(simulators_per_appearance=1, simulator_name_prefix="Route A")

    assert [job["simulator"] for job in jobs] == ["Route A 1", "Route A 2"]
