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


def test_changed_fraction_is_zero_for_identical_pixels():
    assert frames.changed_fraction(bytes([10, 20, 30, 40]), bytes([10, 20, 30, 40])) == 0.0


def test_changed_fraction_ignores_differences_below_the_floor():
    first = bytes([100, 100, 100, 100])
    second = bytes([100 + frames.CHANNEL_DIFFERENCE_FLOOR, 100, 100, 100])

    assert frames.changed_fraction(first, second) == 0.0


def test_changed_fraction_counts_channels_past_the_floor():
    first = bytes([0, 0, 0, 0])
    second = bytes([255, 0, 0, 0])

    assert frames.changed_fraction(first, second) == 0.25


def test_changed_fraction_treats_a_size_change_as_fully_changed():
    assert frames.changed_fraction(bytes([1, 2]), bytes([1, 2, 3])) == 1.0


def test_classify_marks_a_frame_without_a_baseline_as_new():
    assert frames.classify(None) == "new"


def test_classify_separates_changed_from_unchanged_at_the_threshold():
    assert frames.classify(frames.CHANGED_FRACTION_THRESHOLD) == "unchanged"
    assert frames.classify(frames.CHANGED_FRACTION_THRESHOLD * 2) == "changed"
