"""Plots where the hut's legs go in the back and forth case of test_turns.

Reads the "legs" lines that tests/test_turns.lua writes to
tests/log_turns.p8l (frame, witch x, hut x, body x, turn, then each foot's
x and step) and draws legs.png: time runs down the picture, one row a
frame, and across it are the places, relative to where the witch began.
The witch is purple, the hut's body brown, its first foot red and its
second blue: a foot is drawn faint while planted and bright while in the
air. The strip at the left edge is the hut's turn, from facing left (dark)
to facing right (light).

    py plot_legs.py              (the walk back and forth: legs.png)
    py plot_legs.py title_legs   (the title's walk: title_legs.png)
"""
import os
import sys

from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
SCALE = 3


def read_rows(tag):
    rows = []
    with open(os.path.join(HERE, "tests", "log_turns.p8l" if tag == "legs" else "log_title.p8l")) as log:
        for line in log:
            if line.startswith(tag + " "):
                rows.append([float(value) for value in line.split()[1:]])
    return rows


def main(tag="legs"):
    rows = read_rows(tag)
    start = rows[0][1]
    places = [value - start for row in rows for value in (row[1], row[3], row[5], row[7])]
    left, right = min(places) - 10, max(places) + 10
    width = int((right - left) * SCALE) + 20
    picture = Image.new("RGB", (width, len(rows)), (20, 24, 48))
    draw = ImageDraw.Draw(picture)

    def across(x):
        return 20 + (x - start - left) * SCALE

    for y, (frame, witch_x, hut_x, body_x, turn, a_x, a_step, b_x, b_step) in enumerate(rows):
        shade = int(60 + (turn + 1) * 90)
        draw.line([(0, y), (12, y)], fill=(shade, shade, shade))
        draw.rectangle([across(witch_x) - 2, y, across(witch_x) + 2, y], fill=(180, 90, 200))
        draw.rectangle([across(body_x) - 3, y, across(body_x) + 3, y], fill=(150, 90, 40))
        for x, step, colour in ((a_x, a_step, (255, 60, 60)), (b_x, b_step, (80, 140, 255))):
            faint = tuple(channel // 3 for channel in colour)
            draw.rectangle([across(x) - 2, y, across(x) + 2, y], fill=colour if step > 0 else faint)
    picture = picture.resize((width, len(rows) * 2), Image.NEAREST)
    picture.save(os.path.join(HERE, tag + ".png"))
    print("wrote %s.png: %d frames" % (tag, len(rows)))


if __name__ == "__main__":
    main(*sys.argv[1:])
