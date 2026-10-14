"""gen_cart.py - draws witchcap's sprites, sprite flags and sounds into the carts.

usage: py gen_cart.py

Rewrites everything from __gfx__ on in witchcap.p8 and tests/*.p8,
leaving the Lua alone, and writes sheet.png so the sprites can be looked at.
run_tests.py runs this first.

Sprites are rows of PICO-8 colour digits; "." is colour 0, transparent.
"""
import glob
import itertools
import math
import os
import time

from png import write_png

HERE = os.path.dirname(os.path.abspath(__file__))

# mushrooms come in seven families of four forms: 28 kinds, and kind k is
# sprite 63+k, with the sprite four rows below it (95+k) its second dance
# step, made by leaning(). kinds 1..4 are the redcaps, 5..8 the bluecaps,
# 9..12 the goldcups, 13..16 the moonpuffs, 17..20 the duskbells, 21..24
# the mosshoods and 25..28 the morels. the forms of a family differ by a
# pixel or two; no form is the good one, the recipe names one each run.
#
# a family is its first form drawn out, and then for each other form the
# pixels that differ, as (x, y, colour). the bottom three rows are the
# stem, which stays put when the cap leans.
MUSHROOM_FAMILIES = [
    # redcaps: four spots; a spot moved; three spots; a grey ring on the stem
    ("""
........
..8888..
.878878.
88888788
87888888
...77...
...77...
..7777..
""", [
        [(5, 3, "8"), (2, 3, "7")],
        [(1, 4, "8")],
        [(3, 5, "6"), (4, 5, "6")],
    ]),
    # bluecaps: shine on the left; shine on the right; gills in the middle;
    # a grey foot
    ("""
...cc...
..cccc..
..c7cc..
.cccccc.
.c1cc1c.
...77...
...77...
...77...
""", [
        [(3, 2, "c"), (4, 2, "7")],
        [(2, 4, "c"), (5, 4, "c"), (3, 4, "1"), (4, 4, "1")],
        [(3, 7, "6"), (4, 7, "6")],
    ]),
    # goldcups: shading inside the rim; shading at the rim; no notch; a
    # pale throat
    ("""
........
a......a
aa9..9aa
.aaaaaa.
..a99a..
...99...
...99...
...99...
""", [
        [(2, 2, "a"), (5, 2, "a"), (1, 2, "9"), (6, 2, "9")],
        [(3, 2, "a"), (4, 2, "a")],
        [(3, 4, "a"), (4, 4, "a")],
    ]),
    # moonpuffs: two dimples; the upper one moved; one dimple; three
    ("""
........
..7777..
.777777.
77d77777
7777d777
.777777.
...66...
..6666..
""", [
        [(2, 3, "7"), (5, 3, "d")],
        [(4, 4, "7")],
        [(5, 2, "d")],
    ]),
    # duskbells, a wide flat lavender parasol: three spots; the middle one
    # moved; two spots; a grey foot. (not pink: the hut's legs are pink)
    ("""
........
........
.dddddd.
ddd2dddd
d2dddd2d
...77...
...77...
...77...
""", [
        [(3, 3, "d"), (4, 3, "2")],
        [(1, 4, "d")],
        [(3, 7, "6"), (4, 7, "6")],
    ]),
    # mosshoods, a pointed green hood: two dark stripes; the upper one
    # moved; one stripe; a wider brim
    ("""
...b....
...bb...
..bb3b..
..b3bb..
.bbbbbb.
...77...
...77...
..7777..
""", [
        [(4, 2, "b"), (2, 2, "3")],
        [(3, 3, "b")],
        [(0, 4, "b"), (7, 4, "b")],
    ]),
    # morels, tall and brown and pitted: four pits; the top one moved;
    # three pits; a brown foot
    ("""
...44...
..4f44..
..44f4..
..4f44..
..44f4..
...ff...
...ff...
..ffff..
""", [
        [(3, 1, "4"), (4, 1, "f")],
        [(4, 4, "4")],
        [(2, 7, "4"), (5, 7, "4")],
    ]),
]


def mushroom_kinds():
    """The 28 mushrooms in kind order, each as 8 rows."""
    kinds = []
    for first, others in MUSHROOM_FAMILIES:
        rows = rows_of(first, 8)
        kinds.append(rows)
        for changes in others:
            form = [list(row) for row in rows]
            for x, y, colour in changes:
                assert form[y][x] != colour, "a change that changes nothing"
                form[y][x] = colour
            kinds.append(["".join(row) for row in form])
    assert len(set(map(tuple, kinds))) == 28, "two kinds look the same"
    return kinds


