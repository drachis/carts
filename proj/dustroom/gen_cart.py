"""gen_cart.py - draws a project's sprites, sprite flags and sounds into its carts.

usage: py gen_cart.py

Rewrites everything from __gfx__ on in the game cart and tests/*.p8, leaving
the Lua alone, and writes sheet.png so the sprites can be looked at.
run_tests.py runs this first. Rename GAME, then add to the pictures below.

Sprites are rows of PICO-8 colour digits; "." is colour 0, transparent.
Art that is a variation of other art (a second animation frame, a near-copy
that differs by a few pixels, a surface built from a repeated piece) is
better made here by a function than drawn again by hand.
"""
import glob
import os
import time

from png import write_png

HERE = os.path.dirname(os.path.abspath(__file__))
GAME = "dustroom.p8"

# sprite number -> rows. a sprite wider or taller than 8 just has more.
SPRITES = {
    1: """
66666665
65555555
65555555
55555555
66656666
55556555
55556555
55555555
""",
    16: """
........
...ff...
..ffff..
..c88c..
..cccc..
..cccc..
..c..c..
..c..c..
""",
    17: """
........
...ff...
..ffff..
..c88c8.
..cccc..
.cccc...
.c...c..
c.....c.
""",
    18: """
........
...ff...
..ffff..
.cc88cc.
..cccc..
..cccc..
.c....c.
........
""",
    19: """
........
....ff..
...ffff.
..c88c..
..cccc.c
..cccc..
..c.c...
..c..c..
""",
    20: """
........
........
.....ff.
7cccc88f
.7ccccc.
..c..c..
........
........
""",
}
# sprite number -> flag byte (1 is flag 0, 2 is flag 1, ...); flag 0 is solid
FLAGS = {1: 1}

# the room: 32 x 16 tiles (two screens wide), stamped from rectangles
# (left, top, right, bottom) in tiles, inclusive, all solid
ROOM_W, ROOM_H = 32, 16
ROOM_SOLIDS = [
    (0, 0, 31, 0),      # ceiling
    (0, 0, 0, 15),      # left wall
    (31, 0, 31, 15),    # right wall
    (0, 14, 31, 15),    # floor
    (4, 10, 7, 10),     # low platform, left
    (9, 6, 12, 6),      # high platform, left
    (20, 3, 20, 10),    # the pillar: wall run and slide on both faces, a run-through gap below
    (24, 11, 27, 11),   # step, right
    (27, 7, 30, 7),     # ledge, right
    (22, 4, 24, 4),     # high ledge beside the pillar
]

# (speed, notes); a note is (pitch 0..63, waveform, volume, effect)
SOUNDS = []
# a pattern is "FF AABBCCDD": flags (1 loop start, 2 loop end), then the
# sfx on each of four channels, 0x40 and over meaning silent
MUSIC = []


def rows_of(text, width):
    rows = text.strip().split("\n")
    for row in rows:
        assert len(row) == width, "row %r is not %d wide" % (row, width)
    return [row.replace(".", "0") for row in rows]


def stamp(sheet, rows, sprite):
    left, top = sprite % 16 * 8, sprite // 16 * 8
    for y, row in enumerate(rows):
        sheet[top + y][left:left + len(row)] = row


def build_gfx():
    sheet = [["0"] * 128 for _ in range(128)]
    for sprite, text in SPRITES.items():
        stamp(sheet, rows_of(text, len(text.strip().split("\n")[0])), sprite)
    return ["".join(row) for row in sheet]


def build_flags():
    flags = "".join("%02x" % FLAGS.get(sprite, 0) for sprite in range(256))
    return [flags[:256], flags[256:]]


def build_sfx():
    lines = []
    for speed, notes in SOUNDS:
        assert len(notes) <= 32
        body = "".join("%02x%x%x%x" % note for note in notes)
        lines.append("00%02x0000" % speed + body.ljust(160, "0"))
    return lines


def build_room():
    """the room as rows of tile numbers, ROOM_H rows of ROOM_W"""
    tiles = [[0] * ROOM_W for _ in range(ROOM_H)]
    for left, top, right, bottom in ROOM_SOLIDS:
        for y in range(top, bottom + 1):
            for x in range(left, right + 1):
                tiles[y][x] = 1
    return tiles


def build_map(tiles):
    """the __map__ section: 32 rows of 128 tiles, two hex digits each"""
    rows = []
    for y in range(32):
        row = tiles[y] if y < len(tiles) else []
        rows.append("".join("%02x" % row[x] if x < len(row) else "00" for x in range(128)))
    return rows


def write_cart(path, text):
    # opening a cart to write just after a pico-8 that had it loaded was
    # stopped has failed with "invalid argument" and worked a moment later
    for attempt in range(3):
        try:
            with open(path, "w", encoding="utf-8", newline="\n") as handle:
                handle.write(text)
            return
        except OSError:
            if attempt == 2:
                raise
            time.sleep(0.5)


def main():
    gfx = build_gfx()
    write_png(os.path.join(HERE, "sheet.png"), gfx[:64])
    room = build_room()
    write_png(os.path.join(HERE, "room.png"), ["".join("5" if tile else "1" for tile in row) for row in room])
    tail = "\n".join(["__gfx__"] + gfx + ["__gff__"] + build_flags() + ["__map__"] + build_map(room)
                     + ["__sfx__"] + build_sfx() + ["__music__"] + MUSIC) + "\n"
    carts = [GAME] + sorted(glob.glob(os.path.join(HERE, "tests", "*.p8")))
    written = 0
    for cart in carts:
        path = os.path.join(HERE, cart)
        with open(path, encoding="utf-8", newline="") as handle:
            before = handle.read()
        after = before.split("__gfx__")[0].rstrip("\n") + "\n" + tail
        # a cart that is already right is left alone
        if after != before:
            write_cart(path, after)
            written += 1
    print("wrote art and sound into %d of %d carts" % (written, len(carts)))


if __name__ == "__main__":
    main()
