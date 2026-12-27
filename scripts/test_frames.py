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


def test_xcode_environment_points_every_child_at_xcode_even_without_developer_dir():
    environment = frames.xcode_environment({"PATH": "/usr/bin", "HOME": "/Users/someone"})

    assert environment["DEVELOPER_DIR"] == frames.DEVELOPER_DIR
    assert environment["PATH"].split(":") == [frames.XCODE_TOOLS_DIR, "/usr/bin"]
    assert environment["HOME"] == "/Users/someone"


def test_xcode_environment_adds_the_variables_of_one_command():
    environment = frames.xcode_environment({"PATH": "/usr/bin"}, {"TEST_RUNNER_FRAME_WALK_SHARD": "0/2"})

    assert environment["TEST_RUNNER_FRAME_WALK_SHARD"] == "0/2"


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


FRAME_HEIGHT = 460
PAPER = (196, 231, 255)
INDICATOR = (82, 97, 107)


def bitmap_of(rows):
    width = len(rows[0])
    header = bytearray(54)
    header[0:2] = b"BM"
    header[10:14] = (54).to_bytes(4, "little")
    header[18:22] = width.to_bytes(4, "little", signed=True)
    header[22:26] = len(rows).to_bytes(4, "little", signed=True)
    header[28:30] = (24).to_bytes(2, "little")
    padding = bytes(-width * 3 % 4)
    stored_bottom_up = b"".join(b"".join(bytes(pixel) for pixel in row) + padding for row in reversed(rows))
    return bytes(header) + stored_bottom_up


def frame_with_bar(columns, rows=range(445, 451), colour=INDICATOR):
    picture = [[PAPER] * frames.FRAME_WIDTH for _ in range(FRAME_HEIGHT)]
    for row in rows:
        for column in columns:
            picture[row][column] = colour
    return bitmap_of(picture)


def test_brightness_reader_reads_a_pixel_by_column_and_row_from_the_top():
    brightness = frames.brightness_reader(frame_with_bar(range(371, 630)))

    assert brightness(500, 447) == sum(INDICATOR) / 3
    assert brightness(500, 440) == sum(PAPER) / 3


def test_shows_home_indicator_finds_the_dark_bar_on_light_paper():
    assert frames.shows_home_indicator(frame_with_bar(range(371, 630)))


def test_shows_home_indicator_finds_a_light_bar_on_dark_paper():
    dark_paper = [[(20, 24, 30)] * frames.FRAME_WIDTH for _ in range(FRAME_HEIGHT)]
    for row in range(445, 451):
        for column in range(371, 630):
            dark_paper[row][column] = (200, 200, 200)

    assert frames.shows_home_indicator(bitmap_of(dark_paper))


def test_shows_home_indicator_is_false_for_plain_paper():
    assert not frames.shows_home_indicator(frame_with_bar(range(0)))


def test_shows_home_indicator_ignores_a_rule_that_runs_past_the_indicator():
    assert not frames.shows_home_indicator(frame_with_bar(range(100, 900)))


def test_shows_home_indicator_ignores_a_panel_that_covers_the_rows_around_it():
    assert not frames.shows_home_indicator(frame_with_bar(range(371, 630), rows=range(430, 460)))


DARK_PAPER = (37, 37, 37)
DARK_INDICATOR_ON_DARK_PAPER = (58, 58, 58)
TUNER_BACKDROP = (44, 44, 44)
DARK_INDICATOR_ON_TUNER_BACKDROP = (62, 62, 62)
SETTINGS_ROW = (66, 66, 66)
DARK_INDICATOR_ON_SETTINGS_ROW = (61, 61, 61)
SELECTED_PILL = (152, 152, 152)
DARK_INDICATOR_ON_SELECTED_PILL = (75, 75, 75)
GUITAR_ART = (117, 117, 117)
DARK_INDICATOR_ON_GUITAR_ART = (70, 70, 70)
CARD_SHADOW = (20, 20, 20)
CARD_RIM = (62, 62, 62)
INDICATOR_COLUMNS = range(372, 629)
INDICATOR_ROWS = range(445, 451)


def painted(picture, rows, columns, colour):
    for row in rows:
        for column in columns:
            picture[row][column] = colour
    return picture


