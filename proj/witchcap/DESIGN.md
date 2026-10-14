# Witchcap

"Witches looking for mushrooms in the forest to make potions." A side
scroller and a scavenger hunt: a witch has a recipe to fill and limited time
to fill it. There are "no enemies, but there are tricky ingredients which
can ruin the potion and may poison you". The cauldron is in the centre of
the level and she gathers from all around it. The forest is different on
each play, and she races her own earlier brews.

The feeling it is after: hurrying through a swamp wood at night, reading
mushrooms at a glance, and being punished only by her own haste, with Baba
Yaga's hut lumbering along behind for company.

## Rules of the build

1. Tuning is text parsed at boot (`data.lua`), including the three rows
   that define the nine levels.
2. Art, sound and music are drawn as text in `gen_cart.py`, which rewrites
   every cart's `__gfx__`, `__gff__`, `__sfx__` and `__music__`. Look at
   `sheet.png`.
3. Mushrooms are kinds 1 to 28: seven families of four forms (redcaps,
   bluecaps, goldcups, moonpuffs, duskbells, mosshoods, morels), kind
   `family*4+form+1`, sprite `63+kind`, with the leaning dance step 32
   sprites on. No form is the good one; the recipe names its own.
4. PICO-8 is the only token counter (`py count_tokens.py witchcap.p8`).
5. The game runs at 60fps (`_update60`). Counters that only count down are
   clamped with `max()`.
6. Colours are kept apart: the hut's legs are pink, the cauldron black,
   the witch lavender, and no mushroom shares them.
7. The forest is a cylinder. Places are plain numbers that are never
   wrapped; only reading and drawing the map wraps (`tile_at`), and
   `near(x)` gives the copy of a place nearest the witch.

## Memory map

| Where | Holds |
|---|---|
| Map rows 0..15 | The forest, written by `make_forest` at the start of a run |
| Sprites 16..21 | Ground tiles, the branch, two bat frames, the broom |
| Sprites 32..46 | The witch's seven frames, and the cauldron |
| Sprites 96..127 | The 16 mushrooms and their leaning steps |
| Sprites 128 on | The hut's side and front, the potion bottle, three foot poses, the lantern, the witch sitting down. The map's lower half shares this memory and is not used |
| Sprite flags | 0: solid ground. 1: a branch, stood on but jumped up through |
| `cartdata` slot 1 | The highest level unlocked |
| `cartdata` slots 11..19 | The fastest brew of each level, in frames; 0 when there is none |

## Files

| File | Owns |
|---|---|
| `data.lua` | Tuning numbers and the level rows |
| `forest.lua` | `make_forest`, the mushroom list, the backdrop (stars, trees, far bats), the foreground (creepers, near bats), the moon, drawing the level |
| `witch.lua` | The witch: running, jumping, landing, the broom, the cackle, her frames |
| `hut.lua` | Baba Yaga's hut: following, gait, balance, turning, drawing |
| `potion.lua` | The recipe, picking, poison and its dose, delivering to the cauldron |
| `effects.lua` | Sparks, the shake of the view, mushrooms flying to the pot, the poison trip |
| `title.lua` | The title screen, as pieces each drawn by a function of its own |
| `victory.lua` | The brewed potion: its colour, bottle, strangeness and mood, and the sequence that shows it off |
| `main.lua` | Modes, the loop, levels, HUD and the failure screen |

## The game

- **Controls:** left and right run, O jumps (hold for height), X picks the
  mushroom she is standing at, up flies the broom, down cackles: a green "hee hee hee!" that is let go where she says it and drifts off on the breeze like smoke.
- **The forest** is 128 tiles round, eight screens, with no edges. It is
  cut into cells five columns wide; the ground changes height only
  between cells, by two tiles at most, and sits low on the screen. Half
  the cells have a branch three tiles above their ground. Every cell
  outside the clearing has one mushroom, on the ground or on its branch:
  22 in all.
- **The clearing** is three cells, flat and bare, with the cauldron at its
  centre. She starts there.
- **The mushrooms** are redcaps, bluecaps, goldcups and moonpuffs, each in
  four forms a pixel or two apart. They dance between two sprites.
