# Witchcap retro

A look back at the session that built Witchcap, written from the chat and
the feedback in it. The last section sorts every lesson into what belongs
in the `pico8-game` skill for the next game and what belongs only here.

## What was built

From a seven-line pitch to a nine-level game in 38 commits, at 4396 of
8192 tokens. The pitch was a witch gathering mushrooms against a clock,
with lookalikes that punish haste. Everything else came out of playing:
the cauldron in the middle, Baba Yaga's hut as a giant following in the
backdrop, the moon as the clock, the forest as a cylinder, the broom, the
levels.

## How the feedback ran

The user played each build and sent notes while the next was being made:
about seventy notes in seventeen messages. Sorting them by kind says what
this user looks at.

| Kind of note | Examples | Share |
|---|---|---|
| How it looks | "why are the trees dandelions", the hut's legs, walk, turn and colours, bats, moon, witch frames | about half |
| How it plays | "cute but no longer a challenge", "hitting the edge kinda sucks", "a double punishment", levels, par | about a quarter |
| New things to add | the hut, broom, cackle, victory potion, music, foreground | about a fifth |
| How I was working | "check the pico8 docs", "can you catch this in the tests?", parallel tests, "I'm not sure you can run pico8 at 16x" | five notes |

Praise was rare and specific, and worth keeping a list of: "the look
alikes are good", "the moon was cool", "hell yeah excellent hut".

## What went well

- **One note, one commit.** Notes were written back as a numbered queue
  and taken in order, each tested and committed. When something broke, it
  was always the last step.
- **Bugs the user saw became tests that failed first.** The strip of sky
  under the ground when poisoned: 39 frames of 120 before the fix, none
  after. The gap between the hut's walls: 3 pixels, then none. Both tests
  read the screen with `pget`.
- **The pacing bot found a real bug.** Asked to "check the game pacing
  and difficulty", a bot was written to play whole runs. It stuck in 12
  of 20. Making it print where, then tracing one run, showed the witch
  never quite stopping after running left. The fix was in the game.
- **The test suite went from 75 seconds to 15** when the user asked for
  it, by running the carts at once and playing four frames for each one
  shown. After that it was run after every step without a second thought.
- **Checking the manual settled three things** before they were built
  on: how `tline` samples, what `coresume` returns on an error, and that
  PICO-8 has no speed setting.

## What went badly

Each of these cost the user something: a wait, a broken window on their
screen, or a rewrite.

- **Three inline patch scripts failed**, two of them half-applied. One
  left `endend` in the cart, which the user found as a syntax error. The
  shell halves backslashes, so a script searching for Lua's `\` operator
  never matches. The skill already said not to write such scripts.
- **Three runtime errors reached the user's screen** before any test
  caught them: the syntax error above, a test that drew before setting up
  the new hut, and the pacing cart reporting on a run before the game had
  started. The runner could only wait a minute and say "nothing printed".
- **The runner passed a cart that had printed an error**, because it
  looked for "ok" first. Found by accident while fixing something else.
- **Token counts in two commit messages were guesses**, and both were
  wrong.
- **The user's web export was committed without being noticed**, by
  staging the whole folder and reading only the top of `git status`.
- **The hut's legs took four tries**: sticks with bloomers, sheared
  textured lines, rotated textured lines, and at last solid shapes. The
  user said "dithered" after the second and again after the third. The
  third try should have been a different method, not a better version of
  the same one.
- **The hut's turn took three tries**: squashing one sprite, a face-on
  frame, and finally two faces of a box. The user supplied the idea that
  worked ("as if it is at 3/4").
- **The moon moved three times** because each place put it behind
  something. It ended up drawn last, over everything.
- **The first mushroom design was too easy and the second too hard to
  start on.** Six mushrooms with one obvious tell each was "cute but no
  longer a challenge"; sixteen with five wanted among seventeen imposters
  needed nine levels in front of it. The difficulty curve should have
  been asked about before either was built.
- **The level label, the pot arrow and the recipe collided in the status
  bar** more than once, because each was placed without laying out the
  whole bar.

## What is still not known

- Whether one-pixel differences can be read at a run. The bot never
  misreads, so its times say nothing about this.
- What the music and sounds are like. They have never been heard by the
  one who wrote them.
- Whether the pars are fair.
- Why writing a cart sometimes failed with "invalid argument" just after
  a test window closed. It happened twice and cleared on its own.

