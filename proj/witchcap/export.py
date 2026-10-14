"""export.py - build the cart for release and export it for the web.

usage: py export.py [name]

PICO-8 will not export a cart whose code is too large once compressed
(about 15.6k bytes: "code block too large"), and witchcap.p8 is far over
that only because of its comments, which cost nothing in tokens. So this
writes build/witchcap.p8, the same game with every module inlined and
stripped of whole-line comments, blank lines and indents (the stripping in
run_tests.py), and the art, sound and music of witchcap.p8; then has
PICO-8 export it as <name>.html and <name>.js in this folder (index by
default, which is what itch.io wants). witchcap.p8 itself is not touched.
Set PICO8 to the pico8 executable if it is not in the default location.
"""
import os
import re
import subprocess
import sys

from run_tests import PICO8, stripped

HERE = os.path.dirname(os.path.abspath(__file__))
INCLUDE = re.compile(r"^#include (\S+)$")


def label():
    """The cart's label: the title screen as test_boot last dumped it.

    PICO-8 will not export without a label ("please capture a label
    first"), and one taken by hand would go stale; this is the title
    screen from the last test run.
    """
    with open(os.path.join(HERE, "tests", "log_boot.p8l"), encoding="utf-8") as log:
        rows = [line.split()[1] for line in log if line.startswith("boot_title ")]
    assert len(rows) == 128, "no title screen in tests/log_boot.p8l: run py run_tests.py first"
    return ["__label__"] + rows


def build():
    """Write build/witchcap.p8 and return its path."""
    with open(os.path.join(HERE, "witchcap.p8"), encoding="utf-8") as handle:
        cart = handle.read().split("\n")
    lines = []
    for line in cart:
        include = INCLUDE.match(line.strip())
        if include:
            lines.append(stripped(os.path.join(HERE, include.group(1))).rstrip("\n"))
        elif line == "__gff__":
            lines += label() + [line]
        elif not line.strip().startswith("--") or line.startswith("__"):
            lines.append(line)
    os.makedirs(os.path.join(HERE, "build"), exist_ok=True)
    path = os.path.join(HERE, "build", "witchcap.p8")
    with open(path, "w", encoding="utf-8", newline="\n") as handle:
        handle.write("\n".join(lines))
    return path


def main(argv):
    name = argv[0] if argv else "index"
    cart = build()
    print("wrote " + os.path.relpath(cart, HERE))
    target = os.path.join(HERE, name + ".html")
    before = os.path.getmtime(target) if os.path.exists(target) else 0
    result = subprocess.run([PICO8, cart, "-export", target], cwd=HERE,
                            capture_output=True, text=True, timeout=60)
    if result.stdout.strip():
        print(result.stdout.strip())
    if not os.path.exists(target) or os.path.getmtime(target) <= before:
        print("FAIL: pico-8 did not write %s.html" % name)
        return 1
    print("exported %s.html and %s.js" % (name, name))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