- **Levels:** nine. The recipe wants 1, 2, 3, 4, then 5 different
  mushrooms. Imposters, which are other forms of the wanted mushrooms'
  families, number 0, 2, 4, 7, 10, 13, then 17. The rest of the 22 are
  of families the recipe does not use. Every level has 60 seconds on the
  clock, and a par to beat: 20, 35, 45, 55, 60, 60, 55, 50 and 45
  seconds, shown on the title and beside the time brewed, which is green
  when it beats par. Brewing the highest level unlocked unlocks the
  next, and X goes on to it. On the title and after a failure, up and
  down choose among the unlocked levels (not left and right, which move
  her). The level is shown in the
  status bar.
- **The recipe** never asks twice for a kind, takes at most two from a
  family, and never uses one family, picked afresh each run. It runs
  along the bottom of the screen; a slot is boxed yellow once that
  mushroom is in her basket or in the air, green once it is in the pot.
- **Picking** a mushroom the recipe still wants puts it in the basket, in
  a burst of gold. Picking anything else ("a changeling!") poisons her,
  in a green cloud that jolts the view. Poison costs time and nothing
  else: what she has gathered is never spoiled, and picking a right
  mushroom does not clear it.
- **Doses.** Poison stays in her for eleven seconds. A wrong mushroom in
  that time is a bigger dose, with no ceiling, and starts the eleven
  seconds again; left alone for eleven seconds she is clean and the
  next is a first dose. What she feels trails off and is gone in the
  last quarter, so a mistake at ten seconds, feeling nothing, still
  counts as the next dose. She is slowed by a fifth at one dose and to
  a third at eight, less as it trails off. At nine she sits down where
  she is for five seconds, with a ring of little mushrooms going round
  her head, and can do nothing. When she gets up she can tell the
  mushrooms apart again.
- **Poison is a short trip**, and it grows with the dose, each stage
  coming with a further mistake within the eleven seconds: the ripples
  from the first, her own colours from the third, the mushrooms
  shape-shifting from the sixth, and sitting down at the ninth.
  - From three doses she pulses through colours herself.
  - An aura of ripples about her, like rings on water: each ring of
    turned colour is born at her, spreads outward, thins and is gone;
    none draws back in. They reach three times her size across at one
    dose and five times at nine, with up to four on their way at once.
    Their strength is eased, so another wrong mushroom deepens what is
    there and does not start it again, and they go on faintly for the
    whole eleven seconds. They are drawn behind her and the mushrooms.
  - Nothing is moved and nothing goes by rows: no pixel leaves its
    place, the view is not shaken, and the status bar is not touched.
    (A sideways ripple of the screen's rows, a shake at high doses, and
    bands wider than the screen, which showed as flat stripes, were all
    tried and taken out.)
  - The mushrooms dance up to three times as fast. From six doses, for
    as long as she feels it, each is drawn as the same form of another
    family on every beat, never its own, so nothing growing can be told
    from anything else. A right mushroom picked then is eaten and
    poisons her like any other, and a mushroom the recipe does not want
    turns into one somewhere in the forest, so the recipe can still be
    finished once her head has cleared. And the world will not stay in
    place away from her: the ground towards the edges of the screen is
    out of its shape and rippling, and settles into place as she comes
    near it, as the forest does when she first arrives from the title.
    From three doses it does so too, but softly, at two fifths.
- **From the title** the hut stays where it was on the screen, mid-step,
  and the ground starts level and takes its shape in a ripple running
  out from her, the mushrooms coming up with it. Between runs, too, the
  hut is not put back: it stays beside her.
- **The cauldron:** when she is over it, standing, jumping or flying, her basket empties, each
  mushroom flying from her to the pot in an arc. The potion is brewed
  when the last one lands.
- **The broom** carries her a screen's width the way she faces, level at
  the height she called it from, so a jump and then the broom flies at
  the top of the jump. It lifts only for ground in its way, eased so
  that it swoops, and then rests four seconds. A small broom by the
  clock shows how rested it is. Poisoned, it flies drunk: at a walking
  pace, wobbling up and down, more with the dose, the way she faced.
