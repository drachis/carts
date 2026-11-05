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
# the dragon is drawn from shapes in body.lua; nothing is on the sheet yet.
SPRITES = {}
# sprite number -> flag byte (1 is flag 0, 2 is flag 1, ...)
FLAGS = {}

NOISE = 6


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
