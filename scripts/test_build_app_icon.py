import json
from pathlib import Path

import pytest
from PIL import Image

import build_app_icon

REPOSITORY = Path(__file__).resolve().parent.parent
ICON_SET = REPOSITORY / "audio_listen/Assets.xcassets/AppIcon.appiconset"
CORNER = (0, 0)
CENTRE = (build_app_icon.MASTER // 2, build_app_icon.MASTER // 2)
TOP_EDGE_MIDDLE = (build_app_icon.MASTER // 2, 0)
BOTTOM_EDGE_MIDDLE = (build_app_icon.MASTER // 2, build_app_icon.MASTER - 1)


@pytest.fixture
def repository_art(monkeypatch):
    monkeypatch.setattr(build_app_icon, "SRC", str(REPOSITORY / "art/app-icon.png"))


@pytest.fixture
def written_icons(repository_art, monkeypatch, tmp_path):
    monkeypatch.setattr(build_app_icon, "OUT", str(tmp_path))
    build_app_icon.main()
    return tmp_path


def test_gradient_runs_from_the_top_colour_to_the_bottom_colour():
    canvas = build_app_icon.gradient_canvas()
    assert canvas.size == (build_app_icon.MASTER, build_app_icon.MASTER)
    assert canvas.getpixel(TOP_EDGE_MIDDLE) == build_app_icon.TOP
    assert canvas.getpixel(BOTTOM_EDGE_MIDDLE) == build_app_icon.BOTTOM


def test_gradient_is_the_same_across_a_row():
    canvas = build_app_icon.gradient_canvas()
    row = build_app_icon.MASTER // 3
    assert canvas.getpixel((0, row)) == canvas.getpixel((build_app_icon.MASTER - 1, row))


def test_mac_master_has_transparent_corners_and_an_opaque_middle(repository_art):
    master = build_app_icon.rounded_master()
    assert master.mode == "RGBA"
    assert master.getpixel(CORNER)[3] == 0
    assert master.getpixel(CENTRE)[3] == 255
    assert master.getpixel(TOP_EDGE_MIDDLE)[3] == 255


def test_ios_master_is_an_opaque_square_with_the_gradient_in_its_corners(repository_art):
    master = build_app_icon.ios_master()
    assert master.mode == "RGB"
    assert master.size == (build_app_icon.MASTER, build_app_icon.MASTER)
    assert master.getpixel(CORNER) == build_app_icon.TOP[:3]


def test_guitar_is_drawn_over_the_gradient(repository_art):
    bare = build_app_icon.gradient_canvas().convert("RGB")
    with_guitar = build_app_icon.ios_master()
    assert with_guitar.tobytes() != bare.tobytes()
    assert with_guitar.getpixel(CORNER) == bare.getpixel(CORNER)


def test_main_writes_every_mac_size_at_its_own_dimensions(written_icons):
    for size in build_app_icon.MAC_SIZES:
        with Image.open(written_icons / f"icon_{size}.png") as icon:
            assert icon.size == (size, size)
            assert icon.mode == "RGBA"


def test_main_writes_the_opaque_ios_icon(written_icons):
    with Image.open(written_icons / "icon_ios_1024.png") as icon:
        assert icon.size == (build_app_icon.MASTER, build_app_icon.MASTER)
        assert icon.mode == "RGB"


def test_main_writes_every_file_the_asset_catalogue_refers_to(written_icons):
    contents = json.loads((ICON_SET / "Contents.json").read_text())
    referenced = {image["filename"] for image in contents["images"] if "filename" in image}
    assert referenced
    assert referenced <= {path.name for path in written_icons.iterdir()}
