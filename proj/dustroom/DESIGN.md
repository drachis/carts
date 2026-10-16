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
3. The room is stamped from rectangles in gen_cart.py, not drawn by hand.
4. No comments in the Lua; notes in notes/<module>.md (CODE_NOTES.md).
5. PICO-8 is the only token counter (`py count_tokens.py dustroom.p8`).

## Memory map

| Where | Holds |
|---|---|
| Map cells 0..31 x 0..15 | the room (tile 1 is solid) |
| Sprite flags | flag 0: solid |
| Sprites | 1 the wall tile; 16-20 the hero's poses (ground, run, air, wall, dash) |
| `cartdata` | nothing |

## The game

- Left and right run; O jumps (hold for height); X dashes (on the ground,
  or once in the air until landing); pressing into a wall slides down it,
  and moving up into it runs up it for a moment; O on a wall jumps off.
- The camera eases after the hero, leads in the direction of travel, and
  stops at the room's ends.
- Every run is recorded from the room's start. The pause menu has
  "replay run" (play the recording back; any fresh press ends it) and
  "restart room". The press that chooses a menu item belongs to the menu:
  it neither jumps nor interrupts a replay.
- The HUD shows the mode and frame, and the hero's state and speeds, for
  tuning.

## Tests

    py run_tests.py --no-comments
    py count_tokens.py dustroom.p8

- test_boot: the real cart from its first frame through a scripted run
  (run, jump into the pillar, wall run, wall jump, dashes), then the
  replay of that run, started with O held as from the menu, which must
  not be interrupted and must end on the live run's exact position.
- test_moves: each move alone, with its numbers printed as "measure"
  lines: frames to top speed, held against tapped jump height, landing
  flush, ground and air dash, wall slide speed, wall run length and climb,
  wall jump direction, a held menu press at restart, and the camera at
  both ends of the room.

## Not built yet, or not checked

- Nobody has played this build; the feel of the values is untested.
- The values are this cart's own, not Dustforce's: its real numbers are in
  its compiled scripts, not read yet, and in other units.
- No sound, no slopes, no attacks (Dustforce's light and heavy attacks),
  no heavy fall, no roof run, no dust to clean.
- Replays live only in memory: they are lost when the cart restarts.
