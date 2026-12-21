"""Run the locker tests with the standalone Luau CLI and a simulated VISE host."""
from pathlib import Path
from subprocess import run
from tempfile import TemporaryDirectory
import sys

root = Path(__file__).resolve().parents[1]
modules = ["local modules = {}", "local function require(name) return modules[name] end"]
for part in ("ownui", "outfit", "uniform", "screens", "interaction", "locker", "custody", "dispatch", "beat", "cad", "response", "partner", "supervisor"):
    name = "leonida_patrol_" + part
    source = (root / "scripts/lib" / (name + ".luau")).read_text(encoding="utf-8")
    modules.append(f'modules["{name}"] = (function()\n{source}\nend)()')

# Exercise the actual main-script menu callbacks without booting the game.
main = (root / "scripts/leonida_patrol.luau").read_text(encoding="utf-8")
start = main.index("local function open_talk_menu()")
talk = main[start:main.index("-- Traffic stop page (UI kit)", start)]
start = main.index("function V.back_to_talk()")
talk += main[start:main.index("-- ----------", main.index("function V.citation_menu", start))]

start = main.index("local function try_pull_over(")
traffic = main[start:main.index("local function self_initiated_stop(", start)]
start = main.index('    elseif s.stage == "halting" then', main.index("V.pursuit_news(s, dt)"))
traffic += "local function advance(s, dt)\n    if false then\n" + main[start:main.index('    elseif s.stage == "stopped"', start)] + "    end\nend\n"

controls = main[main.index("function V.skip_kit_block"):main.index("V.tick_body = function")]
controls += main[main.index("function V.finish_input_frame"):main.index("vise.on_tick(V.finish_input_frame)")]
native = (root / "scripts/lib/leonida_patrol_native.luau").read_text(encoding="utf-8")
controls += native[native.index("    C.LOCKER_BLOCK ="):native.index("    -- Weapon store close-up")]
def fragment(source, first, end):
    start = source.index(first)
    return source[start:source.index(end, start)] + "\n"

scene = (root / "scripts/lib/leonida_patrol_scene.luau").read_text(encoding="utf-8")
gate = (root / "scripts/lib/leonida_patrol_teleport.luau").read_text(encoding="utf-8")
patrol = fragment(main, "C.SEARCH_CAR_M =", "-- a tow truck takes")
patrol += fragment(main, "local function finish_with_citation", "-- Jason clears")
patrol += fragment(main, "function V.citation_menu", "-- ----------")
patrol += fragment(scene, "local function hook_offset", "local function tow_clear")
patrol += fragment(scene, "local function tow_clear", "local function hook_on")
patrol += fragment(gate, "function V.near_gate", "local function gate_hint")
patrol += "local function l3()\n" + fragment(main, 'if vise.input.pad_just_pressed("L3")', '        if key_hud()') + "end\n"
for name in ("supervisor.luau", "response.luau", "patrol.luau", "input.luau", "traffic.luau", "locker.luau", "interaction.luau", "custody.luau", "dispatch.luau"):
    test = (root / "tests" / name).read_text(encoding="utf-8")
    with TemporaryDirectory() as tmp:
        script = Path(tmp) / name
        script.write_text(test.replace("-- TALK", talk).replace("-- TRAFFIC", traffic).replace("-- CONTROLS", controls).replace("-- PATROL", patrol).replace("-- MODULES", "\n".join(modules)), encoding="utf-8")
        run([sys.argv[1] if len(sys.argv) > 1 else "luau", str(script)], check=True)