- **Victory:** the pot boils over in the potion's colour, bursts, and a
  bottle rises to the middle of the screen, with the time taken and the
  level's best. Its colour is the mushrooms' colours mixed as paints mix,
  round a wheel of hues (each family has a hue, the white moonpuffs
  none): red and blue brew plum, blue and gold green, red and gold amber,
  moss and violet blue, and moonpuffs alone moonlight. It is named for
  its colour. Its glints are the colour across the wheel; its bubbles,
  and two slow swirls through it, are the gathered mushrooms' own
  colours.
  What went in also picks its bottle, one of five shapes, and a
  strangeness: none, the bottle walking on little hen's legs, an eye
  inside that looks about and blinks, or a mushroom of the recipe
  floating in it. Under par it is lively: full to the shoulder, bobbing,
  its bubbles quick; over par, drowsy: half full, swaying, its bubbles
  slow, and it says so in its name. `test_potions` draws them all
  (potions.png).
- **The victory screen** leaves the witch and the pot in view: the
  potion's name on a ribbon across the top, the potion under it, and in
  place of the status bar: X to gather on (the next level), O to brew
  this one again, down for the title; the time, the par and the best,
  green under par and yellow for a new best.
- **The cabinet**, opened with O on the title (its doors swing open): a
  page for each level, turned with left and right, holding every potion
  that level's recipes can brew (28 on level 1, 83 on level 2, 80 from
  level 3), three to a shelf, scrolled with up and down. A potion found is
  drawn as it was brewed, lively or drowsy, its kind named under it; one
  not yet found is a question mark in its colour. The page's heading
  counts them, and a level whose potions are all found has a star by its
  name there and on the title and level picker. The potions each level
  can brew are worked out by gen_cart.py and kept in the cart's map from
  0x2800, under the forest's rows, a 10 bit mask of kinds for each level
  and colour. A new forest tries up to twenty recipes for one that brews
  a potion not yet found. The finds are kept in cartdata 31 to 49.
- **Failure:** "the pot went cold", how many were in the pot, the level
  picker, and X to try.
- **The clock** is the moon, top right, waning like the moon with the
  rest of its disc in shadow. It is as far away as a moon is: in front
  of the stars and behind the trees, the hut and the leaves overhead,
  all of which pass across it. The seconds, bottom right, are the clock
  that is never hidden.
- **The way to the pot**, when it is off the screen, is a small cauldron
  in a green glow with an arrow.
- **The title** is the hut as a black shape walking through the swamp,
  with only its windows, its lantern and its skull let through, and the
  trees scrolling as it goes. Over it: the name in large letters with a
  witch's hat and a mushroom on it, and "harvest carefully and brew".
  Along the bottom: small mushrooms as black shapes with their markings
  let through, mostly of one family, under "beware the changelings"; the
  controls in PICO-8's button glyphs with a broom; the level, chosen
  with up and down, and its par or best; and a flashing "X to play".
  Times everywhere end in PICO-8's hourglass.