def plain_frame(colour):
    return [[colour] * frames.FRAME_WIDTH for _ in range(FRAME_HEIGHT)]


def test_shows_home_indicator_finds_the_faint_bar_on_the_dark_paywall_paper():
    picture = painted(plain_frame(DARK_PAPER), INDICATOR_ROWS, INDICATOR_COLUMNS, DARK_INDICATOR_ON_DARK_PAPER)

    assert frames.shows_home_indicator(bitmap_of(picture))


def test_shows_home_indicator_finds_the_faint_bar_on_the_dark_tuner_backdrop():
    picture = painted(plain_frame(TUNER_BACKDROP), INDICATOR_ROWS, INDICATOR_COLUMNS, DARK_INDICATOR_ON_TUNER_BACKDROP)

    assert frames.shows_home_indicator(bitmap_of(picture))


def test_shows_home_indicator_finds_a_bar_five_levels_darker_than_a_dark_settings_row():
    picture = painted(plain_frame(SETTINGS_ROW), INDICATOR_ROWS, INDICATOR_COLUMNS, DARK_INDICATOR_ON_SETTINGS_ROW)

    assert frames.shows_home_indicator(bitmap_of(picture))


def test_shows_home_indicator_finds_a_bar_lighter_than_one_backdrop_and_darker_than_the_next():
    picture = plain_frame(SETTINGS_ROW)
    painted(picture, range(430, 456), range(0, 450), SELECTED_PILL)
    painted(picture, INDICATOR_ROWS, range(372, 450), DARK_INDICATOR_ON_SELECTED_PILL)
    painted(picture, INDICATOR_ROWS, range(450, 629), DARK_INDICATOR_ON_SETTINGS_ROW)

    assert frames.shows_home_indicator(bitmap_of(picture))


def test_shows_home_indicator_finds_a_bar_that_artwork_hides_for_a_third_of_its_length():
    picture = plain_frame(DARK_PAPER)
    painted(picture, range(400, FRAME_HEIGHT), range(500, frames.FRAME_WIDTH), GUITAR_ART)
    painted(picture, INDICATOR_ROWS, range(372, 500), DARK_INDICATOR_ON_DARK_PAPER)
    painted(picture, INDICATOR_ROWS, range(500, 629), DARK_INDICATOR_ON_GUITAR_ART)
    painted(picture, range(440, 448), range(372, 410), GUITAR_ART)
    painted(picture, range(447, 456), range(536, 568), DARK_PAPER)
    painted(picture, range(441, 447), range(596, 610), SELECTED_PILL)

    assert frames.shows_home_indicator(bitmap_of(picture))


def test_shows_home_indicator_ignores_the_shadow_under_two_dark_cards():
    picture = plain_frame((46, 46, 46))
    for card_columns in (range(406, 505), range(540, 640)):
        painted(picture, range(442, 444), card_columns, CARD_RIM)
        painted(picture, range(444, 447), card_columns, CARD_SHADOW)
        painted(picture, range(447, 448), card_columns, (35, 35, 35))
        painted(picture, range(453, 455), card_columns, CARD_RIM)

    assert not frames.shows_home_indicator(bitmap_of(picture))


def test_shows_home_indicator_ignores_a_faint_rule_that_runs_past_one_end():
    picture = painted(plain_frame(DARK_PAPER), INDICATOR_ROWS, range(372, 700), DARK_INDICATOR_ON_DARK_PAPER)

    assert not frames.shows_home_indicator(bitmap_of(picture))


def test_shows_home_indicator_ignores_a_line_of_text_on_its_rows():
    picture = plain_frame(PAPER)
    for stroke_start in range(300, 640, 9):
        painted(picture, range(444, 452), range(stroke_start, stroke_start + 3), INDICATOR)

    assert not frames.shows_home_indicator(bitmap_of(picture))


def test_jobs_that_captured_picks_the_shards_holding_the_named_frames():
    shard_files = [("light", ["a.png", "b.png"]), ("light", ["c.png"]), ("dark", ["a.png"]), ("dark", ["c.png"])]

    assert frames.jobs_that_captured({"light": ["c.png"], "dark": []}, shard_files) == [1]
    assert frames.jobs_that_captured({"light": [], "dark": []}, shard_files) == []
