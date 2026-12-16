"""Static project-scope checks for the Phase 1.5 Bazaar vertical slice.

This is not a substitute for Godot import/runtime, visual QA or Android device testing.
"""
from pathlib import Path
import configparser
import re
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]
CONFIG = configparser.ConfigParser(interpolation=None, delimiters=("=",), comment_prefixes=(";", "#"))

EXPECTED_SCRIPTS = {
    "scripts/gameplay/market.gd",
    "scripts/app/style.gd",
    "scripts/app/main.gd",
    "scripts/collectibles/coin.gd",
    "scripts/gameplay/prototype_run.gd",
    "scripts/gameplay/level_controller.gd",
    "scripts/gameplay/bazaar_vertical_slice.gd",
    "scripts/obstacles/hazard.gd",
    "scripts/player/player_controller.gd",
    "scripts/player/player_visual.gd",
    "tests/test_bazaar_vertical_slice.gd",
    "tests/test_physics_interpolation.gd",
    "tests/test_auto_run.gd",
    "tests/test_failure_restart.gd",
    "tests/test_jump.gd",
    "tests/validate_documentation.py",
    "tests/validate_skeleton.py",
}
EXPECTED_SCENES = {
    "scenes/app/main.tscn",
    "scenes/collectibles/coin.tscn",
    "scenes/gameplay/prototype_run.tscn",
    "scenes/gameplay/failure_prototype.tscn",
    "scenes/gameplay/failure_world.tscn",
    "scenes/gameplay/bazaar_world.tscn",
    "scenes/gameplay/bazaar_vertical_slice.tscn",
    "scenes/obstacles/hazard.tscn",
    "scenes/obstacles/market_hazard.tscn",
    "scenes/obstacles/hanging_hazard.tscn",
    "scenes/obstacles/hanging_hazard.tscn",
    "scenes/player/player.tscn",
}
EXPECTED_ART = {
    "assets/characters/hero_torso.svg",
    "assets/characters/hero_leg.svg",
    "assets/characters/hero_arm.svg",
    "assets/characters/hero_scarf.svg",
    "assets/collectibles/coin.svg",
    "assets/environments/bazaar_panorama.svg",
    "assets/environments/finish_gate.svg",
    "assets/obstacles/crate.svg",
    "assets/obstacles/spike_hazard.svg",
}

def rel_files(folder: str, suffix: str) -> set[str]:
    return {p.relative_to(ROOT).as_posix() for p in (ROOT / folder).rglob("*") if p.is_file() and p.suffix == suffix}

