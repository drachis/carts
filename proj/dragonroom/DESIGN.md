# dragonroom

A test scene for a dragon player character, to be built on before there is
a game around it. The user asked for a dragon in "2.5d / 3d sprites" that
"use[s] IK for movement on the ground", has a breath weapon and wings, is
5 m tall, and whose colour the player picks, which "set[s] the pixel art
color and breath weapon type"; the scene is "3/4 view and a 25m x 25m
plane to explore on"; the user later asked for four times the area, and
it is 50 m by 50 m. It pulls from dustroom (the tuning record, the
easing camera with lookahead) and witchcap (the
hut's planted feet, two-bone knees and solid drawn limbs, turning in 2.5D).
From the wyrm carts (wyrmfire, wyrmdeep) it takes buildings that burn on
their own once lit and leave a ruin, made of wood and stone blocks. There is nothing to collect or
finish yet.

## Rules of the build

1. The world is 3D in metres: x across, z towards the camera, y up. It is
   drawn with one orthographic three quarter projection (`project`), so the
   dragon turns to any angle with no extra art.
2. The dragon is built from parts placed in 3D each frame (tubes, spheres,
   solid limbs, membrane fans), sorted by nearness and drawn back to front.
3. It is drawn in red's colours and recoloured by the draw palette, so a
   colour is one line of data and sprite parts added later recolour too.
4. Every tuning value is a named global in data.lua's record; colours and
   breaths are rows of a table. A new colour or breath is a line of data.
5. The dragon takes one btn() bitmask a frame, and nothing reads the
   clock; every run starts with `srand(0)`, so a run is the same inputs
   and the same dice from the same start and ends on the same spot.
6. No comments in the Lua; notes in notes/<module>.md (CODE_NOTES.md).
7. PICO-8 is the only token counter (`py count_tokens.py dragonroom.p8`).
8. 30fps (`_update`), which the user chose for the frame time. Every frame stays under 90% of the CPU (test_cpu,
   test_boot). Work is spread across frames: resting blocks sleep until
   something wakes them, soldiers rethink every few frames and keep
   walking in between.

## Memory map

| Where | Holds |
|---|---|
| Sprites 64-67 (and 80-83 below) | the soldier, 8x16: two walk frames, a spear thrust, burning |
| Sprites 68-75 and 84-91 | the soldier tumbling, turned by quarters in 16x16 cells; 70 is the thrown corpse |
| Sprites 96-107 and 112-123 | corpses by cause, 16x16: charred, lightning skeleton, poisoned, frozen in ice, acid puddle, crushed |
| Map, flags | nothing |
| sfx 0-4 | the five breaths (fire, lightning, poison, frost, acid), noise, retriggered while breathing |
| sfx 5-11 | a footstep, a wing beat, a block breaking, a scream, a blow on the dragon, the pounce's snap, overheating's hiss |
| `cartdata` | nothing |

## The game

- **The picker** comes first: the dragon turns slowly in the middle of the
  plane, its feet stepping round under it. Left and right change its
  colour; each change opens its wings and gives a short breath to show
  what it breathes. O or X begins.
- **Colours and breaths:** red breathes fire (rolls along the ground,
  scorches it), blue lightning (fast jagged streaks that strike the
  ground), green poison (a slow rising dithered cloud), white frost (a
  cone that frosts the ground) and black acid (an arcing stream that
  pools). Marks fade after ten seconds.
- **Controls, like a mech's:** up and down move a throttle that stays
  where it is left, from a slow reverse to a full run; left and right turn
  the legs to the dragon's own left and right, on the spot at no throttle.
  At full throttle it gallops: the feet land one at a time (hinds, then
  fores, then a moment airborne), the legs swing far forward and back,
  the body rocks and dust kicks up. The hips and tail swing round behind;
  the tail is stiff where it leaves the hips and looser towards its tip.
  It stays 1.5 m inside the plane's edges.
- **Legs:** four, each a thigh and shin found by two-bone IK from the hip
  to a planted foot. Feet stay planted while the body moves over them; the
  diagonal pairs step in turn (a trot) when a foot falls too far behind
  its rest spot, landing ahead of it; once stopped, the feet settle back
  under the body.
- **Body:** neck, torso and tail are tapered tubes with back spikes; head,
  snout and jaw are spheres, with horns and eyes. A band in the belly
  colour runs along the underside from the chin to the tail. Each of three pieces
  (torso, tail, neck with head) has one outline round its shape and no
  lines between its sections, and no line where tail and neck join the
  torso; the pieces and the legs are drawn nearest last, so the tail goes
  behind a leg or the torso rather than through it. The standing head top is
  5 m up; it rises to about 5.2 m at the top of a step.
- **Buildings** are stacked boxes of wood or stone, turned so two sides
  show: a wooden cottage (walls and a roof) at (33, 17), a stone tower of
  twelve blocks and a cap at (15, 16), a low stone wall at (33, 34), round
  the dragon's start in the middle. Walking
  into them is blocked and stops the dragon dead (it cannot run up speed
  against a wall), and breath stops at their walls. A dash
  knocks blocks flying with the dragon's momentum, spinning; the dragon
  loses speed by their mass, so stone stops it dead where wood only slows
  it, with an impact to match, and a wooden wall hit hard enough breaks
  straight into struts. A block left with nothing under it falls, so
  knocking out a tower's base brings it down. Blocks that land hard
  break: wood into long struts, stone into rubble cubes, which lie where
  they fall. Damaged stone chips off a cube each time it loses a quarter
  of its strength, so it crumbles rather than darkening. Fire and lightning set wood alight; it spreads to touching
  wood, chars, and falls to charred struts. Acid eats stone; fire barely
  marks it; frost puts fires out. Flying blocks knock soldiers over.
- **The swarm:** 36 soldiers march in from just off screen and mob the
  dragon, each keeping his own distance on a ring round it, and jab at it.
  A dash through them throws them flying, tumbling, and a thrown
  body knocks down whoever it lands among; each hit freezes the frame for
  a moment, shakes the view side to side and costs the dragon a little
  speed. Walking only shoves them aside. Fire and lightning set them
  running in circles, burning and screaming, before they drop charred;
  poison, frost and acid kill them where they stand, frost slowing them
  first. A foot landing on one crushes him. Each leaves a body that shows
  what killed him: charred, a lightning skeleton, green and bloated,
  frozen standing in a block of ice, a puddle of acid with bones in it,
  flattened, or thrown. The fallen are replaced eight seconds later,
  16 m from the dragon.
- **Heat:** breathing builds heat (lightning hottest, then fire and acid,
  poison and frost cool), and so do dashing and the slam. It vents
  slowly, faster with the wings open, and past 60% the wings open by
  themselves. At 100% the dragon overheats: for two seconds it cannot
  breathe, dash or pounce, it coasts to a stop and steam rises off it,
  with a hiss; then it comes back at half heat. Fire held nonstop
  overheats in under four seconds.
- **Health:** the dragon has 100; a blow makes it flash white. At 0 "the
  horde wins" and the scene restarts.
- **O** breathes: the jaw opens and the head lowers, and it walks more
  slowly. While breathing, left and right twist the neck up to 60 degrees
  either side instead of turning the legs, so the breath can sweep across
  a crowd while the legs keep their course; let go and the head eases back
  to centre. **X** tapped is a pounce, like a dog clearing a hurdle: a short
  crouch, then a leap about 2.4 m high and 9.6 m (1.5 body lengths)
  forward that cannot be steered, front legs reaching ahead, hind legs
  pushing off behind then tucking, jaws opening as it falls; landing is a
  body slam: the frame freezes and shakes, a ring of dust bursts out, a
  soldier underneath is crushed, and a shockwave runs out across the
  ground to 5 m, throwing soldiers and jolting low blocks as it reaches
  them (wood near it breaks, towers lose their footing). **X** held is a
  dash: low, at more than twice walking speed, steering stiffly, wings half
  open; let go, it brakes but slides a little. The wings have no button.
- **Camera:** eases after the dragon and leads where it faces.
- **Pause menu:** change colour (back to the picker), restart. (Dustroom's
  input replay was cut to pay for throttle, twist and heat.)
- **HUD:** the breath and the throttle; the heat gauge (orange, red past
  the venting point, flashing white when overheated) over the health
  bar (green); at the bottom the buttons.

## Tests

    py run_tests.py --no-comments
    py count_tokens.py dragonroom.p8

- test_boot: the real cart: the picker through all five colours, then
  begin, walk a route, breathe, dash. Dumps the picker for each colour.
- test_tour: each of the five breaths in turn (dumps breath_<name>), a
  draw straight after a restart, and every frame under 90% CPU (ignoring
  the frames after a screen dump, which read double).
- test_gait: walks, stops, turns back, goes diagonally, pivots, turns, dashes, dash-turns and pounces, and turns
  round, and fails if a planted foot moves, both pairs of feet are up at
  once, a leg is stretched past its bones, the dragon leaves the plane,
  the feet are not back at rest after stopping, a straight walk takes too
  few steps, or the standing height is not 5 m.
- test_cpu: the whole game, dragon drawn, breathing fire for ten seconds;
  fails on a frame over 90%. Uses tests/log.lua (the log and the crash
  catcher without dump.lua's screen dumps), because the game leaves it 150
  tokens.
- test_blocks: the buildings must stand untouched for five seconds; a
  dash into the cottage must move blocks and break wood into debris; a
  dash into the tower must stop the dragon harder than wood; walking into
  the tower must not knock it or enter it. Dumps both dashes.
- test_fire: fire must spread through the cottage and burn it down in
  twenty seconds; acid must eat stone more than three times as fast as
  fire and leave rubble cubes (dumps stone_rubble). Dumps the fire and the ruin. (Split from test_blocks to fit.)
- test_pounce: the pounce must rise a metre, carry three, keep the legs
  within their bones and come down. Films the whole leap (pounce_<frame>).
- test_slam: the slam must throw soldiers, freeze frames and crush the
  one underneath; a slam beside the cottage must move blocks.
- test_swarm: the swarm must gather round and wound the dragon; a dash
  through a column of ten must fling at least eight and freeze frames;
  walking into them must throw no one; a thrown body must knock another
  down. Dumps the mob and the charge.
- test_burn: each breath must fell some of six in front of it, and fire
  and lightning must set them burning, and each must leave its own corpse
  (dumps corpse_<breath>); a foot must crush flat; at 0 health the
  scene must restart; fire held nonstop must open the wings to vent, then
  overheat, must not breathe while overheated and must breathe again
  after. (Split from test_swarm: the game and both together pass 8192
  tokens.)
- tests/golden.p8 (not in the suite): the whole game through the picker
  and a scripted run for each colour, 2565 frames, one line a frame of
  state and a screen checksum; `py golden_compare.py compare --run "py
  run_tests.py tests/golden.p8" --log tests/golden.p8l --base
  tests/golden.base` proves a refactor changed nothing (save the base
  first on the code before it). tests/probe_cpu.p8 times each update and
  draw part.
- test_turn: a U-turn, with each spine joint's worst
  bend measured; fails if the tail's first joint bends as much as its tip.
  Then O with right held must twist the neck fully without moving the
  heading, and the neck must come back to centre once let go.

Every other test cart (gait, swarm, burn, blocks, fire, slam, turn,
boot, tour, pounce)
include tests/no_body.lua instead of body.lua: the dragon's drawing is
1500 tokens they do not need, and without it they fit beside the game.
Only test_cpu and tests/golden.p8 include it. tests/film.p8 (not in the
suite, run by hand) films the dragon alone with stand-ins for the
buildings and the swarm (tests/film_world.lua): its script is
frames:buttons:dump-every stretches.

## Not built yet, or not checked

- The game is 8041 of 8192 tokens. tests/golden.p8 no longer fits beside
  it, so refactors cannot be proven until the game shrinks.

- Nobody has played this build; the feel of the walk, turn and breath is
  untested.
- The sounds have not been heard by anyone.
- No flying: the wings only open and beat.
- The dragon is all shapes; no sprite parts yet. Its look has not been
  compared with a reference picture.
- Blocks only turn about the vertical: they spin and fall but never tip.
- No captain or other kinds of soldier.