# tiles from sprite 16; flag 0 is solid ground, flag 1 a branch that can be
# jumped up through and stood on.
TILES = [
    # 16 grass
    """
3b33b333
33333b33
43343343
44444444
44544444
44444454
45444444
44444444
""",
    # 17 earth
    """
44444444
44454444
44444444
45444424
44444444
44424444
44444454
44444444
""",
    # 18 branch
    """
3b3b33b3
b3333b33
44444444
42444244
.222222.
........
........
........
""",
]
TILE_FLAGS = {16: 1, 17: 1, 18: 2}

# 21: the broom, as a sign for it on the title and in the status bar. a
# besom: a brown handle, an iron binding, and a fan of thatch in two
# yellows so that it reads as straw.
BROOM = """
........
9a......
a9a.....
9a954444
a9a.....
9a......
........
........
"""

# 19, 20: a bat for the backdrop, wings up and wings down
BATS = [
    """
........
2.2..2.2
22222222
22e22e22
..2222..
...22...
........
........
""",
    """
........
..2..2..
.222222.
22e22e22
2.2222.2
2..22..2
........
........
""",
]

# the witch is two sprites square, facing right. her seven frames are put
# together from a hat (8 rows), hair and face (3), a dress (3) and a hem
# with legs (2), so that the hat's point and her hair flap as she moves.
# frames are sprites 32, 34 .. 44: standing, four of a walk, rising, falling.
WITCH_HATS = {
    # the point up and trailing
    "up": """
....dd..........
....ddd.........
.....ddd........
......ddd2......
......dddd2.....
.....ddddd2.....
.....aa9aaa.....
..dddddddddddd..
""",
    # the point flopped down behind
    "down": """
................
...ddd..........
....dddd........
......ddd2......
......dddd2.....
.....ddddd2.....
.....aa9aaa.....
..dddddddddddd..
""",
}
WITCH_HAIR = {
    # hanging down her back
    "down": """
...999ffff......
..99.9f1fff.....
.99..ddddd2.....
""",
    # streaming straight out behind
    "out": """
.99999ffff......
9....9f1fff.....
.....ddddd2.....
""",
}
WITCH_DRESS = """
....dddddd2.....
....ddddddd2....
...dddddddd2....
"""
# (hat, hair, hem and legs)
WITCH_FRAMES = [
    ("up", "down", """
..ddddddddd2....
......5..5......
"""),
    ("up", "down", """
..ddddddddd2....
....55....55....
"""),
    ("down", "out", """
..ddddddddd2....
......555.......
"""),
    ("up", "out", """
.dddddddddd2....
...55......55...
"""),
    ("down", "down", """
..ddddddddd2....
.......55.......
"""),
    ("down", "down", """
..ddddddddd2....
....55.55.......
"""),
    ("up", "out", """
dddddddddddd2...
.....5...5......
"""),
]

# 170: the witch sitting down, when she has eaten nine wrong mushrooms
# and can do nothing else: slumped, her hat flopped, her legs out in
# front of her, and both eyes open wide
WITCH_SITTING = """
................
................
................
....dd..........
...dddd.........
....ddddd2......
....aa9aaa......
.dddddddddddd...
...999ffff......
..99.9f1f1f.....
..9..ddddd2.....
....dddddd2.....
...ddddddd2.....
..dddddddddd2...
..ddddddddddd55.
..dddddddddd.55.
"""

# 46: the cauldron, two sprites square
CAULDRON = """
................
................
....66666666....
...6bbbbbbbb6...
..65b3bbbb3b56..
..555555555555..
.55555555555555.
.55565555555555.
.55655555555555.
.55655555555555.
.55555555555555.
..555555555555..
...5555555555...
..55..9aa9..55..
..55.9a99a9.55..
....99999999....
"""