## Sorting the lessons

The first pass at updating the skill put too much of this game into it.
This is the sort, lesson by lesson.

### Generic: these are in the skill

Working:

- Notes keep arriving mid-build. Keep a numbered queue and finish the
  step in hand.
- Edit code with the edit tool. No patch scripts, and why they fail here.
- Count tokens before writing the commit message.
- Read all of `git status` before staging a folder.
- Start every shell command with a `cd` to the project.
- A project must live under PICO-8's carts folder or its tests' logs go
  elsewhere.
- Say every time that sound has not been heard.
- If the user doubts a claim about PICO-8, say what was actually done,
  check the manual, and give the measurement.

Testing:

- Run the carts at once, each with its own log.
- Play several frames of the game for each one shown.
- Catch a test cart's runtime errors in a coroutine and print them.
- A cart that never prints "started" did not load.
- Look for errors before looking for "ok".
- A visual bug the user saw can be a `pget` test that fails first.
- A test cart reads the player's real save; set what the test plays.
- Something placed by time may be off the screen in every screenshot.
- When a rule changes, change its test and delete what it made
  unreachable.
- "Check the pacing" is a request for numbers: write a bot.
- A bot's failures are the bot's until traced. Print where, then trace
  one case.
- A user's screenshot of an error is a failure of the tests too.

PICO-8:

