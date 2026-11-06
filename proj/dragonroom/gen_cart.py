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
GAME = "dragonroom.p8"

# sprite number -> rows. a sprite wider or taller than 8 just has more.
# the dragon is drawn from shapes in body.lua. the soldier is a side view
# facing right, 8x16, its tabard and shield in colour c (12), which the
# game swaps for the colour row's foe; f is his face, 4 the spear's shaft.

SOLDIER_TOP = """
......7.
..000.4.
.066604.
.0ff7f4.
..000.4.
.0ccc04.
0cc7ccf.
0c777c4.
0cc7cc4.
.0ccc04.
.05550..
"""
LEGS_APART = """
.05.50..
.05.50..
05..05..
00..00..
........
"""
LEGS_TOGETHER = """
..050...
..050...
..050...
..000...
........
"""
SOLDIER_THRUST = """
........
..000...
.06660..
.0ff7f..
..000...
.0ccc0..
0cc7c447
0c777c..
0cc7cc..
.0ccc0..
.05550..
"""
SOLDIER_BURNING = """
.f....f.
.f000f..
.066604.
.0ff7f..
..000...
.0ccc0..
0cc7cc0.
0c777c0.
0cc7cc0.
.0ccc0..
.05550..
"""


def lines(text):
    """The rows, outlined in 1: 0 is transparent when drawn."""
    return [row.replace("0", "1") for row in text.strip().split("\n")]


WALK_A = lines(SOLDIER_TOP) + lines(LEGS_APART)
WALK_B = lines(SOLDIER_TOP) + lines(LEGS_TOGETHER)


def turned(rows, quarters):
    """The rows turned clockwise by quarter turns, centred in 16x16."""
    for _ in range(quarters):
        rows = ["".join(row[x] for row in reversed(rows)) for x in range(len(rows[0]))]
    width, height = len(rows[0]), len(rows)
    left, top = (16 - width) // 2, (16 - height) // 2
    cell = ["." * 16 for _ in range(16)]
    for y, row in enumerate(rows):
        cell[top + y] = cell[top + y][:left] + row + cell[top + y][left + width:]
    return "\n".join(cell)


SPRITES = {
    64: "\n".join(WALK_A),
    65: "\n".join(WALK_B),
    66: "\n".join(lines(SOLDIER_THRUST) + lines(LEGS_APART)),
    67: "\n".join(lines(SOLDIER_BURNING) + lines(LEGS_TOGETHER)),
}
# 68, 70, 72, 74: the walk turned by 0..3 quarters, for tumbling; 70 lies
# on its back, rows 4..11 of its cell, and is the corpse too
for quarter in range(4):
    SPRITES[68 + quarter * 2] = turned(WALK_A, quarter)
# sprite number -> flag byte (1 is flag 0, 2 is flag 1, ...)
FLAGS = {}

NOISE = 6

# corpses by what killed them, 16x16 with the ground on row 11 (the game
# draws them 11 pixels above the ground). c is the tabard, swapped as above;
# b is green skin or acid, 1 the outline (0 is transparent).
BLANK = "................"
CORPSES = {
    96: [BLANK] * 5 + [          # fire: a charred lump, ribs showing, embers
        "........9.......",
        "...8.......9....",
        ".1111..1.1.1....",
        "1555515555555511",
        "1565515757575151",
        "1555515555555511",
        ".1111.1111111.11",
    ],
    98: [BLANK] * 5 + [          # lightning: an x-ray skeleton, sparks
        "....a.......7...",
        ".111......a.....",
        "17771.7.7.7.....",
        "1717777777777777",
        "17771.7.7.7.7.7.",
        ".111............",
    ],
    100: [BLANK] * 5 + [         # poison: green and bloated, bubbles
        "......3....b....",
        "..........3.....",
        ".111.1111111....",
        "1bbb1ccccccc1111",
        "1b1b1cc7cccc1551",
        "1bbb1ccccccc1111",
        ".111.1111111....",
    ],
    102: [                       # frost: frozen standing in a block of white ice
        "..111111111111..",
        "..176777777771..",
        "..1677ddd77771..",
        "..177d55d77771..",
        "..1777dd777771..",
        "..177dddd7d771..",
        "..17ddddd7d771..",
        "..177dddd7d771..",
        "..1777d7d77771..",
        "..1777d7d77761..",
        "..177777777661..",
        "..111111111111..",
    ],
    104: [BLANK] * 8 + [         # acid: a puddle, a helmet and bones in it
        "....6........3..",
        "..3bbb66bbb7bb3.",
        ".3bbbbbbb7bbbbb3",
        "..33bbbbbbbbb33.",
    ],
    106: [BLANK] * 9 + [         # crushed flat
        "..2.......2.....",
        ".18888cc88c8881.",
        "..1111111111111.",
    ],
}
for number, rows in CORPSES.items():
    SPRITES[number] = "\n".join((rows + [BLANK] * 16)[:16])


def roar(pitches, volume, speed):
    """A noise sound, one note a pitch, at one volume."""
    return (speed, [(pitch, NOISE, volume, 0) for pitch in pitches])


# (speed, notes); a note is (pitch 0..63, waveform, volume, effect).
# the five breaths are retriggered every breath_sound_every frames while
# breathing, so each lasts about that long.
SOUNDS = [
    roar([22, 21, 20, 19, 20, 19, 18, 17], 5, 2),             # 0 fire: a low roar
    roar([58, 40, 61, 44, 57, 38, 62, 46], 4, 2),             # 1 lightning: a crackle
    roar([34, 33, 34, 33, 34, 33, 34, 33], 2, 2),             # 2 poison: a soft hiss
    roar([50, 49, 48, 47, 46, 45, 44, 43], 3, 2),             # 3 frost: a falling whistle of air
    roar([40, 37, 41, 36, 40, 37, 41, 36], 3, 2),             # 4 acid: a sizzle
    (4, [(14, 3, 5, 3), (10, 6, 3, 5), (0, 0, 0, 0)]),        # 5 footstep: a thud
    (6, [(16, NOISE, 2, 4), (14, NOISE, 3, 5), (0, 0, 0, 0)]),  # 6 wing beat: a whump
    (8, [(12, NOISE, 7, 0), (10, NOISE, 6, 0), (8, NOISE, 5, 0), (6, NOISE, 4, 5)]),  # 7 a building falls in
    (2, [(50, 1, 4, 2), (52, 1, 5, 2), (48, 1, 4, 2), (40, 1, 3, 1), (30, 1, 2, 5)]),  # 8 a scream
    (2, [(40, 6, 5, 0), (34, 1, 4, 3), (0, 0, 0, 0)]),                  # 9 a sword strikes the dragon
    (2, [(28, NOISE, 6, 0), (20, 4, 5, 3), (0, 0, 0, 0)]),             # 10 the lunge's snap
    (4, [(44, NOISE, 3, 4), (40, NOISE, 4, 0), (36, NOISE, 3, 0), (32, NOISE, 2, 5)]),   # 11 overheating: a hiss of steam
]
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
    tail = "\n".join(["__gfx__"] + gfx + ["__gff__"] + build_flags()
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
