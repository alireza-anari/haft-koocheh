"""Validate canonical design contracts and Phase 1.5 implementation scope."""
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
CORE_DOCS = ["GDD.md", "GAMEPLAY_ARCHITECTURE.md", "PLAYER_MOVEMENT_SPEC.md", "ASSET_GUIDE.md", "LEVEL_DESIGN_SPEC.md"]

EXPECTED_SCRIPTS = {
    "scripts/gameplay/market.gd",
    "scripts/app/style.gd",
    "scripts/app/main.gd", "scripts/collectibles/coin.gd",
    "scripts/gameplay/prototype_run.gd", "scripts/gameplay/level_controller.gd",
    "scripts/gameplay/bazaar_vertical_slice.gd", "scripts/obstacles/hazard.gd",
    "scripts/player/player_controller.gd", "scripts/player/player_visual.gd",
    "tests/test_auto_run.gd", "tests/test_failure_restart.gd", "tests/test_jump.gd",
    "tests/test_bazaar_vertical_slice.gd", "tests/test_physics_interpolation.gd", "tests/validate_documentation.py", "tests/validate_skeleton.py",
}
EXPECTED_SCENES = {
    "scenes/app/main.tscn", "scenes/collectibles/coin.tscn",
    "scenes/gameplay/prototype_run.tscn", "scenes/gameplay/failure_prototype.tscn",
    "scenes/gameplay/failure_world.tscn", "scenes/gameplay/bazaar_world.tscn",
    "scenes/gameplay/bazaar_vertical_slice.tscn", "scenes/obstacles/hazard.tscn",
    "scenes/obstacles/market_hazard.tscn", "scenes/obstacles/hanging_hazard.tscn", "scenes/player/player.tscn",
}
EXPECTED_ASSETS = {
    "assets/characters/hero_torso.svg", "assets/characters/hero_leg.svg",
    "assets/characters/hero_arm.svg", "assets/characters/hero_scarf.svg",
    "assets/collectibles/coin.svg", "assets/environments/bazaar_panorama.svg",
    "assets/environments/finish_gate.svg", "assets/obstacles/crate.svg",
    "assets/obstacles/spike_hazard.svg",
}

def source_paths() -> set[str]:
    return {p.relative_to(ROOT).as_posix() for p in ROOT.rglob("*") if p.is_file() and not {".git", ".godot", "__pycache__"}.intersection(p.relative_to(ROOT).parts)}

def validate() -> None:
    docs = {n: (ROOT / "docs" / n).read_text(encoding="utf-8") for n in CORE_DOCS}
    assert all(len(t.splitlines()) >= 70 for t in docs.values()), "Incomplete core document"
    local_links = 0
    external_links = 0
    for md in [ROOT / "README.md", *sorted((ROOT / "docs").glob("*.md"))]:
        for target in re.findall(r"\[[^\]]+\]\(([^)]+)\)", md.read_text(encoding="utf-8")):
            if re.match(r"https?://", target):
                external_links += 1
                continue
            path = target.partition("#")[0]
            resolved = (md.parent / path).resolve() if path else md
            assert resolved.is_relative_to(ROOT) and resolved.is_file(), (md.name, target)
            local_links += 1

    def level_rows(text: str):
        return [(i, name.strip()) for i, name in re.findall(r"^\| (bazaar_\d{2}) \| ([^|]+) \|", text, re.M)]
    gdd_rows = level_rows(docs["GDD.md"])
    assert [i for i, _ in gdd_rows] == [f"bazaar_{n:02d}" for n in range(1, 11)]
    assert gdd_rows == level_rows(docs["LEVEL_DESIGN_SPEC.md"])

    expected_movement = {"run_speed": "280", "gravity": "1200", "jump_velocity": "-480", "coyote_time": "0.08", "jump_buffer": "0.10"}
    rows = dict(re.findall(r"^\| (run_speed|gravity|jump_velocity|coyote_time|jump_buffer) \| ([^|]+?) \|", docs["PLAYER_MOVEMENT_SPEC.md"], re.M))
    assert {k: v.strip() for k, v in rows.items()} == expected_movement
    decisions = (ROOT / "docs/DECISIONS.md").read_text(encoding="utf-8")
    for key, value in expected_movement.items():
        assert f"{key}={value}" in decisions
    formula = "score = 10 * coins_collected"
    for name in ["GDD.md", "GAMEPLAY_ARCHITECTURE.md", "LEVEL_DESIGN_SPEC.md"]:
        assert formula in docs[name]
    assert formula in decisions
    decision_ids = re.findall(r"^\| (DEC-\d+) \|", decisions, re.M)
    assert decision_ids == [f"DEC-{n:03d}" for n in range(13, 40)]
    qa = (ROOT / "docs/QA_TEST_PLAN.md").read_text(encoding="utf-8")
    assert re.search(r"\| QA-001 \| باز", qa) and re.search(r"\| QA-002 \| باز", qa)
    planned = re.findall(r"^\| (P1-\d+) \|.*\| PLANNED / NOT RUN \|$", qa, re.M)
    assert len(planned) == 22 and len(set(planned)) == 22
    for state in ["READY", "RUNNING", "PAUSED", "FAILED", "COMPLETED"]:
        assert state in docs["GAMEPLAY_ARCHITECTURE.md"]

    sources = source_paths()
    assert {x for x in sources if x.endswith(".gd")} | {x for x in sources if x.endswith(".py")} == EXPECTED_SCRIPTS
    assert {x for x in sources if x.endswith(".tscn")} == EXPECTED_SCENES
    assert {x for x in sources if x.endswith(".svg")} == EXPECTED_ASSETS
    assert {x for x in sources if x.endswith(".webp")} == {"assets/characters/hero_atlas.webp"}
    assert not (ROOT / "export_presets.cfg").exists()
    flagship = ROOT / "docs/FLAGSHIP_LEVEL_01_DESIGN.md"
    assert flagship.is_file()
    flagship_text = flagship.read_text(encoding="utf-8")
    for phrase in ["34 mandatory jump cues", "12 gaps", "12 crates", "10 floor hazards", "6 low-arch no-jump passages", "36 optional coins", "three acts"]:
        assert phrase in flagship_text, phrase

    brief = ROOT / "docs/PHASE_1_5_ART_DIRECTION_GAMEPLAY_BRIEF.md"
    assert brief.is_file() and "Persian storybook cinema" in brief.read_text(encoding="utf-8")

    print(f"PASS: {len(CORE_DOCS)} canonical design docs; {local_links} local Markdown links resolve")
    print(f"PASS: 10 shared level IDs; fixed movement and score contracts; 22 historical planned QA cases retained")
    print("PASS: phase 1.5 art direction, approved mechanics scope and repository asset/runtime inventory")
    print(f"LIMIT: {external_links} external Markdown links are not HTTP-tested")
    print("LIMIT: documentation checks do not prove Godot runtime, visual quality or Android device behavior")

if __name__ == "__main__":
    validate()