- A negative number multiplied towards zero stops just short of it.
- `%` on a possibly negative number; a sum of frames overflowing.
- The manual-checked entries for `coresume`, `tline`, the music channel
  mask, `\`, `sgn(0)`, `sin`, and the display palette.

Design and art, stated as principles:

- When a fix draws the same complaint again, change the method.
- Shapes that rotate freely are better drawn solid than as stretched
  textures.
- Squashing one sprite through zero width reads as a flat card.
- Sprites with empty columns at their ends leave a gap where they meet.
- Decide which colours the player must pick out and keep them for that.
- A vertical shake shows what is under the level.
- Let the art script make variations of art.
- Lay out the whole status bar before adding to it.
- Ask how hard the first minute should be before building difficulty.

### Specific to Witchcap: these stay here

These were in the first pass at the skill and have been taken out. They
are recipes for this game, or one user's taste about one design.

- **The cylinder.** Never wrap positions. Every `x` is a plain number;
  only reading the map wraps (`mget((x\8+3840)%128,y\8)`), the map is
  drawn twice (at the camera's lap and the next), and
  `near(x)=x+flr((witch.x-x)/1024+0.5)*1024` gives the copy of a place
  nearest the witch for picking, drawing and pointing. Backdrop trees
  repeat twelve to a lap so that going round brings the same ones back.
- **The two-bone leg.** The knee is the midpoint of hip and ankle pushed
  out at right angles by `sqrt(bone*bone-half*half)`, times the turn so
  that it swings through straight.
- **The gait.** Each foot lifts once for every stride the hut travels,
  the two half a stride apart, and lands as far ahead as it lifted
  behind. The body eases towards the planted foot while the other swings,
  and towards the midpoint when both are down. Stopped, a foot more than
  ten pixels from its place steps back under.
- **Solid limbs.** Twenty-one `circfill`s from joint to joint, shrinking
  from one radius to the other, drawn in an edge colour and then a pixel
  smaller in the limb's own.
- **The box at three quarters.** The side is drawn `76*turn` wide and
  the front `64-40*turn`, the front at the end the hut walks towards,
  with three columns cropped from each sprite where they meet.
- **The moon as clock.** A shadowed disc, lit row by row from the left
  limb as far as `half*(share*2-1)`, drawn last.
- **Mushroom families.** Sixteen kinds as four families of four forms;
  each form after the first is a list of changed pixels; the leaning
  dance frame is the cap rows shifted one pixel over the stem.
- **Levels by imposters.** One family is left out of every recipe so
  that fillers are plainly something else; imposters are other forms of
  wanted families; wanted and imposter counts rise by level.
- **Pars from the bot.** About twice the time of a bot that stops three
  quarters of a second at each mushroom.
- **"A double punishment."** Poison cost time and also spoiled a
  mushroom; the user wanted one cost for one mistake. This is a call
  about this game. The general habit is only to ask what a mistake costs
  the player and whether it costs it twice.
- **"The big art of the game."** A giant character in the backdrop was
  worth a fifth of the tokens to this user. The next game's user, or
  this user's next game, may want something else.
- **This user's eye.** Half the notes were about how things look, and
  colour clashes were called out three times. Expect art direction early
  and often, and show screenshots of anything new.

# Second retro: days two and three

Seventy-one commits on `witchcap` over 2026-10-13 and 14, taking the game
from 5621 tokens to 8191 of 8192: the poison trip and its stages, the hut
rebuilt three times (roof, hen's head and tail, gait), the potions (colour
mixing, bottles, appendages, names), the cabinet, stars and the potion
tables in the map, the victory and failure banners, and an export script.
The notes came as fast as before, many arriving mid-turn, often two or
three on top of the change in hand.

## What went well

- **Plotting before tuning.** The hut's walk took eight rounds of "it
  still feels" notes while I adjusted numbers by eye. It came right only
  once a test logged both feet every frame and `plot_legs.py` drew them:
  the plot showed the reach, the crossing legs, and later the "1, 2, 3,
  together" (a foot's motion counted twice, so every fourth step landed 7
  pixels from the other). Each was a one-line fix once seen.
- **Data in the cart, not code.** The user's suggestion to pre-generate
  every level's possible potions in `gen_cart.py` and keep them in the map
  from 0x2800 replaced a sampling loop with an exact table read, cost no
  more tokens, and made the cabinet's pages and the stars possible.
- **Sprites over drawing code.** The dead tree as one sprite saved 70
  tokens; the user pointed the same way for the ribbon and smoke.
- **Stand-ins for test carts.** `stub_title.lua` and `stub_victory.lua`
  gave every test cart about 1000 tokens of room, which the growing game
  would otherwise have taken.
- **Reuse.** The hut's leg and tail as `draw_leg` and `draw_feathers`
  gave the potions hen's, lizard's and goat's legs and tails for a few
  tokens; one `silhouette()` serves the title and the victory.

## What went badly

- **Features before budget.** I built the potions, cabinet and victory
  screen without counting first, and found the cart full afterwards, more
  than once with the game over 8192 so that `witchcap.p8` itself would
  not load while the stubbed test carts still passed. The user had to tell
  me "we are likely to hit the token limit". From 7486 tokens on, every
  feature cost a cut.
- **Two limits, found late.** Test carts that "never started" were over
  65535 characters, not tokens; the comment-heavy style hit that first.
  Moving the comments to `CODE_NOTES.md` halved the characters, but its
  line references go stale with every edit and are now behind in most
  modules.
- **Patch scripts again.** The rule was to edit Lua with Edit. I still
  reached for `sed` and inline Python on lines with a backslash (`\4`,
  `\151`), six times: `sed` failed outright ("invalid back reference") and
  one heredoc wrote control characters into `effects.lua`.
- **A guessed count.** One commit said 6497 tokens; the count was 6492. Amended.
- **Restarting work that was in hand.** The user's notes often changed the
  thing I was midway through (the cabinet went 9 slots, then 90, then
  scrollable, then pages per level), and some work was built twice.

## Token map

What PICO-8 counts, function by function (from the padding probe; the
total matches the cart's 8191).

| Module | Tokens | Largest functions |
|---|---:|---|
| hut.lua | 1851 | draw_hut 730, update_hut 665, draw_leg 167, reset_hut 98 |
| forest.lua | 1508 | make_forest 286, draw_backdrop 219, draw_foreground 167, draw_moon 136, draw_tree 108, draw_toadstool 82, draw_moss 55 |
| victory.lua | 1487 | draw_potion 636, draw_cabinet 328, draw_victory 176, settle_potion 133 |
| main.lua | 994 | _draw 216, draw_hud 199, _update60 148, start_run 106 |
| witch.lua | 833 | update_witch 542, draw_witch 238 |
| effects.lua | 546 | draw_trip 191, update_effects 123, draw_effects 81 |
| title.lua | 508 | draw_title_mushrooms 130, update_title 91, draw_title_logo 83 |
| potion.lua | 401 | pick_mushroom 172, new_recipe 85, deliver 78 |
| data.lua | 63 | parse_record 45 |

Eight functions hold half the cart: draw_hut, update_hut, draw_potion,
update_witch, draw_cabinet, make_forest, draw_witch and draw_backdrop.

## Refactor estimate

Where the room is, roughly, by what each change would save. The
estimates are mine, not measured; each wants measuring as it is done.

| Change | Saves about | Risk |
|---|---:|---|
| Backdrop trees and toadstools as sprites, as the dead tree is (draw_tree, draw_moss, draw_toadstool, most of draw_backdrop) | 150-200 | low: looks may shift; sheet space at (36..79, 88..127) |
| The hut's roof and chimney as sprites, stretched to the turn with sspr (the roof rows and strands, the chimney closure) | 100-130 | low to medium: the chimney's far-slope trick needs two draws |
| Foreground creepers as a sprite strip | 60-80 | low |
| draw_potion: neck and cork as one stretched sprite, the eye and froth simplified | 50-70 | low |
| update_hut: fold the restand and step branches and the settle and turn-taking state into fewer cases | 60-100 | high: the walk was tuned over many rounds; needs the legs plot and walk tests after each step |
| update_witch: the broom's flight and the jump into shared code | 30-50 | medium |
| draw_cabinet and the HUD, small reuse | 30-40 | low |

Taken together about 500-650 tokens, most of it from art that is code
now becoming sprites. The hut's gait is the riskiest and should go last.
Before starting: bring `CODE_NOTES.md` up to date, so that each change
can move its notes with it.

## Lessons

For the skill, next game:

- Count tokens before each feature and keep a running budget; reserve the
  last ~500 for fixes.
- Art that never changes shape belongs in sprites from the start.
- Plan cart data (tables, precomputed sets) for the map or sprite sheet
  early; it costs tokens only to read.
- Start test carts with stand-ins for the modules a cart does not need.
- No comments in the Lua from day one; notes in a markdown file.
- When a motion "feels wrong", log it every frame and plot it before
  changing any number.
- Any line with a backslash is edited with Edit, never `sed` or a heredoc.

# Third retro: the compaction pass

The cart went from 8192 to 7962 tokens in ten refactor commits (fa93cb6
to 3431690), with play unchanged, and the 230 freed bought back the
ribbon's tails, the cabinet's three-word names and paging, and its doors
sliding between cabinets (8065 after). The estimate above said 500-650;
it got a little over a third of that. Below is what paid and what did
not, so that the next cart's squeeze takes one pass, not three.

## What paid, measured

| Change | Saved | Kind |
|---|---:|---|
| Starting tables (witch, hut) read by parse_record from a string | 64 | data string |
| Backdrop trees from 1x sprite parts (moss, cap, fork), trunks and limbs still lines | 68 | sprites, small |
| draw_potion: glass as three rings in a loop, leg palette in a loop, size always passed | 29 | loop over a list |
| burst takes count,colour,speed sets as a string; bottle shapes a string | 22 | data string |
| print_all: every fixed line of text on the title in one string | 16 | data string |
| The hut: one-expression 'going', dead hut_offset gone, chimney top worked out once | 12 | dead code |
| axis() for every pair of buttons | 11 | shared helper |
| The witch reads poison_frames instead of a copy | 6 | dead state |

The pattern: the big wins were repeated call shapes (same function, a
handful of numbers changing) turned into a string and a loop, and tables
written field by field turned into one parse_record string. Each of those
is roughly 2-3 tokens per number saved, and they never change behaviour,
so they need no taste check from the user.

## What did not pay

- **Big sprites drawn scaled.** The three trees as one 2x sprite each
  saved the most tokens on paper, but looked blocky ("chunky blocky pixel
  trees") and took the CPU to 0.88. One whole round was spent going there
  and back. Sprites only pay at 1x, as small parts, which saves about a
  third as much as the estimate assumed.
- **Micro-golf.** Inlining one-use locals, shortening expressions,
  reordering multiple assignment: 1-3 tokens each, often zero, and every
  one makes the code harder to read. Not worth a commit on its own.
- **memset/poke for rows of art.** The setup to call it cost about what
  the loop it replaced cost.
- **Smoke as sparks**, sharing the effects system: the puffs lost their
  puffiness, the user missed it, and it came back.
- **The estimate itself.** It was guessed per change, not measured.
  Sprite conversions were overestimated by about 3x; the data-string work,
  which nobody estimated, did most of the saving.
- **The hut's gait**, rightly, was left alone: its tuning took the most
  rounds of anything, and a refactor there would need the user's eyes
  again.

## Doing it in one pass next time

1. Run the per-function token counter and take the eight largest
   functions (here they held half the cart).
2. Build the deterministic per-frame checker first (as hutcheck.py: fixed
   t(), fixed seed, scripted input, state and screen checksum each frame)
   for every module, not just the last one. "Exactly the same" is then
   proven, not looked at, and pure refactors can be batched without
   review.
3. Sweep for repeated call shapes and field-by-field tables; turn each
   into a data string. Do all of these first: they are safe and they
   are most of the saving.
4. Sprite conversions: make one part at 1x, show it, and only then do the
   rest. Never scale a sprite for a feature the user cares about the look
   of.
5. Measure each change as it lands and drop the estimate column after
   the first three; the rest of the plan follows the measured rate.
6. Keep 100-200 tokens of headroom as the goal of the pass, and spend it
   only on features the user asked for.

# Fourth retro: spending the headroom, music, notes, release

From 7962 tokens after the compaction pass to 8174 at v1.0 (tag
witchcap-v1.0), in 15 commits: the ribbon's tails back, the cabinet's
three-word names, screen paging, doors that close, pause and slide to the
next level's cabinet, each cabinet decorated with a wood moon and a colour
band; music for every screen and every stage of the trip; the code notes
rebuilt for an AI reader and split per module; and the release build.

## What went well

- **Music cost almost nothing.** Eleven new patterns (title lullaby,
  fanfare into a glow loop, cold dirge, three trip stages, sit, wearing
  off) are data in gen_cart.py. The Lua is one `play_music` helper that
  only starts a pattern when it changes, so the play loop asks every
  frame from one expression of the witch's state. About 30 tokens in all.
  The fanfare's first half was timed to the boil in frames (16 steps at
  speed 9 = 1.2s = 72 frames).
- **New checks were mutation-tested.** The music check, the stale-notes
  check and notes_lines.py --fix were each broken on purpose once to see
  them fail, before being trusted.
- **Screenshots caught a bug a test would not.** The cabinet slide's
  dumped frame showed a door knob on the wrong edge (`side==0` left over
  from two doors when there were four).
- **Notes that check themselves.** Each heading quotes its code line, so
  `notes_lines.py` can tell code that moved (and move the note) from code
  that changed (and needs a rewrite). The first renumbering, by diffing
  each module from the commit that last wrote each note, flagged 36 of
  158 notes for a rewrite by hand; with quotes it would have been
  automatic.

## What went badly

- **A heredoc on lines with backslashes, again.** The assert caught it
  and nothing was written, but the rule was already in memory.
- **A tool test touched a real module.** Testing --fix, a `sed '1i\\'`
  (as typed; a heredoc wrote this very line with one backslash) inserted nothing and the paired `sed '1d'` deleted hut.lua's first
  line. Restored from git, then the test was redone on a copy.
- **A Python one-liner truncated its own input:**
  `open(p, "w").write("..." + open(p).read())` opens for writing first,
  so the read sees an empty file. Read, then write.
- **A commit went in on a failing run.** `run_tests.py | grep ... && git
  commit` commits whenever grep matches, pass or fail. The failure was a
  flaky check I had added: it expected the forest's tune on a play frame,
  but in some random forests a scripted pick lands on a wrong mushroom and
  the trip's music is right. Fixed the check; since then the run's exit
  status is captured before committing.
- **The web export wrote an absolute path into the page.** export.py
  passed PICO-8 an absolute target, and PICO-8 put it into index.html as
  the script's src (backslashes eaten), so the page loads nothing once
  uploaded. It was only found by loading the page over HTTP: the browser
  pane shows a file:// page as a static snapshot, which looked like it
  worked.
- **The music is unheard.** Tests prove which pattern plays when, not how
  it sounds or balances against the effects. It needs a listen.
- **The budget is spent.** 18 tokens free in the game, 15 in test_boot.
  The next feature needs a cut, and the next boot check needs a split.

## Lessons

- Music and sound belong in the generator as data from the start; one
  change-only `play_music(pattern)` helper is all the Lua needs. Keep
  music to three channels so effects always have one.
- Code notes for an AI reader: one file per module, headings quote the
  code line, bodies are short facts with a `Keep:` line for constraints,
  and a checker in the test run. Start this way rather than converting.
- Test tooling on a copy of the project, never on the real sources.
- Gate commits on the test runner's exit status, never on grep output.
- A check must not depend on random state it does not control; condition
  it on the state, or fix the seed.
- Export with a relative name, put the cart's name and author in the
  build's first two comment lines, and check the web page served over
  HTTP, not opened from disk.
