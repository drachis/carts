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
# attack slashes: a crescent facing right; the up-facing versions are the
# same art turned a quarter (pico-8 flips sprites but cannot turn them)
LIGHT_SLASH = """
..777...
....777.
......77
......76
......76
......77
....777.
..777...
"""
HEAVY_SLASH = """
...777777.......
.......77777....
..........7777..
............777.
.............777
.............799
..............79
..............79
..............79
..............79
.............799
.............777
............777.
..........7777..
.......77777....
...777777.......
"""


def turned_up(text):
    """the art turned a quarter anticlockwise: what faced right faces up"""
    rows = text.strip().split("\n")
    size = len(rows)
    return "\n".join("".join(rows[y][size - 1 - x] for y in range(size)) for x in range(size))


def split_big(text, first):
    """a 16x16 picture as four 8x8 sprites: first, first+1, first+16, first+17"""
    rows = text.strip().split("\n")
    return {first + dy * 16 + dx: "\n".join(row[dx * 8:dx * 8 + 8] for row in rows[dy * 8:dy * 8 + 8])
            for dy in (0, 1) for dx in (0, 1)}


def sloped(text, rising_right):
    """the wall tile cut along its diagonal: solid below the slope's surface,
    the same test as solid_at in world.lua"""
    rows = text.strip().split("\n")
    return "\n".join("".join(c if (y >= 7 - x if rising_right else y >= x) else "." for x, c in enumerate(row))
                     for y, row in enumerate(rows))


SPRITES[2] = sloped(SPRITES[1], True)
SPRITES[3] = sloped(SPRITES[1], False)
SPRITES[21] = LIGHT_SLASH
SPRITES[22] = turned_up(LIGHT_SLASH)
SPRITES.update(split_big(HEAVY_SLASH, 32))
SPRITES.update(split_big(turned_up(HEAVY_SLASH), 34))

# sprite number -> flag byte (1 is flag 0, 2 is flag 1, ...); flag 0 marks a
# tile with something solid in it (the slopes only below their diagonal)
FLAGS = {1: 1, 2: 1, 3: 1}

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
    (22, 13, 23, 13),   # under the ramp up to the step
    (23, 12, 23, 12),
]
# 45 degree slopes: (x, y, tile) in tiles; tile 2 rises to the right, 3 to the left
ROOM_SLOPES = [
    (14, 13, 2), (15, 13, 3),             # a hill in the middle of the floor
    (21, 13, 2), (22, 12, 2), (23, 11, 2),  # a ramp from the right floor up to the step
]

# filth on the room's surfaces: (left, top, right, bottom, kind) in tiles;
# every exposed face of every solid tile in the rectangle gets dust; leaves
# only lie on top faces (round a platform they read as a lit frame). The game
# keeps it one byte a tile in map rows 16..31 (the room's rows plus 16):
# bit 1 top, 2 bottom, 4 left, 8 right face; 16 means leaves, not dust.
FILTH = [
    (1, 14, 12, 14, "dust"),     # the left floor
    (13, 0, 19, 0, "dust"),      # the ceiling's middle
    (20, 3, 20, 10, "dust"),     # both faces of the pillar
    (24, 11, 27, 11, "dust"),    # the right step
    (14, 13, 15, 13, "dust"),    # the hill
    (21, 11, 23, 13, "leaves"),  # the ramp
    (21, 14, 30, 14, "leaves"),  # the right floor
    (9, 6, 12, 6, "leaves"),     # the high left platform
    (27, 7, 30, 7, "leaves"),    # the right ledge
]
FACES = ((1, 0, -1), (2, 0, 1), (4, -1, 0), (8, 1, 0))

# (speed, notes); a note is (pitch 0..63, waveform, volume, effect).
# waveforms: 4 pulse, 6 noise; effects: 1 slide, 2 vibrato, 3 drop, 5 fade out.
# the order is the snd_ numbers in data.lua
SOUNDS = [
    (2, [(24, 4, 4, 1), (30, 4, 3, 1), (36, 4, 2, 5)]),      # 0 jump: a rising blip
    (2, [(28, 4, 4, 1), (36, 4, 3, 1), (43, 4, 2, 5)]),      # 1 wall jump: higher
    (2, [(40, 6, 3, 3), (34, 6, 3, 3), (28, 6, 2, 5)]),      # 2 dash: a falling whoosh
    (3, [(12, 6, 4, 3), (8, 6, 2, 5)]),                      # 3 land: a low thud
    (1, [(50, 6, 3, 3), (44, 6, 2, 5)]),                     # 4 light attack: a quick swish
    (2, [(42, 6, 5, 3), (35, 6, 4, 3), (27, 6, 2, 5)]),      # 5 heavy attack: a longer one
    (3, [(60, 6, 1, 5)]),                                    # 6 dust swept: faint
    (4, [(55, 6, 1, 2), (51, 6, 1, 5)]),                     # 7 leaves swept: a rustle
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


def build_room():
    """the room as rows of tile numbers, ROOM_H rows of ROOM_W"""
    tiles = [[0] * ROOM_W for _ in range(ROOM_H)]
    for left, top, right, bottom in ROOM_SOLIDS:
        for y in range(top, bottom + 1):
            for x in range(left, right + 1):
                tiles[y][x] = 1
    for x, y, tile in ROOM_SLOPES:
        tiles[y][x] = tile
    return tiles


def build_filth(tiles):
    """one byte a room tile: which faces carry filth, and whether it is leaves"""
    filth = [[0] * ROOM_W for _ in range(ROOM_H)]
    for left, top, right, bottom, kind in FILTH:
        for y in range(top, bottom + 1):
            for x in range(left, right + 1):
                if not tiles[y][x]:
                    continue
                for bit, dx, dy in FACES:
                    if (kind == "leaves" or tiles[y][x] > 1) and bit != 1:
                        continue  # leaves settle on top of things only; a slope has only its top
                    nx, ny = x + dx, y + dy
                    if 0 <= nx < ROOM_W and 0 <= ny < ROOM_H and not tiles[ny][nx]:
                        filth[y][x] |= bit
                if filth[y][x] and kind == "leaves":
                    filth[y][x] |= 16
    return filth


def build_map(tiles, filth):
    """the __map__ section: 32 rows of 128 cells, two hex digits each;
    rows 0..15 the room, rows 16..31 its filth"""
    rows = []
    for y in range(32):
        row = tiles[y] if y < ROOM_H else filth[y - ROOM_H]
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
    filth = build_filth(room)
    faces = sum(bin(cell & 15).count("1") for row in filth for cell in row)
    print("filth on %d faces" % faces)
    write_png(os.path.join(HERE, "room.png"), ["".join(
        ("9" if filth[y][x] & 16 else "d") if filth[y][x] else "5" if room[y][x] else "1"
        for x in range(ROOM_W)) for y in range(ROOM_H)])
    tail = "\n".join(["__gfx__"] + gfx + ["__gff__"] + build_flags() + ["__map__"] + build_map(room, filth)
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
