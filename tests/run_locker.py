"""Run the locker tests with the standalone Luau CLI and a simulated VISE host."""
from pathlib import Path
from subprocess import run
from tempfile import TemporaryDirectory
import sys

root = Path(__file__).resolve().parents[1]
modules = ["local modules = {}", "local function require(name) return modules[name] end"]
for part in ("ownui", "outfit", "uniform", "screens", "interaction", "locker", "custody"):
    name = "leonida_patrol_" + part
    source = (root / "scripts/lib" / (name + ".luau")).read_text(encoding="utf-8")
    modules.append(f'modules["{name}"] = (function()\n{source}\nend)()')

# Exercise the actual main-script menu callbacks without booting the game.
main = (root / "scripts/leonida_patrol.luau").read_text(encoding="utf-8")
start = main.index("local function open_talk_menu()")
talk = main[start:main.index("-- Traffic stop page (UI kit)", start)]
start = main.index("function V.back_to_talk()")
talk += main[start:main.index("-- ----------", main.index("function V.citation_menu", start))]

for name in ("locker.luau", "interaction.luau", "custody.luau"):
    test = (root / "tests" / name).read_text(encoding="utf-8")
    with TemporaryDirectory() as tmp:
        script = Path(tmp) / name
        script.write_text(test.replace("-- MODULES", "\n".join(modules)).replace("-- TALK", talk), encoding="utf-8")
        run([sys.argv[1] if len(sys.argv) > 1 else "luau", str(script)], check=True)