# baba yaga's hut is the big picture of the game. it is drawn at twice the
# size, facing right, in the lower half of the sheet: its long side
# (sprite 128, 48 by 20: what shows of it below the top of the screen),
# its front (sprite 134, 32 by 20), and a foot (sprite 140, 16 by 8, the
# ankle at its top) with two more poses under it.
# the walls are built by build_hut() from these details.
HUT_WINDOW = """
55555555
5aa55aa5
5a955a95
55555555
5aa55aa5
5a955a95
55555555
66666666
"""
HUT_PORTHOLE = """
.55.
5aa5
5a95
.55.
"""
HUT_DOOR = """
..5555..
.522225.
52222225
52d22d25
52222225
52222a25
52d22d25
52222225
52222225
"""
HUT_SKULL = """
.777.
71717
77777
.7.7.
"""
HUT_LANTERN = """
.5.
5a5
aaa
5a5
"""
# 138: the potion bottle shown at the end, two sprites square. its liquid
# is drawn in blue (c) and shown in whatever colour was brewed.
BOTTLE = """
......4444......
......4444......
......7777......
.....7....7.....
.....7....7.....
.....7....7.....
....7......7....
...7........7...
..7.cccccccc.7..
.7cccccccccccc7.
.7c7cccccccccc7.
.7c7cccccccccc7.
.7cccccccccccc7.
..7cccccccccc7..
...7cccccccc7...
....77777777....
"""
# the legs and feet are a hen's pink, a colour nothing else in the game
# has, so that a foot planted beside a mushroom, the cauldron or the witch
# does not hide it
HUT_FOOT = """
......ee........
......ef........
.....eee........
.....eefe.......
....eeeeee......
..eeeefeeeeeee7.
7eeee.eeefe.....
......eeeeee7...
"""
# the foot again as it lifts and lands (sprite 156), its toes half
# curled, and in the air (sprite 172), its toes clenched under it
HUT_FOOT_HALF = """
......ee........
......ef........
.....eee........
.....eefe.......
....eeeeee......
..eeeefeeeeee...
.7eee.eeefee7...
.7.....eee7.....
"""
# 142: the lantern the hut carries on its prow, 11 by 19 and drawn at
# its own size, which is about half the area it had at twice the size of
# a smaller picture. wrought iron after a tavern lantern: spikes at the
# corners and middle of its crown, a domed cap, a finial with a ring
# under it. its panes are amber like the hut's windows, and it has a
# face: two arched panes for eyes, each with a flame in it, over a
# grille of teeth.
HUT_LAMP = """
5....5....5
5...555...5
55.55555.55
.555555555.
55555555555
555a555a555
55aaa5aaa55
55a7a5a7a55
55aaa5aaa55
55aaa5aaa55
55555555555
5a5a5a5a5a5
55555555555
.555555555.
..5555555..
...55555...
....555....
....5.5....
....555....
"""
HUT_FOOT_CLENCHED = """
......ee........
......ef........
.....eee........
.....eefe.......
....eeeeee......
...eeefeeee.....
..7ee..eee7.....
..7....e7.......
"""
# the legs themselves are not sprites: the game draws them solid
# (draw_limb in hut.lua).

# (speed, notes); a note is (pitch 0..63, waveform, volume, effect)
SOUNDS = [
    (3, [(24, 0, 3, 0), (30, 0, 3, 0), (36, 0, 2, 0)]),                      # 0 jump
    (4, [(36, 1, 4, 0), (43, 1, 4, 0), (48, 1, 3, 0)]),                      # 1 pick
    (5, [(20, 0, 5, 3), (12, 0, 4, 3), (24, 5, 3, 0)]),                      # 2 into the pot
    (6, [(18, 2, 5, 2), (15, 2, 5, 2), (12, 2, 5, 2), (9, 2, 4, 2),
         (6, 2, 3, 2)]),                                                     # 3 poisoned
    (8, [(24, 5, 4, 0), (28, 5, 4, 0), (31, 5, 4, 0), (36, 5, 5, 0),
         (40, 5, 5, 0), (43, 5, 4, 0), (48, 5, 3, 0)]),                      # 4 brewed
    (10, [(16, 0, 4, 0), (13, 0, 4, 0), (10, 0, 4, 0), (6, 0, 3, 0)]),       # 5 out of time
    (3, [(10, 4, 3, 0), (8, 4, 2, 0)]),                                      # 6 not needed
    (3, [(30, 6, 2, 0), (36, 6, 3, 0), (42, 6, 3, 0), (48, 6, 2, 0),
         (54, 6, 1, 0)]),                                                    # 7 the broom
]
REST = (0, 0, 0, 0)
# 13, after the tune's five: hee hee hee
CACKLE = (4, [(52, 4, 4, 2), REST, (52, 4, 4, 2), REST, (49, 4, 4, 2), REST,
              (49, 4, 3, 2), (45, 4, 3, 1)])

