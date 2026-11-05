"""montage.py - lay dumped screens side by side in one picture, to look at them together.

usage: py montage.py out.png a.png b.png ... [--across N]

Each screen is 128x128 (run_tests.py writes them at 4x; they are scaled
to 256 here), N to a row (3 by default), with a gap between.
"""
import sys

from PIL import Image


def main(argv):
    across = 3
    if "--across" in argv:
        at = argv.index("--across")
        across = int(argv[at + 1])
        del argv[at:at + 2]
    out, names = argv[0], argv[1:]
    size, gap = 256, 6
    rows = (len(names) + across - 1) // across
    sheet = Image.new("RGB", (across * (size + gap), rows * (size + gap)), (40, 40, 40))
    for number, name in enumerate(names):
        picture = Image.open(name).convert("RGB").resize((size, size), Image.NEAREST)
        sheet.paste(picture, (number % across * (size + gap), number // across * (size + gap)))
    sheet.save(out)


if __name__ == "__main__":
    main(sys.argv[1:])
