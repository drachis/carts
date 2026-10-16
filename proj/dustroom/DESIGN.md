# dustroom

A test room for platformer hero movement: one room, two screens wide, in
which a hero runs, jumps, dashes, slides down and runs up walls and jumps
off them, followed by a camera, with every run replayable. The user asked
for "a single room 2 screen wide test env ... that uses the player
movement and camera data along with replay as the foundation for a
platformer hero movement". The structure follows Dustforce's: its movement
and camera fields (from its scripting API, Dustscript) name this cart's
tuning, and its replays, like this cart's, are recorded input. It is the
foundation for a game's hero, not a game: there is nothing to collect or
finish.

## Rules of the build

1. Every tuning value is a named global in data.lua's record, named after
   Dustforce's field where one matches, so values can be measured and
   replaced one for one.
2. The hero takes one input bitmask a frame (btn()'s), and nothing in an
   update reads the clock or rnd: a replay is the same inputs from the
   same start, and must end on the same pixel.
3. The room is stamped from rectangles and slope tiles in gen_cart.py, not drawn by hand.
4. No comments in the Lua; notes in notes/<module>.md (CODE_NOTES.md).
5. PICO-8 is the only token counter (`py count_tokens.py dustroom.p8`).

## Memory map

| Where | Holds |
|---|---|
| Map cells 0..31 x 0..15 | the room: tile 1 solid, 2 and 3 slopes (45 degrees, rising right and left; solid on and below the diagonal) |
| Map cells 0..31 x 16..31 | the room's filth, a byte a tile: 1 top, 2 bottom, 4 left, 8 right face, 16 leaves (reloaded from the cart at each start) |
| Sprite flags | flag 0: a tile with something solid in it (1, 2, 3) |
| Sprites | 1 the wall tile; 2-3 the slopes (the wall tile cut by gen_cart.py); 16-20 the hero's poses (ground, run, air, wall, dash); 21-22 the light slash (side, up); 32-35 and 48-51 the heavy slash (side, up; 16x16) |
| `cartdata` | nothing |

## The game

- Left and right run; O jumps (hold for height), and O in mid-air or
  down+O on the ground dashes (once in the air until landing); X
  attacks: a tap is a light swing, holding past a moment then letting go a
  heavy one; up or down aims it; a swing cleans the dust it reaches; pressing into a wall slides down it,
  and moving up into it runs up it for a moment; O on a wall jumps off;
  down in the air falls faster (a heavy fall); up into a ceiling clings
  to it and runs along it for a moment (a roof run).
- The floor has a one-tile hill and a ramp up to the right step: the
  hero runs up and down 45 degree slopes on the ground without leaving them.
- Dust lies on the room's surfaces (floors, walls, the ceiling) and
  leaves on top of some; the hero cleans whatever it touches, with a puff.
  The HUD counts the dirty faces left.
- The camera eases after the hero, leads in the direction of travel, and
  stops at the room's ends.
- Every run is recorded from the room's start. The pause menu has
  "replay run" (play the recording back; any fresh press ends it) and
  "restart room". The press that chooses a menu item belongs to the menu:
  it neither jumps nor interrupts a replay.
- Sounds: a jump, a higher wall jump, a dash whoosh, a landing thud, a
  light and a heavy swish, a faint sweep for dust and a rustle for leaves
  (sfx 0-7, written by gen_cart.py).
- The HUD shows the mode and frame, and the hero's state and speeds, for
  tuning.

## Tests

    py run_tests.py --no-comments
    py count_tokens.py dustroom.p8

- test_boot: the real cart from its first frame through a scripted run
  (run, jump into the pillar, wall run, wall jump, dashes), then the
  replay of that run, started with O held as from the menu, which must
  not be interrupted and must end on the live run's exact position, with
  the dust restored at its start and as much left at its end.
- test_moves: each move alone, with its numbers printed as "measure"
  lines: frames to top speed, held against tapped jump height, landing
  flush, running over the hill and up and down the ramp without leaving
  the ground, heavy fall against a plain fall, ground and air dash, wall slide speed, wall run length and climb, roof run length and cling,
  wall jump direction, dust cleaned under a run and restored by a reset, light and heavy
  attacks' reach on the pillar, each move's sound, a held menu press at restart, and the camera at
  both ends of the room.

## Not built yet, or not checked

- Nobody has played this build; the feel of the values is untested.
- The values are this cart's own, not Dustforce's: its real numbers are in
  its compiled scripts, not read yet, and in other units.
- Slopes are one angle (45 degrees) and do not change the run speed
  (Dustforce's slopes do, unmeasured); no roof run or wall run on them.
- The sounds have not been heard by anyone: they are written as data,
  and the tests check only that each move plays its sound.
- No enemies: attacks only clean.
- Cleaning by touch is my reading of Dustforce, not checked against it.
- Replays live only in memory: they are lost when the cart restarts. They
  will not fit PICO-8's 256 bytes of cartdata (a replay is up to 7200
  frames of input).