# the tune: cute and spooky. a music-box melody in a minor, a tiptoeing
# bass under it, and on the repeat a wavering ghost of a voice over the
# top. each list is four bars of eight steps; 0 is a rest. pitches count
# semitones from c0, so 45 is the a below middle c.
TUNE_SPEED = 18
MELODY_1 = [45, 0, 48, 0, 52, 0, 48, 0,  47, 0, 50, 0, 53, 0, 50, 0,
            45, 0, 48, 0, 52, 0, 57, 0,  56, 0, 52, 0, 51, 0, 52, 0]
MELODY_2 = [57, 0, 56, 0, 57, 0, 52, 0,  53, 0, 52, 0, 50, 0, 48, 0,
            47, 0, 48, 0, 50, 0, 53, 0,  52, 0, 0, 0, 40, 0, 0, 0]
BASS_1 = [21, 0, 28, 0, 21, 0, 28, 0,  26, 0, 33, 0, 26, 0, 33, 0,
          21, 0, 28, 0, 21, 0, 28, 0,  16, 0, 28, 0, 16, 0, 32, 0]
BASS_2 = [21, 0, 28, 0, 21, 0, 28, 0,  26, 0, 33, 0, 26, 0, 33, 0,
          26, 0, 33, 0, 26, 0, 33, 0,  16, 0, 28, 0, 16, 0, 0, 0]
GHOST = [57] * 8 + [53] * 8 + [52] * 8 + [56] * 8


def voice(pitches, waveform, volume, effect):
    return [(pitch, waveform, volume, effect) if pitch else (0, 0, 0, 0) for pitch in pitches]


SOUNDS += [
    (TUNE_SPEED, voice(MELODY_1, 0, 4, 5)),    # 8: triangle, each note fading
    (TUNE_SPEED, voice(MELODY_2, 0, 4, 5)),    # 9
    (TUNE_SPEED, voice(BASS_1, 1, 2, 5)),      # 10: tilted saw, soft
    (TUNE_SPEED, voice(BASS_2, 1, 2, 5)),      # 11
    (TUNE_SPEED, voice(GHOST, 5, 1, 2)),       # 12: organ with vibrato, faint
    CACKLE,
]

# the title's lullaby: slower and sparser than the forest's tune, a music
# box over a held organ drone (a, f, g, e and then a, f, d, e), with now
# and then a high twinkle.
LULLABY_SPEED = 24
LULLABY_1 = [57, 0, 0, 52, 0, 0, 48, 0,  50, 0, 0, 0, 52, 0, 0, 0,
             53, 0, 0, 52, 0, 0, 50, 0,  48, 0, 0, 0, 47, 0, 0, 0]
LULLABY_2 = [45, 0, 0, 48, 0, 0, 52, 0,  57, 0, 0, 0, 56, 0, 0, 0,
             53, 0, 0, 52, 0, 0, 50, 0,  52, 0, 0, 0, 0, 0, 0, 0]
DRONE_1 = [33] * 8 + [29] * 8 + [31] * 8 + [28] * 8
DRONE_2 = [33] * 8 + [29] * 8 + [26] * 8 + [28] * 8
TWINKLE_1 = [0] * 14 + [62, 0] + [0] * 14 + [59, 0]
TWINKLE_2 = [0] * 6 + [60, 0] + [0] * 14 + [63, 0] + [0] * 8