- **Baba Yaga's hut** is the big picture of the game: a giant in the
  backdrop, a nearly square hut of one storey (42 along the side, with one window, 48 across the front) under a low, broad thatch of straw strands, and a crooked stone chimney with white smoke, that keeps up with
  the witch on chicken legs. Its feet come down on mushrooms freely as
  it walks (keeping them off every mushroom near her had it striding far
  out in a thick forest); but once she has stood at a mushroom for two
  seconds, a foot behind that mushroom steps calmly 22 pixels off it, so
  that she can read it. The
  further ahead she gets the faster it goes, from a walk to a run that
  outpaces her broom, with longer strides and quicker steps: she is
  about 44 pixels ahead of its middle when she runs and 79 at the most
  when she flies. Standing, it is over her, a foot either side of her
  and its weight between them. It is a giant, heavy and unhurried: it does
  not stir or lift a foot until she is 28 pixels from where it would
  stand; it is slow to get up to speed unless it is being left behind,
  when it surges after her, though never faster than her own pace calls
  for (on a drunk broom she only walks, and so does it); and it turns
  about only once it is truly
  walking the other way, over a second and a half. Over ground higher
  than the clearing's it lifts its body by as much, and does not
  crouch. It touches nothing.
  - It is a box at three quarters: its long side, and at the end it walks
    towards, its front with the door and skull, narrowed by the angle. As
    it turns the front widens to face the camera and the other side
    opens out.
  - Its feet go in turn, one always planted and holding it up. The foot
    behind lifts as soon as the hut has settled onto the other, swings
    slowly through past it (40 frames at a walk, 14 flat out, so a foot
    is nearly always on its way and the strides stay long at a slow
    pace), and comes down as far ahead of where the middle will be as
    the other foot is behind it, so its weight is between its feet, and
    no more than 24 ahead (48 flat out). The body goes steadily on over the
    feet, driven by the leg behind. It does not float: it hangs off its
    planted legs, which cannot stretch, so it is at its height over a
    planted foot and comes down as it goes on past it and the leg slants
    (up to 8 pixels; low at a run, when its feet are far apart), rising
    again over the next. A swinging foot lifts only 8 pixels. At each
    footfall it all but stops and
    sinks, settling its weight, then heaves on (less at a run, not at
    all flat out). Turning about, it hardly moves: it turns on the spot.
    Seen face on, the leg of the foot further left is the left one, so
    the legs never cross. Where a foot lands is worked out once, as it
    lifts, so that it is never put down and then moved: coming to a stop
    it lands where it will stand, never within 12 of the other foot, and
    walking the feet take turns, even as it turns about. In the air it
    only moves on with the hut, hurrying if the hut has picked up its
    pace. A planted foot never moves because she comes near it. Stopped,
    it brings its feet back under itself, either side of its middle,
    taking turns, or the same foot again after a pause. Its toes curl as a
    foot lifts and clench in the air.
  - Its legs are drawn solid, as rows of circles: a thick brown thigh and
    a pink shank, meeting at a knee worked out from the hip and ankle.
  - It carries a lantern out in front, as an angler fish carries its
    light: a wooden prow juts from its front wall with a brace under it,
    like the bracket of a tavern sign, and a wrought iron lantern hangs
    from the tip on a chain, clear of the wall. The lantern is a sprite
    11 by 19: spikes on its crown, a domed cap, a ring finial, and
    a face of two arched panes over a grille of teeth. It is the hen's
    head: only the pane on the side it faces is lit, an eye, with a
    little orange beak beside it; face on, mid-turn, both are dark iron.
    A fan of three brown tail feathers rises from its back, and the
    chimney, over its back, is on the far slope of the roof when it
    faces left, showing only its top over the ridge. Its smoke is let
    go into the world and drifts slowly up and with the air, whatever
    the hut does. Its light is the
    amber of the hut's windows, in a halo that breathes, with a flame
    that flickers. It trails behind by three pixels for each pixel a
    frame the hut moves and swings past plumb and back when the hut
    changes speed. The prow comes round with the front: out ahead at
    three quarters, over the door face on.
- **The backdrop:** stars; mossy swamp trees, dead trees and toadstools
  the size of trees, sliding at half the camera's speed and repeating
  once a lap; small black bats flying through.
- **The foreground:** leaves and creepers along the top 18 pixels, at one
  and a half times the camera's speed, and two larger bats.
- **Music:** a looping tune in A minor on three channels; sounds use the
  fourth.

## Tests

    py run_tests.py
    py run_tests.py tests/pace.p8
    py count_tokens.py witchcap.p8

`run_tests.py` starts every `tests/test_*.p8` at once, each in a PICO-8
window of its own with a log of its own, and takes about 17 seconds. A
test cart runs its frame as a coroutine (`run_frame` in `tests/dump.lua`),
so a runtime error is printed to the log and fails the run at once with
PICO-8's message. A cart that never prints "started" has not loaded, and
fails after 20 seconds. The case runner in `tests/harness.lua` plays four
frames of the game for each frame PICO-8 shows.

PICO-8 holds a cart to 8192 tokens and to 65535 characters of source, and
comments cost characters, so the Lua has none: the notes on the code are
in `notes/<module>.md` (guide and index: `CODE_NOTES.md`), each headed with
the module and line it is about, and
`run_tests.py` fails if a comment turns up in a module. A test cart is the
whole game and its tests together, so tokens are what limit it: each has
the game's tokens and a share for its cases. Carts that never show the
title or a brewed potion include `tests/stub_title.lua` and
`tests/stub_victory.lua` in place of `title.lua` and `victory.lua`, which
saves them about 1000 tokens.