def validate() -> None:
    project_text = (ROOT / "project.godot").read_text(encoding="utf-8")
    CONFIG.read_string("[format]\n" + project_text)
    assert CONFIG["format"]["config_version"] == "5"
    expected = {
        "application": {"config/name": '"HAFT KOOCHEH"', "run/main_scene": '"res://scenes/app/main.tscn"'},
        "display": {"window/size/viewport_width": "1280", "window/size/viewport_height": "720", "window/stretch/mode": '"canvas_items"', "window/stretch/aspect": '"keep"', "window/handheld/orientation": "0"},
        "physics": {"common/physics_ticks_per_second": "60", "common/physics_interpolation": "true"},
        "rendering": {"renderer/rendering_method": '"gl_compatibility"', "renderer/rendering_method.mobile": '"gl_compatibility"'},
    }
    for section, values in expected.items():
        for key, value in values.items():
            assert CONFIG[section][key] == value, (section, key, CONFIG[section][key])

    actual_code = {p.relative_to(ROOT).as_posix() for p in ROOT.rglob("*") if p.is_file() and p.suffix in {".gd", ".py"} and not {".git", ".godot", "__pycache__"}.intersection(p.relative_to(ROOT).parts)}
    assert actual_code == EXPECTED_SCRIPTS
    assert rel_files("scenes", ".tscn") == EXPECTED_SCENES
    assert rel_files("assets", ".svg") == EXPECTED_ART
    assert rel_files("assets", ".webp") == {"assets/characters/hero_atlas.webp"}
    assert not any(p.is_file() and p.suffix in {".tres", ".cs", ".csproj"} for p in ROOT.rglob("*"))
    assert not (ROOT / "export_presets.cfg").exists()
    assert "[autoload]" not in project_text

    for asset in EXPECTED_ART:
        ET.parse(ROOT / asset)
    atlas_bytes = (ROOT / "assets/characters/hero_atlas.webp").read_bytes()
    assert atlas_bytes[:4] == b"RIFF" and atlas_bytes[8:12] == b"WEBP"
    assert atlas_bytes[12:16] == b"VP8X"
    atlas_width = 1 + int.from_bytes(atlas_bytes[24:27], "little")
    atlas_height = 1 + int.from_bytes(atlas_bytes[27:30], "little")
    assert (atlas_width, atlas_height) == (384, 80)

    for scene in EXPECTED_SCENES:
        text = (ROOT / scene).read_text(encoding="utf-8")
        for resource in re.findall(r'path="res://([^"]+)"', text):
            assert (ROOT / resource).is_file(), (scene, resource)

    main = (ROOT / "scenes/app/main.tscn").read_text(encoding="utf-8")
    assert 'text = "هفت‌کوچه"' in main and 'name="PlayButton"' in main
    player = (ROOT / "scenes/player/player.tscn").read_text(encoding="utf-8")
    assert 'type="CharacterBody2D"' in player and 'type="RectangleShape2D"' in player
    assert 'size = Vector2(32, 48)' in player and 'name="VisualRig"' in player
    assert 'script = ExtResource("1_player")' in player

    world = (ROOT / "scenes/gameplay/bazaar_world.tscn").read_text(encoding="utf-8")
    assert world.count('instance=ExtResource("3_coin")') == 8
    assert world.count('instance=ExtResource("2_hazard")') == 2
    assert all(f'name="Ground0{i}"' in world for i in range(1, 5))
    assert all(f'name="Gap0{i}Void"' in world for i in range(1, 4))
    assert 'name="Finish"' in world
    assert 'size = Vector2(1000, 80)' in world

    visual = (ROOT / "scripts/player/player_visual.gd").read_text(encoding="utf-8")
    for marker in ["AnimatedSprite2D", "_build_sprite_frames", "AtlasTexture", "&\"run\"", "_on_jumped", "_on_landed", "Tween.TRANS_QUAD"]:
        assert marker in visual
    player_controller = (ROOT / "scripts/player/player_controller.gd").read_text(encoding="utf-8")
    configure = player_controller.split("func configure", 1)[1].split("func freeze_on_failure", 1)[0]
    assert "reset_physics_interpolation()" in configure
    market_script = (ROOT / "scripts/gameplay/market.gd").read_text(encoding="utf-8")
    assert "Engine.get_physics_interpolation_fraction()" in market_script
    assert "lerpf(previous_player_x, current_player_x, alpha)" in market_script
    assert "Vector2(render_player_x, 599)" in market_script

    market = (ROOT / "scripts/gameplay/market.gd").read_text(encoding="utf-8")
    for route_contract in ["const END := 18000.0", "const GAPS := [", "const CRATES := [", "const TRAPS := [", "const CEILINGS := [", "const JUMP_CUES := [", "const COIN_POSITIONS := [", "_build_hanging_hazards()", "_draw_far_city", "_draw_mid_bazaar", "_draw_story_landmarks"]:
        assert route_contract in market, route_contract
    hanging = (ROOT / "scenes/obstacles/hanging_hazard.tscn").read_text(encoding="utf-8")
    assert 'type="Area2D"' in hanging and 'path="res://scripts/obstacles/hazard.gd"' in hanging
    shell = (ROOT / "scripts/gameplay/bazaar_vertical_slice.gd").read_text(encoding="utf-8")
    assert 'از ۳۶' in shell and "Route.CEILINGS" in shell

    market = (ROOT / "scripts/gameplay/market.gd").read_text(encoding="utf-8")
    for route_contract in ["const END := 18000.0", "const GAPS := [", "const CRATES := [", "const TRAPS := [", "const CEILINGS := [", "const JUMP_CUES := [", "const COIN_POSITIONS := [", "_build_hanging_hazards()", "_draw_far_city", "_draw_mid_bazaar", "_draw_story_landmarks"]:
        assert route_contract in market, route_contract
    hanging = (ROOT / "scenes/obstacles/hanging_hazard.tscn").read_text(encoding="utf-8")
    assert 'type="Area2D"' in hanging and 'path="res://scripts/obstacles/hazard.gd"' in hanging
    shell = (ROOT / "scripts/gameplay/bazaar_vertical_slice.gd").read_text(encoding="utf-8")
    assert 'از ۳۶' in shell and "Route.CEILINGS" in shell

    coin = (ROOT / "scripts/collectibles/coin.gd").read_text(encoding="utf-8")
    assert "signal collected" in coin and "body.is_in_group(\"player\")" in coin

    print("PASS: pinned Godot project settings, expected scripts/scenes/assets, SVG XML, scene resource references")
    print("PASS: player collider remains 32x48; Bazaar world starts with 4 authored ground runs, 2 hazards, 8 optional coins and a finish gate")
    print("PASS: six-frame hero atlas is wired to run/jump/land animations with presentation-only squash/stretch")
    print("LIMIT: static validation only; Godot import, rendered gameplay, Android export and physical-device QA are separate gates")

if __name__ == "__main__":
    validate()
