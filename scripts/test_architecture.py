from pathlib import Path

import pytest

APP_SOURCES = Path(__file__).resolve().parent.parent / "audio_listen"
ALLOWED_DOMAIN_IMPORTS = {"Foundation", "Combine"}
AUDIO_ENGINE_MODULES = {"AudioKit", "SoundpipeAudioKit"}
VIEW_MODULES = {"SwiftUI", "UIKit", "AppKit", "Charts"}
STORE_MODULES = {"StoreKit"}


def imports_by_file(layer):
    files = sorted((APP_SOURCES / layer).rglob("*.swift"))
    assert files, f"no Swift files found in layer {layer}"
    return {
        path.relative_to(APP_SOURCES): {
            line.split()[1] for line in path.read_text().splitlines() if line.startswith("import ")
        }
        for path in files
    }


def offenders(layer, is_forbidden):
    return {
        str(path): sorted(module for module in modules if is_forbidden(module))
        for path, modules in imports_by_file(layer).items()
        if any(is_forbidden(module) for module in modules)
    }


def test_domain_depends_only_on_foundation_and_combine():
    assert offenders("Domain", lambda module: module not in ALLOWED_DOMAIN_IMPORTS) == {}


@pytest.mark.parametrize("layer", ["Infrastructure", "DI"])
def test_layers_below_presentation_do_not_import_view_frameworks(layer):
    assert offenders(layer, lambda module: module in VIEW_MODULES) == {}


def test_presentation_does_not_reach_the_audio_engine_directly():
    assert offenders("Presentation", lambda module: module in AUDIO_ENGINE_MODULES) == {}


def test_presentation_does_not_reach_the_store_directly():
    assert offenders("Presentation", lambda module: module in STORE_MODULES) == {}