# the brew's fanfare, at twice the tune's pace so that its first half,
# sixteen steps, lasts the 70 frames before the pot boils over: an a minor
# arpeggio bubbling up with pops under it, then on the boil a major chord,
# the minor's third raised (c to c sharp), ringing out.
FANFARE_SPEED = 9
RISE = [33, 36, 40, 45, 36, 40, 45, 48, 40, 45, 48, 52, 45, 48, 52, 57]
FANFARE_LEAD = ([(pitch, 0, 2 + step // 6, 0) for step, pitch in enumerate(RISE)]
                + [(57, 0, 5, 0), (57, 0, 5, 0), REST, (52, 0, 4, 0), (57, 0, 5, 0), REST]
                + [(61, 0, 5, 0)] * 6 + [(61, 0, 3, 5), REST, REST, REST])
FANFARE_POPS = ([(36 + step * 5 % 11, 6, 2, 3) if step % 2 == 0 else REST for step in range(16)]
                + [(49, 5, 3, 0)] * 12 + [(49, 5, 2, 5), REST, REST, REST])
FANFARE_BASS = ([(21, 1, 1 + step // 6, 0) for step in range(16)]
                + [(33, 1, 4, 0)] * 2 + [(21, 1, 4, 0)] * 10 + [(21, 1, 2, 5), REST, REST, REST])

# then, while the potion glows, a warm music box in a major: the same
# tiptoe as the forest's tune, but brighter.
GLOW_MELODY = [57, 0, 52, 0, 49, 0, 52, 0,  54, 0, 50, 0, 47, 0, 50, 0,
               57, 0, 52, 0, 49, 0, 52, 0,  56, 0, 52, 0, 57, 0, 0, 0]
GLOW_BASS = [21, 0, 28, 0, 21, 0, 28, 0,  26, 0, 33, 0, 26, 0, 33, 0,
             21, 0, 28, 0, 21, 0, 28, 0,  28, 0, 32, 0, 21, 0, 0, 0]

# the pot gone cold: the melody's a sliding down a step at a time over a
# held low a, once, then quiet.
COLD_SPEED = 24
COLD_MELODY = [45, 0, 0, 44, 0, 0, 43, 0,  0, 42, 0, 0, 41, 0, 0, 0,
               40, 0, 0, 0, 0, 0, 0, 0,  33, 0, 0, 0, 0, 0, 0, 0]
COLD_BASS = [21] * 16 + [16] * 8 + [0] * 8

SOUNDS += [
    (LULLABY_SPEED, voice(LULLABY_1, 0, 3, 5)),    # 14: the title, a music box
    (LULLABY_SPEED, voice(LULLABY_2, 0, 3, 5)),    # 15
    (LULLABY_SPEED, voice(DRONE_1, 5, 1, 2)),      # 16: the drone, organ wavering
    (LULLABY_SPEED, voice(DRONE_2, 5, 1, 2)),      # 17
    (LULLABY_SPEED, voice(TWINKLE_1, 0, 2, 5)),    # 18: twinkles
    (LULLABY_SPEED, voice(TWINKLE_2, 0, 2, 5)),    # 19
    (FANFARE_SPEED, FANFARE_LEAD),                 # 20: the fanfare
    (FANFARE_SPEED, FANFARE_POPS),                 # 21
    (FANFARE_SPEED, FANFARE_BASS),                 # 22
    (TUNE_SPEED, voice(GLOW_MELODY, 0, 4, 5)),     # 23: the potion's glow
    (TUNE_SPEED, voice(GLOW_BASS, 1, 2, 5)),       # 24
    (COLD_SPEED, voice(COLD_MELODY, 1, 3, 2)),     # 25: gone cold
    (COLD_SPEED, voice(COLD_BASS, 5, 2, 0)),       # 26
]

# the trip's music, the forest's tune going strange as the doses mount.
# stage one (one or two doses): the melody wavers. stage two (three to
# five): it is a phaser's, and the bass sags a semitone flat. stage three
# (six on, and after the sit): faster, the melody backwards and sliding
# over a bass a tritone off, with ticking. the sit: a slow organ drone
# and a two-note sway. wearing off: the tune again, soft and wavering.
QUICK_SPEED = 12
SIT_SPEED = 32


def shifted(pitches, by):
    return [pitch + by if pitch else 0 for pitch in pitches]


TICKS = [40 if step % 4 == 0 else 0 for step in range(32)]
SWAY = [57] + [0] * 7 + [56] + [0] * 7 + [57] + [0] * 7 + [53] + [0] * 7
SOUNDS += [
    (TUNE_SPEED, voice(MELODY_1, 0, 4, 2)),                       # 27: stage one
    (TUNE_SPEED, voice(MELODY_2, 0, 4, 2)),                       # 28
    (TUNE_SPEED, voice(MELODY_1, 7, 3, 2)),                       # 29: stage two
    (TUNE_SPEED, voice(MELODY_2, 7, 3, 2)),                       # 30
    (TUNE_SPEED, voice(shifted(BASS_1, -1), 1, 2, 5)),            # 31
    (TUNE_SPEED, voice(shifted(BASS_2, -1), 1, 2, 5)),            # 32
    (QUICK_SPEED, voice(MELODY_1[::-1], 7, 3, 1)),                # 33: stage three
    (QUICK_SPEED, voice(MELODY_2[::-1], 7, 3, 1)),                # 34
    (QUICK_SPEED, voice(shifted(BASS_1, 6), 1, 2, 5)),            # 35
    (QUICK_SPEED, voice(shifted(BASS_2, 6), 1, 2, 5)),            # 36
    (QUICK_SPEED, voice(TICKS, 6, 2, 5)),                         # 37
    (SIT_SPEED, voice([21] * 32, 5, 2, 2)),                       # 38: the sit
    (SIT_SPEED, voice(SWAY, 7, 2, 5)),                            # 39
    (TUNE_SPEED, voice(MELODY_1, 0, 2, 2)),                       # 40: wearing off
    (TUNE_SPEED, voice(BASS_1, 1, 1, 5)),                         # 41
]
# the patterns. the first byte is 1 where a loop starts, 2 where it ends
# and 4 where the music stops; a channel of 0x40 and over is silent, and
# none uses the fourth channel, which is kept for the sound effects.
# 0-3, in play: the tune, then the tune again with the ghost, looping.
# 4-5, the title's lullaby, looping. 6, the fanfare, going on into 7, the
# glow, looping. 8, gone cold, once. 9-10, 11-12 and 13-14, the trip's
# three stages, each looping; 15, the sit, and 16, wearing off, each a
# loop of one.
MUSIC = [
    "01 080a4344",
    "00 090b4344",
    "00 080a0c44",
    "02 090b0c44",
    "01 0e101244",
    "02 0f111344",
    "00 14151644",
    "03 17184344",
    "04 191a4344",
    "01 1b0a4344",
    "02 1c0b4344",
    "01 1d1f0c44",
    "02 1e200c44",
    "01 21232544",
    "02 22242544",
    "03 26274344",
    "03 28294344",
]


def rows_of(text, width):
    rows = text.strip().split("\n")
    for row in rows:
        assert len(row) == width, "row %r is not %d wide" % (row, width)
    return [row.replace(".", "0") for row in rows]


def stamp(sheet, rows, sprite):
    left, top = sprite % 16 * 8, sprite // 16 * 8
    for y, row in enumerate(rows):
        sheet[top + y][left:left + len(row)] = row


def leaning(rows):
    """A mushroom's second dance step: its cap a pixel to the right of its stem.

    The bottom three rows of every mushroom are its stem and stay put.
    """
    return ["0" + row[:-1] for row in rows[:-3]] + rows[-3:]


def build_gfx():
    sheet = [["0"] * 128 for _ in range(128)]
    for number, rows in enumerate(mushroom_kinds()):
        stamp(sheet, rows, 64 + number)
        stamp(sheet, leaning(rows), 96 + number)
    for number, tile in enumerate(TILES + BATS + [BROOM]):
        stamp(sheet, rows_of(tile, 8), 16 + number)
    for number, (hat, hair, legs) in enumerate(WITCH_FRAMES):
        witch = (rows_of(WITCH_HATS[hat], 16) + rows_of(WITCH_HAIR[hair], 16)
                 + rows_of(WITCH_DRESS, 16) + rows_of(legs, 16))
        assert len(witch) == 16
        stamp(sheet, witch, 32 + number * 2)
    stamp(sheet, rows_of(CAULDRON, 16), 46)
    # the hut has the lower half of the sheet
    # its side, 36 wide: a window, a porthole, and a lantern at the front
    # corner
    stamp(sheet, build_hut(36, [
        (HUT_WINDOW, 8, 8, 7), (HUT_PORTHOLE, 4, 21, 8),
        (HUT_LANTERN, 3, 29, 8)]), 128)
    # its front, 32 wide, seen face on in the middle of a turn: the door,
    # with the skull over it
    stamp(sheet, build_hut(32, [
        (HUT_DOOR, 8, 12, 8), (HUT_SKULL, 5, 13, 2), (HUT_PORTHOLE, 4, 5, 9),
        (HUT_LANTERN, 3, 24, 8)]), 134)
    stamp(sheet, rows_of(BOTTLE, 16), 138)
    stamp(sheet, rows_of(WITCH_SITTING, 16), 170)
    stamp(sheet, rows_of(HUT_FOOT, 16), 140)
    stamp(sheet, rows_of(HUT_FOOT_HALF, 16), 156)
    stamp(sheet, rows_of(HUT_FOOT_CLENCHED, 16), 172)
    stamp(sheet, rows_of(HUT_LAMP, 11), 142)
    # the parts of the backdrop's trees, drawn black at their own size:
    # a clump of moss (0,88) 24 by 17, a toadstool's cap (24,88) 41 by 16,
    # and a dead tree's fork (0,107) 20 by 21
    for y, row in enumerate(build_backdrop_parts()):
        sheet[88 + y][0:80] = row
    # the victory ribbon's tails, two styles side by side at (96,88) and
    # (106,88), 10 by 11, in colour 14 with a fold in 2, both tinted to the
    # brew: a swallowtail, and a slant cut
    for style in range(2):
        for y, row in enumerate(build_tail(style)):
            sheet[88 + y][96 + style * 10:106 + style * 10] = row
    return ["".join(row) for row in sheet]


def build_tail(style):
    """A ribbon's left tail, 10 by 11: the end cut into a notch (style 0) or
    on a slant (style 1), and at its inner top corner the fold, darker."""
    rows = []
    for y in range(11):
        cut = max(0, 4 - abs(y - 5)) if style == 0 else y * 4 // 10
        row = ["0" if x < cut else "e" for x in range(10)]
        if y < 3:
            row[8] = row[9] = "2"
        rows.append(row)
    return rows


def build_backdrop_parts():
    """The parts forest.lua builds the backdrop's trees from, in colour 2.

    Each is drawn as forest.lua once drew it line by line, at full size: a
    clump of moss, an oval 23 by 7 with strands hanging from it; the cap of
    a toadstool, the top half of an oval 41 wide, with gills under it; and
    a fork of a dead tree's branch, reaching right (flipped for the left).
    The trunks and limbs stay lines in forest.lua.
    """
    rows = [["0"] * 80 for _ in range(40)]

    def dot(x, y):
        x, y = round(x), round(y)
        if 0 <= x < 80 and 0 <= y < 40:
            rows[y][x] = "2"

    def line(x0, y0, x1, y1):
        steps = max(abs(x1 - x0), abs(y1 - y0), 1)
        for step in range(int(steps) + 1):
            dot(x0 + (x1 - x0) * step / steps, y0 + (y1 - y0) * step / steps)

    # moss, its oval centred on (12,3)
    for y in range(7):
        for x in range(24):
            if ((x - 12) / 11.5) ** 2 + ((y - 3) / 3.5) ** 2 <= 1:
                dot(x, y)
    for strand in range(0, 21, 3):
        line(2 + strand, 3, 2 + strand, 8 + (strand * 7 + 5) % 10)
    # a toadstool's cap, its middle at (44,12), and its gills
    for y in range(13):
        for across in range(-20, 21):
            if (across / 20.5) ** 2 + ((y - 12) / 12.5) ** 2 <= 1:
                dot(44 + across, y)
    for gill in range(-17, 18, 4):
        line(44 + gill, 12, 44 + gill, 14)
    # a dead tree's fork, from the trunk at (0,19+12) reaching right
    reach = 14
    line(0, 39, reach, 28)
    line(reach, 28, reach * 1.3, 19)
    line(reach * 0.6, 32, reach * 0.5, 22)
    return ["".join(row) for row in rows]


def build_hut(width, details):
    """A view of the hut's body, 20 rows: a thatch eave, a wall of logs, a floor.

    `details` are (text, width, left, top) pictures laid over the wall.
    """
    body = [["0"] * width for _ in range(20)]
    # the eave: the straw's ends, hanging in strands of grey, brown and
    # pale, longer and shorter, so that its lower edge is ragged; moss on
    # its top here and there. between the ends that hang down is the dark
    # of the shade under the eave, not the sky.
    for y in range(4):
        for x in range(width):
            body[y][x] = "2"
            if y < 2 or (x * 5) % 7 > y:
                moss = y == 0 and (x * 7) % 13 < 4
                shade = (x * 7 + x // 4) % 6
                body[y][x] = ("3" if moss else "f" if shade == 0
                              else "4" if shade < 3 else "5")
    # the wall: logs four rows deep with dark seams between, and their
    # pale sawn ends at the two corners
    for y in range(4, 17):
        seam = (y - 4) % 4 == 3
        for x in range(3, width - 3):
            knot = (x * 5 + y * 3) % 41 == 0
            # pale knots, not orange: on the title the hut is a silhouette
            # in which only orange, yellow and white are let through
            body[y][x] = "2" if seam else "f" if knot else "4"
        if not seam:
            for x in (2, 3, width - 4, width - 3):
                body[y][x] = "f"
    # the floor, wider than the wall, with joists and things hanging
    for x in range(width):
        body[17][x] = "5"
        if 0 < x < width - 1:
            body[18][x] = "6" if x % 6 == 0 else "2"
        if x % 9 == 4:
            body[19][x] = "5"
    for text, detail_width, left, top in details:
        for y, row in enumerate(rows_of(text, detail_width)):
            for x, colour in enumerate(row):
                if colour != "0":
                    body[top + y][left + x] = colour
    return ["".join(row) for row in body]


def build_flags():
    flags = "".join("%02x" % TILE_FLAGS.get(sprite, 0) for sprite in range(256))
    return [flags[:256], flags[256:]]


def build_sfx():
    lines = []
    for speed, notes in SOUNDS:
        assert len(notes) <= 32
        body = "".join("%02x%x%x%x" % note for note in notes)
        lines.append("00%02x0000" % speed + body.ljust(160, "0"))
    return lines


def lua_list(module, name):
    """A split"..." list of numbers from one of the game's modules."""
    with open(os.path.join(HERE, module), encoding="utf-8") as handle:
        for line in handle:
            if line.startswith(name + "="):
                return [float(value) for value in line.split("=", 1)[1].strip().strip('split"').split(",")]
    raise ValueError("no %s in %s" % (name, module))


def potion_of(kinds, hues, wheel, order):
    """The potion a recipe of these kinds brews, as victory.lua's settle_potion does.

    Returns (slot, kind): the potion's colour's place in the cabinet's
    order, from 0, and its kind, 0 to 9.
    """
    x = y = 0
    for kind in kinds:
        hue = hues[(kind - 1) // 4]
        if hue >= 0:
            x += math.cos(hue * 2 * math.pi)
            y += math.sin(hue * 2 * math.pi)
    colour = 7
    if abs(x) + abs(y) > 0.1:
        spoke = math.floor(math.atan2(y, x) / (2 * math.pi) % 1 * 10 + 0.5)
        colour = wheel[spoke % 10]
    return order.index(colour), sum(kinds) % 10


def potion_masks():
    """Every potion each level's recipes can brew.

    For each level, every recipe the game could deal (level_wanted kinds,
    all different, no more than two of a family), and the potion it brews.
    The result is 9 levels by 9 colours, each a 10 bit mask of the kinds of
    potion of that colour the level can brew: what victory.lua reads at
    0x2800, two bytes each, to know when a level's potions are all found.
    """
    hues = lua_list("victory.lua", "family_hues")
    wheel = [int(c) for c in lua_list("victory.lua", "potion_wheel")]
    order = [int(c) for c in lua_list("victory.lua", "potion_order")]
    wanted = [int(n) for n in lua_list("data.lua", "level_wanted")]
    masks = []
    for count in wanted:
        level = [0] * 9
        for kinds in itertools.combinations(range(1, 29), count):
            families = [(kind - 1) // 4 for kind in kinds]
            if max(families.count(family) for family in families) > 2:
                continue
            slot, kind = potion_of(kinds, hues, wheel, order)
            level[slot] |= 1 << kind
        masks += level
    return masks


def build_map():
    """The map's 32 rows: the forest's 16 are made in the game; after them,
    from 0x2800, the potion masks (potion_masks), two bytes each."""
    data = bytearray(128 * 32)
    for number, mask in enumerate(potion_masks()):
        data[0x800 + number * 2] = mask & 0xff
        data[0x800 + number * 2 + 1] = mask >> 8
    return ["".join("%02x" % byte for byte in data[row * 128:row * 128 + 128])
            for row in range(32)]


def main():
    gfx = build_gfx()
    write_png(os.path.join(HERE, "sheet.png"), gfx[:96])
    tail = "\n".join(["__gfx__"] + gfx + ["__gff__"] + build_flags() + ["__map__"] + build_map()
                     + ["__sfx__"] + build_sfx() + ["__music__"] + MUSIC) + "\n"
    carts = ["witchcap.p8"] + sorted(glob.glob(os.path.join(HERE, "tests", "*.p8")))
    written = 0
    for cart in carts:
        path = os.path.join(HERE, cart)
        with open(path, encoding="utf-8", newline="") as handle:
            before = handle.read()
        after = before.split("__gfx__")[0].rstrip("\n") + "\n" + tail
        # a cart that is already right is left alone. twice, opening a cart
        # to write just after it had been used failed with "invalid
        # argument" and worked a moment later; the cause is not known.
        if after != before:
            write_cart(path, after)
            written += 1
    print("wrote art and sound into %d of %d carts" % (written, len(carts)))


def write_cart(path, text):
    for attempt in range(3):
        try:
            with open(path, "w", encoding="utf-8", newline="\n") as handle:
                handle.write(text)
            return
        except OSError:
            if attempt == 2:
                raise
            time.sleep(0.5)


if __name__ == "__main__":
    main()