`py plot_legs.py`, after a run, draws `legs.png` from the back and forth
case of `test_turns`: where the witch, the hut's body and each foot are,
frame by frame, with a foot bright while it is in the air.

- `test_boot`: the real cart from the title, through a press, six seconds
  of a bot running, jumping, picking, flying and cackling (poisoned for
  part of it), then the victory sequence, a restart and the failure
  screen, all drawn. It does not play the game.
- `test_forest`: generates 100 forests across the nine levels and walks
  each from the cauldron, round the join as well, with a model of her
  movement (the next column, anything up to three tiles higher). Fails
  if a mushroom is out of reach or in the clearing, or if the recipe's
  length, the one-of-each rule or the imposter count is not what the
  level says. Dumps four screens of one forest, with the moon at four
  ages.
- `test_witch`: the real witch on flat ground, one case each: ledges of
  three and four tiles, jumps, running, stopping dead, the broom (its
  reach, flying level at the height she calls it from, lifting over a
  ledge, flying drunk), the world going round, and her words being drawn
  over her head.
- `test_trip`: the trip moving no pixel, turning the world's colours in
  rings and leaving the status bar alone, nothing turned when she is
  well, and its cost in a real forest at nine doses.
- `test_potion`: doses stacking, a mistake at ten seconds being the next
  dose and at eleven a first one, a right mushroom not clearing them,
  another dose deepening the ripples and not restarting them.
- `test_recipe`: picking, the flight to the pot, brewing, unlocking, the
  level picker and running out of time. (Both were in `test_witch`, then
  `test_potion`, until each cart, the whole game and its tests together,
  passed 8192 tokens and would not load. The game is one cart and stays
  one; test carts are split when they need to be.)
- `test_hut`: the hut on flat ground: keeping up with her at a run and
  on the broom, its feet coming down in turn at a walk and at a run,
  never putting a foot down behind her, not
  stirring for a small move of hers, lifting its body over higher
  ground, its lantern trailing and swinging to rest.
- `test_title`: the hut walking on the title, one foot past the other;
  coming from the title into the forest; its lantern trailing and
  swinging to rest.
- `test_turns`: the hut walking back and forth (a screen's width left, a
  screen's width right, then ever shorter ways) with never both feet off
  the ground, turning, showing its front, catching up and standing
  square, 60 frames a second with it on the screen, coming in from the
  title, and its walls meeting with no gap.
- `test_doses`: five doses and more: shape-shifting, a right mushroom
  eaten and another turned into it, slowing, sitting down and getting
  up. (`test_hut` and `test_potion` were each split in two when they
  neared 8192 tokens.)
- `test_greed`: whole runs against the real clock by the bot in
  `tests/bot.lua`. A bot that eats every mushroom must run out of time,
  on levels 1, 5 and 9 (past nine doses every wrong mushroom sits her
  down for five seconds, about 35 seconds in all); a careful one on
  level 5 must brew (15 seconds).
- `pace.p8` is not a test. The same bot, never picking wrongly, plays
  every level and the times are printed. It takes over a minute, at
  sixteen frames of the game to each one PICO-8 shows.

## Not built yet, or not checked

- Nobody has played the build with levels, the broom, the cylinder or
  the victory sequence. Whether the one-pixel differences can be read at
  a run, and whether the pars are fair, is unknown: the pars come from a
  bot that never misreads.
- The music and sounds have never been heard by their author.
- A score board; levelling up into abilities (the broom is simply given).
- Levels 7 to 9 differ only in their pars.
- The trip has been seen only in still frames. Whether it is fun to play
  through, how it reads at doses above one, and whether the bands of
  colour are too much, are for a player to say.
- The title has been looked at in two still frames, not watched.
- With the hut on screen a frame costs about 0.3 of what `stat(1)` calls
  1.0. At the height of a nine-dose trip in a real forest it costs 0.66,
  and `stat(7)` reports 60 for both.
