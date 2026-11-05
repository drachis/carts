# dragonroom

A test scene for a dragon player character, to be built on before there is
a game around it. The user asked for a dragon in "2.5d / 3d sprites" that
"use[s] IK for movement on the ground", has a breath weapon and wings, is
5 m tall, and whose colour the player picks, which "set[s] the pixel art
color and breath weapon type"; the scene is "3/4 view and a 25m x 25m
plane to explore on". It pulls from dustroom (the tuning record, the
easing camera with lookahead, recorded-input replays) and witchcap (the
hut's planted feet, two-bone knees and solid drawn limbs, turning in 2.5D).
From the wyrm carts (wyrmfire, wyrmdeep) it takes buildings that burn on
their own once lit and leave a ruin. There is nothing to collect or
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
   clock; every run starts with `srand(0)`, so a replay is the same inputs
   and the same dice from the same start and ends on the same spot.
6. No comments in the Lua; notes in notes/<module>.md (CODE_NOTES.md).
7. PICO-8 is the only token counter (`py count_tokens.py dragonroom.p8`).
8. 30fps (`_update`), which the user chose for the frame time. Every frame stays under 90% of the CPU (test_cpu,
   test_boot).

## Memory map

| Where | Holds |
|---|---|
| Sprites 64-67 (and 80-83 below) | the soldier, 8x16: two walk frames, a spear thrust, burning |
| Sprites 68-75 and 84-91 | the soldier tumbling, turned by quarters in 16x16 cells; 70 is the corpse |
| Map, flags | nothing |
| sfx 0-4 | the five breaths (fire, lightning, poison, frost, acid), noise, retriggered while breathing |
| sfx 5-10 | a footstep, a wing beat, the cottage falling in, a scream, a blow on the dragon, the lunge's snap |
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
- **Walking:** the arrows give a direction on the plane. The dragon turns
  towards it at a heavy creature's rate, pivoting in place for a big turn
  before it walks; the hips and tail swing round behind. The tail is stiff
  where it leaves the hips and looser towards its tip. It stays 1.5 m
  inside the plane's edges.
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
- **The cottage** stands at (17, 7), turned so two walls show: a 5 by
  4 m box with a thatched roof to 5.5 m, a door and windows, drawn as
  faces that point at the camera. It blocks the dragon. Fire and
  lightning set it alight and it burns down on its own about eight
  seconds later, faster while breathed on; acid eats it without fire;
  frost hardly scratches it and puts its fire out; poison does nothing to
  it. Burning, flame rises off its roof and its windows glow; below a
  third of its health it chars; at none it falls in to a smoking shell
  that can be walked over. Restart rebuilds it.
- **The swarm:** 36 soldiers march in from the plane's edges and mob the
  dragon, each keeping his own distance on a ring round it, and jab at it.
  A dash or lunge through them throws them flying, tumbling, and a thrown
  body knocks down whoever it lands among; each hit freezes the frame for
  a moment, shakes the view side to side and costs the dragon a little
  speed. Walking only shoves them aside. Fire and lightning set them
  running in circles, burning and screaming, before they drop charred;
  poison, frost and acid kill them where they stand, frost slowing them
  first. A foot landing on one crushes him. The fallen are replaced from
  the edges two or three seconds later.
- **Health:** the dragon has 100; a blow makes it flash white. At 0 "the
  horde wins" and the scene restarts.
- **O** breathes: the jaw opens and the head lowers, and it walks and turns
  more slowly. **X** tapped is a lunge: a crouched burst of about 4 m
  with the head darting forward and the jaws snapping. **X** held is a
  dash: low, at more than twice walking speed, steering stiffly, wings half
  open; let go, it brakes but slides a little. The wings have no button.
- **Camera:** eases after the dragon and leads where it faces.
- **Pause menu:** change colour (back to the picker), replay run, restart.
  A replay plays the run since the last start; any fresh press ends it.
- **HUD:** mode and frame, the breath, the dragon's position and the CPU
  used; at the bottom the buttons.

## Tests

    py run_tests.py --no-comments
    py count_tokens.py dragonroom.p8

- test_boot: the real cart: the picker through all five colours, then
  begin, walk a route, breathe, open the wings, breathe each of the five
  breaths, then replay the run, which must end on the live run's spot.
  Fails on any frame over 90% CPU (ignoring the frames after a screen
  dump, which read double). Dumps the picker for each colour and each
  breath.
- test_gait: walks, stops, turns back, goes diagonally, pivots, turns, dashes, dash-turns and lunges, and turns
  round, and fails if a planted foot moves, both pairs of feet are up at
  once, a leg is stretched past its bones, the dragon leaves the plane,
  the feet are not back at rest after stopping, a straight walk takes too
  few steps, or the standing height is not 5 m.
- test_cpu: each breath for five seconds from a fresh start: the worst
  update and frame CPU, the puffs and marks alive; fails over 90%.
- test_building: each breath on the cottage from the same spot: its
  health lost, whether it burns; fire left alone must burn it down
  (dumps lit, burning, ruin); frost must put a fire out; poison must do
  nothing to it; the dragon walking into it must stay outside it.
- test_swarm: the swarm must gather round and wound the dragon; a dash
  through a column of ten must fling at least eight and freeze frames;
  walking into them must throw no one; a thrown body must knock another
  down; each breath must fell some of six in front of it, and fire and
  lightning must set them burning; a foot must crush; at 0 health the
  scene must restart. Dumps the mob, the charge and the burning.
- test_turn: a U-turn, filmed (turn_1..8), with each spine joint's worst
  bend measured; fails if the tail's first joint bends as much as its tip.

## Not built yet, or not checked

- Nobody has played this build; the feel of the walk, turn and breath is
  untested.
- The sounds have not been heard by anyone.
- No flying: the wings only open and beat.
- The dragon is all shapes; no sprite parts yet. Its look has not been
  compared with a reference picture.
- One cottage. No captain or other kinds of soldier.
- Replays live only in memory.
