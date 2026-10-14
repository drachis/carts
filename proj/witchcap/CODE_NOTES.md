# Witchcap code notes

Reference for an AI working on this cart: what the code means and why it
is the way it is. The cart's Lua has no comments (PICO-8 caps a cart at
65535 characters as well as 8192 tokens, and comments cost characters), so
everything a comment would say is here.

**Format.** One section per module. Each note is headed

    **module.lua:N** `start of line N`

The quoted code is what the note is about; N is where it was last seen.
The body says what that code does and why: the design decision, the tuning
or the bug it answers. Notes are in line order within a section.

**Using them.** Before changing a function, grep this file for the module's
name, or for the function's name in a quote, and read the notes in that
range; many record behaviour the user asked for and tuned over several
rounds (the hut's gait above all), which the code alone does not show.

**Keeping them right.** Change a note in the same commit as its code.
`py notes_lines.py` checks that every heading's quote is still on its line;
`py notes_lines.py --fix` moves headings whose code only moved; a quote
found nowhere means the code changed, and the note and its quote need
rewriting by hand. A new note's heading is given its quote by
`py notes_lines.py --anchor`. `py run_tests.py` fails if a note is stale
or a comment is back in the Lua.

## data.lua

**data.lua:1** `function parse_record(text,separator,into)`

data.lua : tuning, as text parsed at boot. speeds are pixels a frame at 60 frames a second.

**data.lua:53** `level_wanted,level_imposters,level_par=split(level_wanted),s`

the level_ rows are lists, one number for each of the nine levels: how many mushrooms the recipe wants, how many imposters (other forms of the wanted mushrooms' families) grow, and the par, a time in seconds to beat. the rest of a forest's 22 mushrooms are of families the recipe does not use, and plainly something else. every level has the same clock, level_seconds. the pars are about twice what the bot in tests/pace.lua takes on foot, stopping 3/4 of a second at each mushroom (5 17 21 27 29 29 29 29 29 seconds), and less than twice for the last three levels, which differ only in their pars.

## effects.lua

**effects.lua:1** `function reset_effects()`

effects.lua : sparks, the shake of the view, the beat the mushrooms dance to, and the mushrooms that fly from the witch's pockets into the pot.

a spark is a pixel with a speed and a life. a flight is a recipe slot on its way to the cauldron: its frame counts up from below zero, so that several leave one after another, to flight_frames, when it lands and the slot is in the pot.

**effects.lua:5** `function burst(x,y,sets,tint)`

sparks thrown out from a place, in sets: `sets` is a string of count, colour and speed for each set, so that a burst of two colours is one call; a colour of -1 is `tint`, the colour given (the brew's, on the victory screen)

**effects.lua:18** `function pot_mouth()`

where the brew is: the mouth of the pot

**effects.lua:24** `dance+=dance_pace+(dance_poisoned-dance_pace)*witch.trip`

the mushrooms' dance: two beats a second, and six while she is poisoned, when they are that much harder to tell apart (no faster for more doses: faster than this it stops looking like a dance)

**effects.lua:25** `aura+=((witch.poison>0 and max(witch.trip*min(witch.dose,9),`

how strong the ripples about her are (draw_trip) from the first mistake, and then, faint at the least, for as long as any poison is in her, while another wrong mushroom is a bigger dose

**effects.lua:52** `local share=flight.frame/flight_frames`

from her pocket to the pot in an arc

**effects.lua:60** `trip_wheel=split"2,5,0,8,3,15,6,13,4,14,9,11,12,7,10"`

poison is a short trip. for as long as she feels it the witch pulses through colours (draw_witch) and rings of turned colour spread out from her over whatever is there: everything a ring is passing over is moved some steps round a wheel of colours, and the wheel turns with time. nothing is moved: no pixel leaves its place, only changes colour. the status bar is drawn after this and is left alone, so the recipe can still be read.

the wheel: each colour's place in this list is the colour it becomes. there are three rings in it, so that dark stays dark and bright stays bright and shapes keep their outlines: black, the blues, purple, grey and dark green go round one; brown, red, lavender, blue, green and orange another; and the pale colours a third.

**effects.lua:63** `function turn_colours(steps)`

sets the draw palette to `steps` steps round the wheel

**effects.lua:71** `function draw_trip()`

the aura about her is ripples, like rings on water: each is born at her, spreads outward, thinning as it goes, and is gone when it has spread as far as it will. they never draw back in. up to four are on their way at once, a quarter of a spread apart. `aura` (update_effects) is how strong it all is, from 0 to 9: it follows what she feels times her dose, but eased, so that another wrong mushroom deepens what is already there and does not start it again, and it thins away at the end. more of it is more rings, thicker, reaching further: three times her own size across at one dose and five times at nine, never the whole screen (a circle wider than the screen shows as a flat stripe). the view is never shaken by the trip.

**effects.lua:73** `poke(0x5f54,0x60)`

the screen is used as the sprite sheet (manual: 0x5f54), and each ring is drawn onto itself a row at a time through a turned palette, black included: on each row, the piece of it left of her and the piece right, or one piece where the row misses its hollow middle.

**effects.lua:77** `local strength=mid(aura-ring*2.25,1)`

the second ring comes in a little past two doses, and so on

**effects.lua:79** `local spread=(t()/1.5+ring/4)%1`

how far through its spread it is

**effects.lua:82** `turn_colours(t()%15*4+ring*2+1)`

(fifteen seconds is a whole number of times round the wheel)

**effects.lua:85** `local half=sqrt(outer*outer-across)\1`

whole pixels, so that a row is copied exactly onto itself

## forest.lua

**forest.lua:1** `function make_forest(seed)`

forest.lua : the level. ground and branches are written into the map (128 columns, rows 0..15); mushrooms are a list. make_forest also draws up the run's recipe, since what grows depends on it.

the forest is cut into cells five columns wide. the ground only changes height between cells, by two tiles at most, and a branch sits three tiles above its own cell's ground, so everything is within one jump of somewhere. the three cells in the middle (columns 55..69) are the clearing, flat and bare, with the cauldron at its centre. the ground is kept low on the screen (rows highest_row..lowest_row) to leave the sky to the hut. tests/test_forest.lua walks generated forests to check.

**forest.lua:7** `memset(0x2000,0,0x800)`

only the sixteen rows the forest uses

**forest.lua:9** `local kinds,wanted,wanted_family={},{},{}`

what grows, one to a cell: one of each mushroom the recipe wants; as many imposters as the level has, which are other forms of the wanted mushrooms' families; and for the rest, mushrooms of families the recipe does not use

**forest.lua:47** `function tile_at(x,y)`

the forest is a cylinder: 128 columns round, and the same in both directions for ever. places are plain numbers that are never wrapped; only looking at the map wraps. 3840 is thirty times round, to keep the column positive.

**forest.lua:55** `function near(x)`

the copy of a place that is nearest the witch, whichever way round

**forest.lua:59** `function ground_top(x)`

the height of the ground's surface at x, in pixels down the screen

**forest.lua:67** `function draw_moon(moon,x,y,size)`

the moon is the clock: `moon` is the share of the time left, 1 a full moon and 0 a new one, drawn at x,y at a radius of `size`. it is drawn in 5, 6 and 7, so that a palette can recolour it: the victory screen draws it large behind the potion, and each level's cabinet (draw_cabinet) carries one in wood colours across its doors. the whole disc is always there in shadow, and the lit part wanes across it the way the moon's does: always lit from the left limb, as far as an edge that goes from the right limb through a half moon to a crescent. it is always in the top right corner, and as far away as a moon is: in front of the stars and behind everything else. the trees, the hut and the leaves overhead all pass across it; the seconds in the status bar are the clock that is never hidden.

**forest.lua:86** `for star=1,24 do`

stars that stay put, each winking out now and then

**forest.lua:92** `local scroll=camera_x/2`

trees at half the camera's speed, twelve of them to a lap of the forest, so that going right round brings the same ones back

the trees are built from parts in the sprite sheet (gen_cart.py's build_backdrop_parts, at 0..64, 88..127), drawn at their own size so that they stay crisp, with trunks and limbs as lines between them. the parts' darker colour, 2, is turned to black with the rest (pal(2,0)): the backdrop is silhouettes.

**forest.lua:97** `if seed%4==0 then`

half are mossy swamp trees, a quarter dead ones, a quarter toadstools

**forest.lua:98** `local half=16+seed%3*4`

a toadstool the size of a tree: a stalk, and its cap (24,88, 41 by 16) stretched to a width of its own

**forest.lua:102** `for offset=-3,3 do`

a dead tree: a thin trunk, and four bare forks (0,107, 20 by 21) to either side in turn

**forest.lua:109** `local crown=x+seed%5*2-4`

a swamp tree: a leaning trunk that spreads at the foot, and two limbs, each with a clump of moss (0,88, 24 by 17) at its end and one on the crown

**forest.lua:123** `for bat=1,4 do`

far bats, small and black against the sky

**forest.lua:131** `function bat_place(bat,period)`

where a bat is: bats fly through. each crossing is a new one, with a height, a way and a slant of its own, and a while out of sight before the next. `period` is the seconds from one crossing to the next.

**forest.lua:139** `function draw_foreground(camera_x)`

nearer than everything: leaves along the top of the screen with creepers hanging from them, sliding at one and a half times the camera's speed. they stay in the top 18 pixels, above anywhere the witch can reach, and there are 48 clumps to a lap of the forest.

**forest.lua:150** `circfill(end_x,length,1,3)`

a leaf at its tip

**forest.lua:154** `for bat=5,6 do`

near bats, larger and quicker, with their eyes showing

**forest.lua:162** `function unsettled(x)`

coming from the title, where the ground is flat, the forest takes its shape in a ripple that runs out from the witch: this is how far below its place the ground at x still is (above it, if less than 0). before the ripple reaches it, it is level with the clearing; then it goes to its own height and a little past, and settles. `intro` is the frames since she arrived from the title (start_run), and large otherwise. and while she is unsteady (witch.unsteady: a little from three doses, fully once she is confused at six), the world is never quite in place away from her: ground towards the edges of the screen is out of its shape and rippling, by as much as she is unsteady, and settles into place as she comes near it.

**forest.lua:173** `for column=camera_x\8,camera_x\8+16 do`

a column at a time, each as far out of place as it still is, its column of the map wrapped round the forest's 128 (3840 keeps it positive)

**forest.lua:177** `pal(5,0)`

the pot is drawn in grey and shown as black iron

**forest.lua:181** `for bubble=0,2 do`

the brew bubbles

**forest.lua:187** `function hop(beat)`

how high a dancing mushroom is off the ground: a little hop at the start of each beat, and the rest of the beat on its stem

**forest.lua:191** `function draw_mushrooms()`

the mushrooms are drawn apart from the ground they grow on, after the trip's ripples, which go behind them

**forest.lua:193** `local beat=dance+mushroom.x/40`

they dance, each on its own beat: a hop, and a lean on every other one. kind k is sprite 63+k, and its leaning step is the sprite below. `dance` counts the beats, and counts faster while she is poisoned.

**forest.lua:194** `local shown=mushroom.kind`

from her sixth dose of poison, for as long as she feels it, a mushroom will not hold still to be looked at: on every beat it is the same form of the next family round, so that nothing growing can be told from anything else, and nothing she picks then is any good (pick_mushroom).

**forest.lua:196** `shown=(shown+3+beat\1%6*4)%28+1`

round the six other families: never, while this lasts, its own

**forest.lua:198** `local x=near(mushroom.x)`

in the ripple from the title a mushroom comes up with its ground, and is not there until the ripple is

## hut.lua

**hut.lua:1** `function reset_hut()`

Baba Yaga's hut, a giant in the backdrop that keeps up with the witch on chicken legs. It touches nothing; it is only company. `hut.x` is its middle in world pixels and `hut.body_x` where its body is drawn, eased after it. The fields: `sway`, `sway_speed` the lantern off plumb; `rise` how far its body is lifted for higher ground (0 or less); `walk` its speed and `going` whether it has set off; `settle` frames left of settling onto a footfall, `since` frames since one, `last_foot` the foot that came down last; `her_pace` how fast she is going, eased, `seen_x` where she was, `still` frames she has stood still; `smoke` its puffs in the world, `chimney_x`, `chimney_y` where the chimney top was last drawn; `sink` how far its body hangs down off its legs. It stands with one foot ahead of the other.

**hut.lua:11** `local away=witch.x-(mode=="brewed" and 14 or 0)-hut.x`

It keeps the witch under its middle (after a brew, 14 to its right, so that its feet are clear of her). It is lazy: it sets off only when she is `hut_lazy` pixels from where it would stand, and keeps going until it is there.

**hut.lua:16** `local fastest=min(hut_run,max(hut_speed,hut.her_pace*1.3+0.4`

It is a giant, and heavy: slow to get up to speed unless it is being left behind, when it surges; it slows sooner, so as to stop where it means to; and it goes no faster than her own pace calls for (on a drunk broom she only walks, and so does it).

**hut.lua:20** `local walk=hut.walk*(1-hut.settle/16)*(1-abs(hut.facing-hut.`

It moves in heaves: as each foot comes down it all but stops, settling its weight, then pushes on. Turning about, it hardly moves: it turns on the spot. It turns about only once it is truly walking the other way (0.7 a frame), and then slowly, over a second and a half.

**hut.lua:24** `hut.sway_speed=(hut.sway_speed+(-walk*lantern_trail-hut.sway`

The lantern is a weight on a chain: it trails behind by as much as the hut is moving and is pulled back like a spring, swinging past and back when the hut changes speed.

**hut.lua:26** `local running=mid(0,(abs(hut.walk)-hut_speed)/(hut_run-hut_s`

How much of a run it is in, 0 at a walk to 1 flat out: running, its steps are quicker (`hut_step_frames` at a walk, 14 flat out).

**hut.lua:30** `local standing_x,mirror=hut.x+foot.hip*4,2*hut.x-other.x`

Where a foot belongs when the hut stands: its own place, or better, as far the other side of the middle as the other foot is, so its weight is between them, if that is not too close or too far. Where she is has nothing to do with it: a planted foot never moves because she comes near it, or it would seem to weigh nothing.

**hut.lua:32** `if foot.step>0 then`

A swinging foot moves on with the hut and hurries if the hut has picked up its pace; where it lands was chosen when it lifted. Every footfall jolts the lantern forward and the hut settles onto it (less at a run, not at all flat out).

**hut.lua:41** `elseif other.step>0 or hut.settle>0 then`

A foot lifts only while the other is planted and holding the hut up, never both at once, and not until its weight has settled.

**hut.lua:42** `elseif abs(hut.walk)>0.2 and number!=hut.last_foot and (hut.`

Walking, the feet take turns, even as it turns about (the foot that has just come down is not lifted again, which looked like a foot put down wrong and moved), and the other waits until the middle is over it or past it. It swings slowly through and comes down as far ahead of where the middle will be (if it keeps up half its pace: it may be slowing to turn) as the other is behind it, its weight between them, no less than 12 and no more than 24 ahead (48 flat out); coming to a stop, it comes down where it will stand, so that it does not have to be moved again; and never within 12 of the other foot.

**hut.lua:49** `local off_it=clear_of_mushrooms(foot.x,standing_x)`

Stopped, it brings its feet back under itself, taking turns, or the same foot again after a pause; and once she has stood still at a mushroom for two seconds, a foot behind the mushroom, hiding it, steps calmly off it.

**hut.lua:58** `local ground=(ground_top(hut.feet[1].x)+ground_top(hut.feet[`

Over ground higher than the clearing's it lifts its body by as much and keeps its legs their length; it does not crouch. Over lower ground it stays put.

**hut.lua:60** `if rnd()<0.05 then add(hut.smoke,{x=hut.chimney_x,y=hut.chim`

A puff of smoke every third of a second, let go into the world at the chimney's top, rising slowly and drifting lazily on the air whatever the hut does.

**hut.lua:69** `function draw_limb(x0,y0,x1,y1,from_radius,to_radius,colour,`

A limb from one joint to another, solid: a row of filled circles close enough to run together, shrinking from one radius to the other, drawn first in `edge` and then a pixel smaller in `colour`, which leaves it a dark outline. Solid, so nothing shows through and nothing shimmers as it moves.

**hut.lua:79** `function draw_leg(hip_x,hip_y,foot_x,ankle_y,bend,size,toes,`

A hen's leg from hip to ankle, at `size` (1 for the hut): a thick brown thigh and a pink shank, each `hut_bone` long, meeting at a knee worked out from the hip and ankle, standing off the line between them by what the bones have to spare and bending backwards as a hen's does, by as much as `bend` (the hut's turn, so the knees swing through straight as it comes round); feathers at the knee; and the foot, its toes spread (`toes` 0), half curled (8) or clenched (16), the three pictures one under another, the ankle 13 pixels in from the heel; with `toes` nil, no foot at all (a goat's leg). Also for the potions' appendages.

**hut.lua:93** `function draw_feathers(x,y,turn,size)`

A hen's tail: a fan of three brown feathers rising from x,y, swaying, at `size`. Also for the potions.

**hut.lua:100** `function clear_of_mushrooms(x,from)`

A place for a foot that is not behind the mushroom the witch is standing at, where a pink foot would make it hard to read: within `hut_clearance` of it is moved out to that distance, towards `from`. Only the mushroom she is at counts, and only once she has stood there a while (`hut.still`): feet come down on mushrooms freely as it walks, or a forest thick with them would have it striding far out to find room. Not on the title, where there are none.

**hut.lua:112** `function draw_hut(camera_x,ground_y)`

In a forest the hut stands on the forest's ground; on the title `ground_y` is a level line for its feet.

**hut.lua:114** `local flipped,square,sink=turn<0,abs(turn),0`

It does not float: it hangs off its planted legs, which cannot stretch (each, bearing weight, taken as 44 long, its hip 30 above its ankle). Over a planted foot its body is at its height; as it goes on past the foot the leg slants and the body comes down with it, up to 8, and rises again over the next.

**hut.lua:122** `local floor_y=hut_floor+hut.rise+square*3+hut.settle/3+hut.s`

The floor of the hut lifts as it turns and settles onto each footfall.

**hut.lua:126** `draw_leg(x+foot.hip*square+side*15*(1-square),floor_y-4,foot`

Each leg: from the side one hip is just behind the other; from the front they are apart, and then the leg of the foot further left is the left one, so the legs never cross as it turns. A stepping foot is lifted, low, in an arc.

**hut.lua:130** `local side_width,front_width=42*square,48-20*square`

The body is a box seen from three quarters: its side, 42 long with one window, as wide as the turn leaves it, and its front, 48 across, narrow at three quarters and full width face on, at the end it is walking towards. Each wall's picture has three columns at its ends that are empty on some row; the ends that meet are left off, so the walls join with no gap.

**hut.lua:138** `draw_feathers(back_x,eave_y,turn,1)`

Behind it all, at its back, the hen's tail.

**hut.lua:139** `local chimney_x=back_x+turn*8*square`

A crooked stone chimney over the back: four courses of stones, each set further over than the one below, leaning back. On the far slope of the roof when the hut faces left, drawn before the roof so only its top shows over the ridge; facing right, on the near slope.

**hut.lua:152** `for puff in all(hut.smoke) do`

Its smoke, drawn where it is in the world.

**hut.lua:157** `for y=top_y,eave_y do`

The roof: one low, broad thatch of straw, wider as it comes down, overhanging and covering the walls' tops, down to just over the windows (a hut of one storey: above the windows only roof and chimney); a long ridge with rounded shoulders; strands from ridge to eave, fanning out, dark and pale, ending raggedly. No orange or yellow in it: on the title only those, and white, show through the black.

**hut.lua:166** `local root_x=front_x+front_width/2`

Its lantern, carried out in front as an angler fish carries its light: a wooden prow juts from the front wall with a brace under it, like the bracket of a tavern sign, and an iron lantern hangs from its tip on a chain. At three quarters the prow sticks out ahead; as the front comes round to the camera it draws in until the lantern hangs over the door.

**hut.lua:174** `fillp(0x5a5a.8)`

Its light is the amber of the hut's windows: a halo of every other pixel that breathes, and a flame that flickers between white and yellow.

**hut.lua:180** `for pane=-1,1,2 do`

The lantern is the hen's head: only the pane on the side it faces is lit, an eye; the other is iron. Face on, mid-turn, both are dark, and the other opens as it comes round.

## main.lua

**main.lua:1** `cartdata("witchcap_1")`

main.lua : the loop, the screens and the hud.

mode is "title", "play", "brewed" (the recipe was delivered in time) or "cold" (the time ran out).

there are nine levels. `level` is the one being played and `unlocked` the highest that may be: brewing a level unlocks the next. every level has level_seconds on the clock and a par to beat (level_par). cartdata slot 1 keeps `unlocked`, and slot 10+level the fastest brew of each level, in frames, 0 when it has not been brewed.

**main.lua:9** `function start_run(from)`

`intro` counts the frames of a run that began at the title, where the forest takes its shape as she arrives (unsettled, in forest.lua). `from` is the mode the run was started in, or nothing for a run from scratch.

**main.lua:14** `local shift=witch.x-was+(from=="title" and title_view-64 or `

the hut is not put back: it is where it was beside her, on the title or in the last forest, in the middle of whatever step it was taking, and does not have to stride in from off the screen (keeping its place on the screen: the title's view is title_view pixels to the left of the place it follows, the game's 64)

**main.lua:19** `foot.to_x=(foot.to_x or 0)+shift`

and where a foot in the air is coming down

**main.lua:21** `for puff in all(hut.smoke) do puff.x+=shift end`

and its smoke, and where it last saw her

**main.lua:32** `function play_music(pattern)`

the music: a pattern is started only when it is not the one already playing, so the play loop can ask for one every frame. it keeps the first three channels and leaves the fourth for the sound effects. the patterns (gen_cart.py's MUSIC): 0 the forest's tune, 4 the title's lullaby, 6 the brew's fanfare going on into the glow, 8 the pot gone cold, 9, 11 and 13 the trip's three stages, 15 the sit, 16 wearing off.

**main.lua:41** `function choose_level()`

on the title and after a failure, up and down choose a level from those unlocked. not left and right, which are for moving.

**main.lua:45** `function level_text()`

the level, with pico-8's down arrow (131) before it when there is a lower one to choose and its up arrow (148) after it when a higher

**main.lua:80** `play_music(witch.poison<1 and 0 or witch.sat and 15 or witch`

the music follows the trip: the forest's tune with no poison in her; the sit's while she sits; wearing off once the trip is past (witch.trip 0) while the poison lasts; otherwise a stage for her dose, one for one or two, two for three to five, three from six.

**main.lua:86** `elseif frames_left==0 and #flights==0 then`

time is up, unless what she has delivered is still in the air on its way to the pot: then the potion is brewed when it lands

**main.lua:96** `if mode_frames>(mode=="brewed" and again_frame or 30) then`

a press does not count until the screen has been seen

**main.lua:98** `if mode=="brewed" then level=min(level+1,unlocked) end`

from a brewed potion, X goes on to the next level, O brews the same one again and down goes back to the title

**main.lua:111** `return flr(frames/6)/10 .."\147"`

pico-8's hourglass (147) stands for seconds wherever a time is shown

**main.lua:125** `function draw_hud()`

the recipe runs along the bottom of the screen, over the earth, and leaves the sky to the hut and the moon

**main.lua:130** `if slot.state>0 then`

yellow once it is in the basket, green once it is in the pot

**main.lua:134** `local away=near(cauldron_x)-witch.x`

which way the pot is: the cauldron, small, in a green glow, with an arrow on the side it lies

**main.lua:144** `print("l"..level,83,121,6)`

the level, between the pot and the broom

**main.lua:145** `local rested=1-witch.broom_wait/broom_rest`

the broom, and under it how rested it is (grey while it rests)

**main.lua:167** `draw_banner("the pot went cold",8,5,"\151 try again "..level`

try again, or pick another level that is unlocked

**main.lua:179** `draw_backdrop(camera_x,frames_left/60/level_seconds)`

from the back: stars, the moon, the trees and far bats; then the hut; then the world; then the leaves and bats nearest the eye

**main.lua:180** `if mode=="brewed" then silhouette() end`

after a brew the world is silhouettes (silhouette, in effects.lua): only the windows, the lantern and the potion's light show. it is set again after the trip's ripples, which change the palette.

**main.lua:182** `local view_x,view_y=camera_x+rnd(shake/4)-shake/8,rnd(shake/`

the world is drawn `view_drop` pixels down the screen, which also leaves room below it for the view to be shaken

**main.lua:186** `draw_trip()`

what poison does to all of that: its ripples go over the sky, the hut and the ground, and behind the mushrooms and the witch

**main.lua:193** `if message_frames>0 then`

what she says, over her head, in the world with her

**main.lua:198** `x,y=message_x+age*0.35+sin(age/50+letter/7)*2,`

each letter rising, drifting off with the breeze and wavering, a little out of step with the one before it

## potion.lua

**potion.lua:1** `family_colours=split"8,12,10,7,13,11,4"`

potion.lua : the recipe, and what picking and delivering do to it.

mushrooms are kinds 1..28: seven families of four forms, kind family*4+form+1. the forms of a family are nearly alike, and none is the good one: each run the recipe names its own kinds, all different, and the other forms of their families are the lookalikes. exactly one of each wanted kind grows.

the recipe is a list of slots, each a mushroom kind and a state: 0 still wanted, 1 in the basket, 3 in the air on its way to the cauldron, 2 in the cauldron. nothing is ever taken back out: picking the wrong mushroom poisons her, which slows her, grounds her broom and sets the mushrooms dancing faster (see `dance` in effects.lua).

the colour each family is mostly made of: redcaps, bluecaps, goldcups, moonpuffs, duskbells, mosshoods, morels

**potion.lua:3** `function new_recipe()`

as many mushrooms as the level wants, no two the same and no more than two of a family. one family, picked at random, is left out of every recipe, so that there is always something that is plainly not wanted.

**potion.lua:18** `function say(text,colour,drifts)`

words over her head. with `drifts`, they are let go where she said them and waft away on the breeze like smoke, letter by letter; otherwise they stay over her as she goes.

**potion.lua:23** `function slot_in(state,kind)`

the first slot in a state (or in any, given nil), of one kind or of any

**potion.lua:35** `if wanted and witch.confused then`

while the mushrooms are shape-shifting she cannot pick a right one: it is eaten and poisons her like any other. but it was the only one of its kind, so some mushroom the recipe does not want turns into one, somewhere in the forest. (if there is none left to turn, she has it after all.)

**potion.lua:48** `burst(witch.x,witch.y-6,"12,10,1.2,5,7,0.7")`

a good one goes off in gold, with a few white sparks

**potion.lua:51** `witch.dose=witch.poison>0 and witch.dose+1 or 1`

a bad one poisons her: it bursts in a sick green cloud and jolts the view. it costs her the time the poison lasts and nothing else; what she has gathered is safe. another within the eleven seconds it stays in her is a bigger dose, with no ceiling, and starts the eleven seconds again; left alone that long she is clean, and the next is a first dose

**potion.lua:63** `function deliver()`

at the cauldron the basket empties: each mushroom flies from her pocket to the pot, one after another. anywhere over the pot will do, in the air as well as on the ground, so that she cannot jump or fly past it by mistake: the broom covers 3.2 pixels a frame, and the pot is 24 across. true once every mushroom of the recipe has landed in it.

## title.lua

**title.lua:1** `function reset_title()`

title.lua : the title screen. it is made of pieces, each with a function of its own that draw_title calls in turn, back to front. take a piece out, or put one in, and the rest still stand.

the scene is the game's own hut, walking for ever after a place that moves steadily to the right, with the view following; so the swamp scrolls past as it walks. `witch` on the title is only that place.

**title.lua:6** `local start=witch.x-title_pace*hut_keenness`

where it would be if it had been walking all along

**title.lua:10** `title_family=flr(rnd(7))`

the family of mushrooms shown along the bottom this time

**title.lua:11** `for frame=1,120 do update_title() end`

two seconds of walking before it is ever seen, so that it opens in its stride and not shuffling into it

**title.lua:17** `if btnp(4) then cabinet_open=not cabinet_open end`

o opens the cabinet of potions brewed, and shuts it; in it up and down turn a screen of shelves, left and right a level

**title.lua:22** `local far=cabinet_open and 2.4 or 1`

the doors (cabinet_door): 0 open, 1 shut. turning to another level (cabinet_next) shuts them, and the door then counts on past 1 while they stay shut: a fifth of a second still, then along to the next cabinet (draw_cabinet slides from 1.72 to 2.34), and at 2.4 the page turns, the door is 1 again and they open on it.

**title.lua:27** `function draw_title_hut(camera_x)`

the hut as a black shape against the night, with only what glows let through: the yellow and orange of its windows and lantern, and what is bone white

**title.lua:34** `function draw_title_mushrooms(camera_x)`

a taste of the game along the bottom: mushrooms as they are in the forest, in clusters of three that the walk scrolls past, under a warning. each is a black shape with only its markings let through, which is where the forms of a family differ. three clusters in four are of the one family picked for this visit to the title, running through its four forms; the fourth is of another.

**title.lua:38** `local dark=family_colours[family+1]`

the colour most of this family is made of

**title.lua:41** `local beat=t()*2+cluster+place/3`

they dance as they do in the forest

**title.lua:54** `rectfill(0,title_ground,127,127,0)`

the ground it walks on, which is also what the words below are on

**title.lua:58** `print_all("\^w\^t itchcap|33|10|2;\^w\^t itchcap|32|9|7;harv`

the fixed words, all in one print_all: the name in letters twice the size with a purple shadow (its w left as a space, drawn by draw_title_logo); under it what there is to do; the warning, in red with a black edge so that it reads over the hut's legs and over the sky alike; what the buttons do, with the buttons as pico-8 draws them (139 and 145 are left and right, 142 is o, 151 is x, 148 is up); and the cabinet's button

**title.lua:61** `title_w="xx....xxxx....xxxx....xxxx....xxxx.xx.xxxx.xx.xxxxx`

pico-8's own w, three pixels wide, doubled reads as a u: the logo's w is drawn by hand from this string, eight wide and ten tall like the doubled letters, x for a pixel, in white over its purple shadow. then a witch's hat on the first letter and a mushroom growing from the second, for the two things it is named after

**title.lua:76** `spr(21,113,107)`

a broom for the word in the buttons' line; then the level, and the invitation to play

**title.lua:77** `print(level_text(),9,115,10)`

the level, chosen with up and down, and beside it the time to beat or, turn about, her own best

**title.lua:81** `if t()%1<0.6 then print("\151 to play",44,122,7) end`

flashing, like "insert coin"

## victory.lua

**victory.lua:1** `potion_wheel=split"8,9,10,11,11,12,12,13,2,14"`

The potion brewed, the sequence that shows it off, and the cabinet. Test carts that have no need of it include `tests/stub_victory.lua` in its place. A potion's colour is the mushrooms' colours mixed as paints mix, round a wheel of hues (`potion_wheel`, ten spokes): each family has its hue (`family_hues`, in family order; the moonpuffs, white, have none, -1), and the potion is the hue between them, so red and blue brew plum, blue and gold green, red and gold amber, moss and violet blue. Its glints are the colour across the wheel. The nine colours there are, in the cabinet's order (`potion_order`), and their words (`potion_colour_words`); and ten kinds of potion (`potion_types`), which with the colour make its name, 90 in all.

**victory.lua:7** `function settle_potion()`

Settles the potion from the recipe: `potion_kinds`, the sum of its mushrooms' kinds mod 10, is its kind (and so its name's second word, its bottle, its strangeness and its thickness); `potion_mix` the colours of the mushrooms that went in, for its bubbles and swirls; `potion_mushroom` the first of them, which may float in it; `potion_colour` and `potion_glint`; and `potion_slot`, its colour's place in the cabinet. Moonpuffs alone, or hues that cancel out, brew moonlight.

**victory.lua:31** `boil_frames,words_frame,again_frame=70,115,150`

The victory, by mode_frames: the pot boils over in the potion's colour for boil_frames, then goes up in a burst and the bottle rises out of it, and then the words come; the buttons answer after again_frame.

**victory.lua:44** `potion_shapes=split("12,11,6|7,12,9|15,8,5|10,11,10|12,9,7",`

The five bottles: half the body's width, half its height, the neck's length.

**victory.lua:46** `function draw_potion(x,y,size)`

The potion, its cork's top middle at x,y, at `size` (1 on the victory screen, smaller in the cabinet). Its kind settles its bottle (kind mod 5), its strangeness (kind mod 4: a hen's tail, hen's legs stepping in place, an eye that looks about and blinks, or a mushroom floating in it) and how thick it is (thin, its bubbles race and its swirls turn quickly; thick, they crawl). How fast it was brewed settles its mood: under par it is lively, full to the shoulder, bobbing, frothing at the top, its bubbles quick; over, drowsy, half full, swaying, slow. Each potion keeps its own time, offset by where it is drawn, so that a shelf of them is not in step.

**victory.lua:54** `local skin=split(split("14,4,2|11,3,1|6,5,13","|")[potion_ki`

Its appendages are the hut's own: the tail (draw_feathers) and the legs (draw_leg), at a size to suit the bottle.

**victory.lua:69** `local surface=body_y+tall*(quick and 0.4 or 1)+sin(now*thin/`

The liquid fills the glass from its surface down, wavering; two slow swirls run through it in the colours of the first and last mushrooms that went in, and its bubbles are the mushrooms' own colours.

**victory.lua:106** `function draw_victory(pot_x)`

The victory screen, the world in silhouette behind it: the potion rises from the pot to the middle of the screen, high enough to leave the witch's silhouette in view under it, with the moon behind it at its phase when the brew went in (the time that was left), and from level 5 a glowing aura in its glint colour.

**victory.lua:120** `local name=(potion_quick and "lively " or "drowsy ")..potion`

Its name, three words (lively or drowsy, its colour, its kind), on a plate across the top (draw_banner, shared with the pot gone cold) in the potion's colour, bordered in its glint. Behind the plate, a ribbon's tails: sprites at (96,88), a swallowtail or a slant cut by its kind, the left one and the right mirrored, tinted the first mushroom's colour with a fold in the glint. On the band above the status bar, X to gather on (the next level), O to brew this one again, down for the title, and the time, par and best, green under par and yellow for a new best.

**victory.lua:134** `function keep_potion()`

The cabinet remembers every potion brewed: cartdata 30+slot has a bit for each kind of that colour brewed, and 40+slot a bit for each brewed lively.

**victory.lua:140** `function potion_new()`

Whether the potion this recipe would brew is one not yet found: make_forest tries recipes until it finds one that is.

**victory.lua:145** `function count_stars()`

A level's star: every potion the level can brew has been found. Which those are, gen_cart.py works out and stores in the map from 0x2800: for each level nine masks of two bytes, one for each colour, a bit for each kind.

**victory.lua:156** `function draw_cabinet()`

The cabinet: a page for each level (cabinet_page), holding only the potions that level can brew, three to a shelf and two shelves to a screen, up and down turning a screen at a time (cabinet_row, eased into cabinet_y). A potion found is drawn as it would be, with its three-word name under it, lively in green and drowsy in grey; one not yet found is a question mark in its colour. The heading counts those found, with the level's star.

**victory.lua:188** `local door,near=min(cabinet_door,1)*64,mid(0,cabinet_door*1.`

Its two doors swing open and shut (cabinet_door, title.lua), each with a panel and a brass knob. Each level has a cabinet of its own, side by side: turning a page, the shut doors slide along to the next one (`near`, 0 to 1, from the door's count past 1). Each cabinet carries the moon in wood colours across its doors' seam, split as they open and waxing from level 1 to 9, and a band in its level's potion colour.

## witch.lua

**witch.lua:1** `function reset_witch()`

witch.lua : the player. x is her middle and y her feet, in pixels.

the ground is solid all the way down, so a single point at her feet is enough to stop her at a step; branches never block, they only catch her when she comes down onto them from above.

**witch.lua:2** `witch=parse_record("vx=0,vy=0,facing=1,air_frames=0,jump_buf`

her starting numbers, read by parse_record. poison counts down from poison_frames; dose is how many wrong mushrooms deep she is

**witch.lua:9** `w.trip=max(w.poison/poison_frames*4-1)/3`

the poison is in her for eleven seconds, and another wrong mushroom in that time is a bigger dose; but what it does to her trails off and is gone in the last quarter of it. trip is how strongly she feels it, from 1 down to 0.

**witch.lua:11** `local top_speed=run_speed/(1+w.trip*deep/4)`

it slows her, a little at one dose and to a third at eight

**witch.lua:12** `w.sat=w.dose>=9 and w.poison>poison_frames-sit_frames`

and at nine doses she has had too much: she sits down where she is, and can not walk, jump, fly or pick for five seconds

**witch.lua:13** `w.confused=w.trip>0 and w.dose>5 and (w.dose<9 or w.sat)`

from six doses, for as long as she feels it, she cannot tell one mushroom from another (draw_mushrooms, pick_mushroom); but once she has sat out nine, her head has cleared enough to tell them again

**witch.lua:14** `local idle=w.sat or mode!="play"`

idle, she takes no orders: while she sits, and once the run is over (brewed or gone cold) while she lands and comes to rest

**witch.lua:15** `w.unsteady=w.confused and 1 or w.trip>0 and w.dose>2 and 0.4`

and how unsteady the world about her is (unsettled, in forest.lua): a little from three doses, wholly when she is confused

**witch.lua:17** `if btnp(3) and not idle then`

down: a cackle, for the joy of it

**witch.lua:23** `if btnp(2) and w.broom_wait==0 and not idle then`

up: the broom. it carries her a screen's width the way she faces, skimming the ground, and then has to rest.

**witch.lua:24** `w.flying,w.broom_wait,w.fly_y=broom_frames,broom_rest,w.y`

it flies level, at the height she was at when she called it

**witch.lua:30** `if w.trip>0 then`

poisoned, she flies drunk: the broom goes no faster than she walks unpoisoned, and wobbles up and down over the ground, more with the dose, before it sets her down. it keeps the way she was facing and still clears what is ahead.

**witch.lua:32** `weave=(1-cos(w.flying/20))*(3+deep*1.5)`

two smooth swells in a flight, with no corner at the bottom

**witch.lua:35** `w.fly_y=min(w.fly_y,min(ground_top(w.x),ground_top(w.x+w.fac`

it lifts only for ground that is in its way, just enough to skim it, and does not come down again until the flight is over. it looks two tiles and more ahead, and she is eased towards the height it wants, so that she swoops over a step and does not jump.

**witch.lua:44** `w.vx*=0.8`

to a stop: left to itself a leftward speed shrinks to the smallest number below zero and stays there, and she creeps for ever

**witch.lua:57** `if btnp(4) and not idle then w.jump_buffer=6 end`

a jump pressed just before landing, or just after walking off an edge, still counts

**witch.lua:63** `if not btn(4) and w.vy<-1 then w.vy=-1 end`

letting go early makes a short hop

**witch.lua:82** `local w,frame=witch,0`

frame 0 stands, 1..4 walk, 5 rises and 6 falls

**witch.lua:88** `if w.flying>0 then`

on the broom she sits as she falls, and the broom is drawn under her: a brown stick with a yellow brush at its tail

**witch.lua:96** `if w.trip>0 and w.dose>2 then`

while she feels a third dose or more her face is green, and her hat and dress and their shadow pulse through the bright colours, out of step

**witch.lua:101** `spr(w.sat and 170 or 32+frame*2,w.x-8,w.y-16,2,2,w.facing<0)`

sat down, she has a picture of her own

**witch.lua:103** `if w.sat then`

and a ring of little mushrooms goes round her head, one of each family, each changing from form to form of its family as it goes: the confusion has gone to her head
