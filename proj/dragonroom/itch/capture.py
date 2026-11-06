"""capture.py - build and run the cart that records the itch.io GIFs and
screenshots with PICO-8's own extcmd("rec"), extcmd("video"), extcmd("screen").
PICO-8 saves them to the Desktop; this moves them into itch/ by exact name.
usage: py itch/capture.py

The cart is the game without sheep.lua (the sheep graze off camera and the
full game leaves no room for a script), plus itch/cap.lua, which drives the
buttons through three eight-second sections.
"""
import os
import shutil
import subprocess
import sys

ITCH = os.path.dirname(os.path.abspath(__file__))
HERE = os.path.dirname(ITCH)
MODULES = ["data", "view", "dragon", "body", "breath", "blocks", "swarm", "main"]
DESKTOP = next(path for path in (os.path.join(os.path.expanduser("~"), "OneDrive", "Desktop"), os.path.join(os.path.expanduser("~"), "Desktop")) if os.path.isdir(path))
NAMES = ["dragonroom_%d" % number for number in (1, 2, 3)]

with open(os.path.join(HERE, "dragonroom.p8"), encoding="utf-8") as handle:
    art = handle.read().split("__gfx__", 1)[1]
code = ""
for module in MODULES:
    with open(os.path.join(HERE, module + ".lua"), encoding="utf-8") as handle:
        code += handle.read() + "\n"
with open(os.path.join(ITCH, "cap.lua"), encoding="utf-8") as handle:
    code += handle.read()
path = os.path.join(HERE, "tests", "cap.p8")
with open(path, "w", encoding="utf-8", newline="\n") as handle:
    handle.write("pico-8 cartridge // http://www.pico-8.com\nversion 42\n__lua__\n" + code + "\n__gfx__" + art)
result = subprocess.run([sys.executable, "run_tests.py", "tests/cap.p8"], cwd=HERE)
os.remove(path)
for name in NAMES:
    for extension in (".gif", ".png"):
        source = os.path.join(DESKTOP, name + extension)
        if os.path.exists(source):
            shutil.move(source, os.path.join(ITCH, name + extension))
            print("moved", name + extension, os.path.getsize(os.path.join(ITCH, name + extension)) // 1024, "KB")
        else:
            print("missing", name + extension)
sys.exit(result.returncode)
