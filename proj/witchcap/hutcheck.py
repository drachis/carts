"""hutcheck.py - has a refactor of hut.lua changed what the hut does or shows?

usage:
    py hutcheck.py save    # record the hut as it is now, before refactoring
    py hutcheck.py         # run again and compare, frame by frame

Runs tests/hutcheck.p8, which moves the witch by a fixed script on a fixed
clock and seed and logs, every frame, the hut's state and a checksum of the
screen with only the hut drawn. `save` keeps the log as
tests/hutcheck.base; a plain run compares the new log with it and prints
the first frames that differ. Nothing printed but "same" means the hut
moved and looked the same on every frame.
"""
import os
import shutil
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
LOG = os.path.join(HERE, "tests", "hutcheck.p8l")
BASE = os.path.join(HERE, "tests", "hutcheck.base")


def run():
    result = subprocess.run([sys.executable, "run_tests.py", os.path.join("tests", "hutcheck.p8")],
                            cwd=HERE, capture_output=True, text=True)
    if "1 of 1 carts passed" not in result.stdout:
        print(result.stdout)
        raise SystemExit("hutcheck.p8 did not finish")
    with open(LOG) as log:
        return [line for line in log.read().splitlines() if line[:1].isdigit()]


def main(argv):
    lines = run()
    if argv[:1] == ["save"]:
        with open(BASE, "w") as base:
            base.write("\n".join(lines) + "\n")
        print("saved %d frames" % len(lines))
        return 0
    with open(BASE) as base:
        before = base.read().splitlines()
    differ = [(a, b) for a, b in zip(before, lines) if a != b]
    if len(before) != len(lines):
        print("%d frames before, %d now" % (len(before), len(lines)))
    for a, b in differ[:5]:
        print("before: " + a)
        print("now:    " + b)
    print("same" if not differ and len(before) == len(lines) else "%d frames differ" % len(differ))
    return 1 if differ else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
