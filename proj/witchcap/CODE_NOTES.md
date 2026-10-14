# Witchcap code notes

The cart's Lua carries no comments: PICO-8 holds a cart to 65535 characters
of source as well as 8192 tokens, and comments cost characters. They live
here instead. Each note is headed with the module and the line it is about,
the line of code it stood above. When code moves, move its note's line with
it; when code changes, change its note. `py run_tests.py` fails if a
comment finds its way back into a module.

## data.lua

**data.lua:1**

data.lua : tuning, as text parsed at boot. speeds are pixels a frame at 60 frames a second.

**data.lua:54**

the level_ rows are lists, one number for each of the nine levels: how many mushrooms the recipe wants, how many imposters (other forms of the wanted mushrooms' families) grow, and the par, a time in seconds to beat. the rest of a forest's 22 mushrooms are of families the recipe does not use, and plainly something else. every level has the same clock, level_seconds. the pars are about twice what the bot in tests/pace.lua takes on foot, stopping 3/4 of a second at each mushroom (5 17 21 27 29 29 29 29 29 seconds), and less than twice for the last three levels, which differ only in their pars.

## effects.lua

**effects.lua:1**

effects.lua : sparks, the shake of the view, the beat the mushrooms dance to, and the mushrooms that fly from the witch's pockets into the pot.

a spark is a pixel with a speed and a life. a flight is a recipe slot on its way to the cauldron: its frame counts up from below zero, so that several leave one after another, to flight_frames, when it lands and the slot is in the pot.

**effects.lua:5**

`count` sparks of a colour thrown out from a place, at up to `speed`

**effects.lua:15**

where the brew is: the mouth of the pot

**effects.lua:21**

the mushrooms' dance: two beats a second, and six while she is poisoned, when they are that much harder to tell apart (no faster for more doses: faster than this it stops looking like a dance)

**effects.lua:22**

how strong the ripples about her are (draw_trip) from the first mistake, and then, faint at the least, for as long as any poison is in her, while another wrong mushroom is a bigger dose

**effects.lua:49**

from her pocket to the pot in an arc

**effects.lua:57**

poison is a short trip. for as long as she feels it the witch pulses through colours (draw_witch) and rings of turned colour spread out from her over whatever is there: everything a ring is passing over is moved some steps round a wheel of colours, and the wheel turns with time. nothing is moved: no pixel leaves its place, only changes colour. the status bar is drawn after this and is left alone, so the recipe can still be read.

the wheel: each colour's place in this list is the colour it becomes. there are three rings in it, so that dark stays dark and bright stays bright and shapes keep their outlines: black, the blues, purple, grey and dark green go round one; brown, red, lavender, blue, green and orange another; and the pale colours a third.

**effects.lua:60**

sets the draw palette to `steps` steps round the wheel

**effects.lua:68**

the aura about her is ripples, like rings on water: each is born at her, spreads outward, thinning as it goes, and is gone when it has spread as far as it will. they never draw back in. up to four are on their way at once, a quarter of a spread apart. `aura` (update_effects) is how strong it all is, from 0 to 9: it follows what she feels times her dose, but eased, so that another wrong mushroom deepens what is already there and does not start it again, and it thins away at the end. more of it is more rings, thicker, reaching further: three times her own size across at one dose and five times at nine, never the whole screen (a circle wider than the screen shows as a flat stripe). the view is never shaken by the trip.

**effects.lua:70**

the screen is used as the sprite sheet (manual: 0x5f54), and each ring is drawn onto itself a row at a time through a turned palette, black included: on each row, the piece of it left of her and the piece right, or one piece where the row misses its hollow middle.

**effects.lua:74**

the second ring comes in a little past two doses, and so on

**effects.lua:76**

how far through its spread it is

**effects.lua:79**

(fifteen seconds is a whole number of times round the wheel)

**effects.lua:82**

whole pixels, so that a row is copied exactly onto itself

## forest.lua

**forest.lua:1**

forest.lua : the level. ground and branches are written into the map (128 columns, rows 0..15); mushrooms are a list. make_forest also draws up the run's recipe, since what grows depends on it.

the forest is cut into cells five columns wide. the ground only changes height between cells, by two tiles at most, and a branch sits three tiles above its own cell's ground, so everything is within one jump of somewhere. the three cells in the middle (columns 55..69) are the clearing, flat and bare, with the cauldron at its centre. the ground is kept low on the screen (rows highest_row..lowest_row) to leave the sky to the hut. tests/test_forest.lua walks generated forests to check.

**forest.lua:4**

only the sixteen rows the forest uses

**forest.lua:6**

what grows, one to a cell: one of each mushroom the recipe wants; as many imposters as the level has, which are other forms of the wanted mushrooms' families; and for the rest, mushrooms of families the recipe does not use

**forest.lua:44**

the forest is a cylinder: 128 columns round, and the same in both directions for ever. places are plain numbers that are never wrapped; only looking at the map wraps. 3840 is thirty times round, to keep the column positive.

**forest.lua:52**

the copy of a place that is nearest the witch, whichever way round

**forest.lua:56**

the height of the ground's surface at x, in pixels down the screen

**forest.lua:63**

a flat clump of leaves with moss hanging from it in strands

**forest.lua:71**

a swamp tree: a leaning trunk that spreads at the foot, and two limbs

**forest.lua:86**

a dead tree: a thin trunk and bare forks to either side in turn

**forest.lua:99**

a toadstool the size of a tree: a stalk, and the top half of an oval

**forest.lua:105**

its gills, hanging a little below the rim

**forest.lua:110**

the moon is the clock: `moon` is the share of the time left, 1 a full moon and 0 a new one. the whole disc is always there in shadow, and the lit part wanes across it the way the moon's does: always lit from the left limb, as far as an edge that goes from the right limb through a half moon to a crescent. it is always in the top right corner, and as far away as a moon is: in front of the stars and behind everything else. the trees, the hut and the leaves overhead all pass across it; the seconds in the status bar are the clock that is never hidden.

**forest.lua:123**

stars that stay put, each winking out now and then

**forest.lua:129**

trees at half the camera's speed, twelve of them to a lap of the forest, so that going right round brings the same ones back

**forest.lua:133**

half are mossy swamp trees, a quarter dead ones, a quarter toadstools

**forest.lua:141**

far bats, small and black against the sky

**forest.lua:149**

where a bat is: bats fly through. each crossing is a new one, with a height, a way and a slant of its own, and a while out of sight before the next. `period` is the seconds from one crossing to the next.

**forest.lua:157**

nearer than everything: leaves along the top of the screen with creepers hanging from them, sliding at one and a half times the camera's speed. they stay in the top 18 pixels, above anywhere the witch can reach, and there are 48 clumps to a lap of the forest.

**forest.lua:168**

a leaf at its tip

**forest.lua:172**

near bats, larger and quicker, with their eyes showing

**forest.lua:178**

coming from the title, where the ground is flat, the forest takes its shape in a ripple that runs out from the witch: this is how far below its place the ground at x still is (above it, if less than 0). before the ripple reaches it, it is level with the clearing; then it goes to its own height and a little past, and settles. `intro` is the frames since she arrived from the title (start_run), and large otherwise. and while she is unsteady (witch.unsteady: a little from three doses, fully once she is confused at six), the world is never quite in place away from her: ground towards the edges of the screen is out of its shape and rippling, by as much as she is unsteady, and settles into place as she comes near it.

**forest.lua:192**

a column at a time, each as far out of place as it still is

**forest.lua:196**

the map twice over, for where the view crosses the join

**forest.lua:201**

the pot is drawn in grey and shown as black iron

**forest.lua:205**

the brew bubbles

**forest.lua:211**

how high a dancing mushroom is off the ground: a little hop at the start of each beat, and the rest of the beat on its stem

**forest.lua:215**

the mushrooms are drawn apart from the ground they grow on, after the trip's ripples, which go behind them

**forest.lua:217**

they dance, each on its own beat: a hop, and a lean on every other one. kind k is sprite 63+k, and its leaning step is the sprite below. `dance` counts the beats, and counts faster while she is poisoned.

**forest.lua:218**

from her sixth dose of poison, for as long as she feels it, a mushroom will not hold still to be looked at: on every beat it is the same form of the next family round, so that nothing growing can be told from anything else, and nothing she picks then is any good (pick_mushroom).

**forest.lua:220**

round the six other families: never, while this lasts, its own

**forest.lua:222**

in the ripple from the title a mushroom comes up with its ground, and is not there until the ripple is

## hut.lua

**hut.lua:1**

hut.lua : baba yaga's hut, a giant in the backdrop that keeps up with the witch on chicken legs. it is taller than the screen: its roof is off the top, and what shows is its eave, its walls, its door and its legs. it touches nothing; it is only company.

hut.x is its middle, in world pixels. it heads for the witch at a speed that grows with how far ahead she is: a walk of hut_speed when she is near, up to a run of hut_run, which is faster than her broom.

a foot stays planted while the hut goes over it. the foot behind lifts once the other is planted and the hut has settled onto it, swings through slowly (hut_step_frames at a walk, 14 flat out) and comes down as far ahead of where the middle will be as the other is behind it. so the feet go in turn, one always holding the hut up and a foot nearly always on its way. foot.step counts a step's frames down from foot.frames.

hut.facing is 1 or -1, the way it last walked. hut.turn follows it from one to the other in two thirds of a second.

the hut is a box seen from three quarters on: its long side, and at the end it is walking towards, its front, with the door and the skull, narrowed by the angle. as it turns the front widens and the side narrows, until at the middle of the turn the front is flat to the camera; then the other side opens out behind it. the knees bend by as much as turn, so they swing through straight as it comes round.

a leg is a thigh and a shank, each `hut_bone` pixels long, meeting at a knee worked out from where the hip and the ankle are. they are drawn solid, as rows of filled circles (draw_limb), so that nothing can show through them and nothing shimmers when they move.

**hut.lua:4**

how far its lantern hangs off plumb, in pixels, and how fast that is changing

**hut.lua:5**

how far its body is lifted for the ground it stands on: 0 or less

**hut.lua:6**

how fast it is going, and whether it has set off after her

**hut.lua:7**

the puffs of its chimney's smoke, each in the world where it was let go, and where the chimney's top was when last drawn

**hut.lua:8**

it stands with one foot ahead of the other

**hut.lua:17**

it keeps the witch in the middle of itself: the further she gets ahead the faster it goes, from a walk up to a run that outpaces her broom, so it is never off the screen for long (a little to her left of the middle, which leaves the moon clear of its wall when it stands) it is lazy about it. it does not stir for a small move of hers: it sets off only when she is hut_lazy pixels from where it would stand, and then keeps going until it is there. and it gathers and loses its speed over a few frames, so its feet are not for ever shuffling.

**hut.lua:23**

it is a giant, and heavy: it takes a good while to get up to speed, unless it is being left behind, when it surges after her; it slows sooner, so as to come to a stop where it means to. it turns about only once it is truly walking the other way, and then slowly, over a second and a half. and it goes no faster than it must to keep up with how fast she is going: when she dawdles, even on her broom, so does it

**hut.lua:24**

and how many frames she has stood still

**hut.lua:29**

and it moves in heaves: as each foot comes down it all but stops for a moment, settling its weight onto it, before it pushes on again. (it does not have to keep exactly in step with her for that; it makes the time up between footfalls.) and while it is turning about it hardly moves: it turns on the spot, shuffling its feet round, and then sets off the new way.

**hut.lua:30**

(and how long since a foot came down)

**hut.lua:35**

the lantern is a weight on a chain: it trails behind by as much as the hut is moving, and is pulled towards that place like a spring, so that it swings past and back whenever the hut changes speed

**hut.lua:37**

how much of a run it is in, from 0 at a walk to 1 flat out. running, its strides are longer and its steps quicker.

**hut.lua:41**

where this foot belongs when the hut is standing, and how far it is behind the middle, and the other foot, the way the hut is going (its own place, or, better, as far the other side of the middle as the other foot is, so that its weight is between them, if that is not too close or too far. where she is has nothing to do with it: a planted foot never moves because she has come near it, or it would seem to weigh nothing. she is kept clear only of where a foot is about to be put down.)

**hut.lua:45**

a swinging foot goes where the hut goes, and hurries if the hut has picked up its pace since it lifted. (but where it is to land was chosen when it lifted, and is never changed in the air but for that.)

**hut.lua:49**

every footfall jolts the lantern forward on its chain, and the hut settles onto the foot

**hut.lua:51**

(less at a run, and not at all flat out)

**hut.lua:55**

a foot lifts only while the other is planted and holding the hut up, never both at once, and not until its weight has settled

**hut.lua:56**

(and walking, the feet take turns, even as it turns about: the foot that has just come down is not lifted again, which looked like a foot put down wrong and moved. the other waits until the middle is over it or past it.) the foot behind lifts as soon as the hut has settled onto the other, and swings slowly through, past it, to come down as far ahead of where the middle will be as the other is behind it then, its weight between them: one foot out in front, the hut moving on over it, the other drawn up from behind and on ahead to catch it, and so on, a foot always on its way. the slower it goes, the longer each swing, so its strides stay long. (a step that would come down on her goes on past her, not short.)

**hut.lua:57**

(where the middle will be, if it keeps up half its pace: it may well be slowing to turn)

**hut.lua:58**

(and never more than 24 ahead, 48 flat out, as it may be when the other foot was left far behind by a change of pace)

**hut.lua:59**

where it lands is worked out once, here, to be right: if the hut is coming to a stop, it is the foot's place to stand, so that it does not have to be moved again; and never within 12 of the other foot

**hut.lua:63**

stopped, it brings its feet back under itself; and once she has stood still at a mushroom for two seconds, a foot that is behind the mushroom, hiding it, steps calmly off it

**hut.lua:72**

the body goes steadily on where the hut is going, driven by the legs behind it; it does not lurch from foot to foot

**hut.lua:74**

where the ground under its feet is higher than the clearing's, it lifts its body by as much and keeps its legs their length; it does not crouch to stay on the screen. over lower ground it stays put.

**hut.lua:76**

a puff of smoke from the chimney every third of a second, which rises slowly and drifts lazily on the air, whatever the hut does

**hut.lua:89**

a limb from one joint to another, solid: a row of filled circles close enough to run together, shrinking from one radius to the other. it is drawn twice, first in `edge` and then a pixel smaller in `colour`, which leaves it a dark outline.

**hut.lua:99**

a place for a foot that is not behind the mushroom the witch is standing at: a pink foot behind it would make it hard to read. a place within hut_clearance of it is moved out to that distance, towards `from`. only the mushroom she is at counts, and only once she has stood there a while (update_hut): feet come down on mushrooms freely as the hut walks, or a forest thick with them would have it striding far out to find room. (not on the title, where there are none.)

**hut.lua:111**

in a forest the hut stands on the forest's ground. away from one (the title), `ground_y` is a level line for its feet.

**hut.lua:114**

the floor of the hut, which lifts as it turns and settles onto each footfall. it does not float: it hangs off its planted legs, which cannot stretch. over a planted foot its body is at its height; as it goes on past the foot, the leg slants and the body comes down with it, as far as the leg makes it, and rises again over the next. (each leg, bearing weight, is taken as 44 long, its hip 30 above its ankle.)

**hut.lua:125**

a stepping foot is lifted, low, in an arc

**hut.lua:127**

from the side one hip is just behind the other; from the front they are apart, and then the leg of the foot further left is the left one, so that the legs never cross as it turns

**hut.lua:131**

the knee stands off the line from hip to ankle by what the two bones have to spare, and bends backwards, as a hen's does

**hut.lua:134**

a pink shank with a knob of a knee, and over it a thick brown thigh, feathered to a ragged hem at the knee

**hut.lua:139**

its toes: spread on the ground, half curled as it lifts and as it comes down, clenched in the air between. the three pictures are one under another, and the ankle is 13 pixels in from the heel.

**hut.lua:146**

the body: its side, as wide as the turn leaves it, and its front, which is narrow at three quarters and full width when it faces the camera. the front is at the end the hut is walking towards. it is nearly square: 42 along the side, with one window, and 48 across the front

**hut.lua:153**

the far end of its side wall, its back

**hut.lua:154**

a hen's tail, behind it all: a fan of brown feathers rising from its back, swaying as it goes

**hut.lua:158**

a crooked stone chimney over the back: four courses of stones, each set a little further over than the one below, leaning back. it is on the far slope of the roof when the hut faces left, and drawn before it, so that only its top shows over the ridge; facing right, it is on the near slope.

**hut.lua:169**

its smoke leaves the chimney's top and is then in the world, not on the hut (update_hut): it hangs where it was let go and drifts

**hut.lua:174**

the walls. each wall's picture has three columns at its ends that are empty on some row; the ends that meet are left off, so that the walls join at the corner with no gap.

**hut.lua:176**

over them its roof: one great thatch of straw, wider as it comes down and overhanging the walls, that covers their tops. its strands run the whole way from the ridge to the eave, fanning out, dark and pale, and end raggedly. (no orange or yellow in it: on the title only those, and white, show through the black.) it is a hut of one storey: the eave comes down to just over the windows, and above them there is only roof and chimney it is low and broad, a long ridge with rounded shoulders

**hut.lua:185**

its lantern, carried out in front as an angler fish carries its light: a wooden prow juts from the front wall, with a brace under it like the bracket of a tavern sign, and an iron lantern hangs from its tip on a chain. forward is the way the front faces, so at three quarters the prow sticks out ahead of the hut, and as the front comes round to the camera it draws in until the lantern hangs over the door.

**hut.lua:193**

its light is the amber of the hut's windows: a halo of every other pixel that breathes, and behind the panes a flame that flickers between white and yellow

**hut.lua:199**

and the lantern is its head. of its two arched panes only the one on the side it faces is lit, an eye; the other is iron. face on, in the middle of a turn, both are dark, and the other eye opens as it comes round. a little beak juts from the side it faces.

## main.lua

**main.lua:1**

main.lua : the loop, the screens and the hud.

mode is "title", "play", "brewed" (the recipe was delivered in time) or "cold" (the time ran out).

there are nine levels. `level` is the one being played and `unlocked` the highest that may be: brewing a level unlocks the next. every level has level_seconds on the clock and a par to beat (level_par). cartdata slot 1 keeps `unlocked`, and slot 10+level the fastest brew of each level, in frames, 0 when it has not been brewed.

**main.lua:4**

the tune keeps the first three channels and leaves one for sounds

**main.lua:11**

`intro` counts the frames of a run that began at the title, where the forest takes its shape as she arrives (unsettled, in forest.lua). `from` is the mode the run was started in, or nothing for a run from scratch.

**main.lua:16**

the hut is not put back: it is where it was beside her, on the title or in the last forest, in the middle of whatever step it was taking, and does not have to stride in from off the screen (keeping its place on the screen: the title's view is title_view pixels to the left of the place it follows, the game's 64)

**main.lua:21**

and where a foot in the air is coming down

**main.lua:23**

and its smoke, and where it last saw her

**main.lua:34**

on the title and after a failure, up and down choose a level from those unlocked. not left and right, which are for moving.

**main.lua:39**

the level, with pico-8's down arrow (131) before it when there is a lower one to choose and its up arrow (148) after it when a higher

**main.lua:79**

time is up, unless what she has delivered is still in the air on its way to the pot: then the potion is brewed when it lands

**main.lua:88**

a press does not count until the screen has been seen

**main.lua:89**

from a brewed potion, on to the next level

**main.lua:96**

pico-8's hourglass (147) stands for seconds wherever a time is shown

**main.lua:103**

the recipe runs along the bottom of the screen, over the earth, and leaves the sky to the hut and the moon

**main.lua:108**

yellow once it is in the basket, green once it is in the pot

**main.lua:112**

which way the pot is: the cauldron, small, in a green glow, with an arrow on the side it lies

**main.lua:122**

the level, between the pot and the broom

**main.lua:123**

the broom, and under it how rested it is (grey while it rests)

**main.lua:145**

try again, or pick another level that is unlocked

**main.lua:157**

from the back: stars, the moon, the trees and far bats; then the hut; then the world; then the leaves and bats nearest the eye

**main.lua:159**

the world is drawn `view_drop` pixels down the screen, which also leaves room below it for the view to be shaken

**main.lua:162**

what poison does to all of that: its ripples go over the sky, the hut and the ground, and behind the mushrooms and the witch

**main.lua:168**

what she says, over her head, in the world with her

**main.lua:173**

each letter rising, drifting off with the breeze and wavering, a little out of step with the one before it

## potion.lua

**potion.lua:1**

potion.lua : the recipe, and what picking and delivering do to it.

mushrooms are kinds 1..28: seven families of four forms, kind family*4+form+1. the forms of a family are nearly alike, and none is the good one: each run the recipe names its own kinds, all different, and the other forms of their families are the lookalikes. exactly one of each wanted kind grows.

the recipe is a list of slots, each a mushroom kind and a state: 0 still wanted, 1 in the basket, 3 in the air on its way to the cauldron, 2 in the cauldron. nothing is ever taken back out: picking the wrong mushroom poisons her, which slows her, grounds her broom and sets the mushrooms dancing faster (see `dance` in effects.lua).

the colour each family is mostly made of: redcaps, bluecaps, goldcups, moonpuffs, duskbells, mosshoods, morels

**potion.lua:3**

as many mushrooms as the level wants, no two the same and no more than two of a family. one family, picked at random, is left out of every recipe, so that there is always something that is plainly not wanted.

**potion.lua:18**

words over her head. with `drifts`, they are let go where she said them and waft away on the breeze like smoke, letter by letter; otherwise they stay over her as she goes.

**potion.lua:23**

the first slot in a state (or in any, given nil), of one kind or of any

**potion.lua:35**

while the mushrooms are shape-shifting she cannot pick a right one: it is eaten and poisons her like any other. but it was the only one of its kind, so some mushroom the recipe does not want turns into one, somewhere in the forest. (if there is none left to turn, she has it after all.)

**potion.lua:48**

a good one goes off in gold

**potion.lua:52**

a bad one poisons her: it bursts in a sick green cloud and jolts the view. it costs her the time the poison lasts and nothing else; what she has gathered is safe. another within the eleven seconds it stays in her is a bigger dose, with no ceiling, and starts the eleven seconds again; left alone that long she is clean, and the next is a first dose

**potion.lua:65**

at the cauldron the basket empties: each mushroom flies from her pocket to the pot, one after another. anywhere over the pot will do, in the air as well as on the ground, so that she cannot jump or fly past it by mistake: the broom covers 3.2 pixels a frame, and the pot is 24 across. true once every mushroom of the recipe has landed in it.

## title.lua

**title.lua:1**

title.lua : the title screen. it is made of pieces, each with a function of its own that draw_title calls in turn, back to front. take a piece out, or put one in, and the rest still stand.

the scene is the game's own hut, walking for ever after a place that moves steadily to the right, with the view following; so the swamp scrolls past as it walks. `witch` on the title is only that place.

**title.lua:4**

where it would be if it had been walking all along

**title.lua:8**

the family of mushrooms shown along the bottom this time

**title.lua:9**

two seconds of walking before it is ever seen, so that it opens in its stride and not shuffling into it

**title.lua:15**

o opens the cabinet of potions brewed, and shuts it

**title.lua:18**

the hut as a black shape against the night, with only what glows let through: the yellow and orange of its windows and lantern, and what is bone white

**title.lua:27**

the ground it walks on, which is also what the words below are on

**title.lua:31**

a taste of the game along the bottom: mushrooms as they are in the forest, in clusters of three that the walk scrolls past, under a warning. each is a black shape with only its markings let through, which is where the forms of a family differ. three clusters in four are of the one family picked for this visit to the title, running through its four forms; the fourth is of another.

**title.lua:35**

the colour most of this family is made of

**title.lua:38**

they dance as they do in the forest

**title.lua:44**

the warning, in red with a black edge so that it reads over the hut's legs and over the sky alike

**title.lua:60**

the name, in letters twice the size with a purple shadow; a witch's hat on its first letter and a mushroom growing from its second, for the two things it is named after; and under it what there is to do pico-8's own w, three pixels wide, doubled reads as a u: the logo's w is drawn by hand, eight wide and ten tall like the doubled letters

**title.lua:79**

what the buttons do, with the buttons as pico-8 draws them (139 and 145 are left and right, 142 is o, 151 is x, 148 is up) and a broom for the word; then the level, and the invitation to play

**title.lua:82**

the level, chosen with up and down, and beside it the time to beat or, turn about, her own best

**title.lua:86**

flashing, like "insert coin"

## victory.lua

**victory.lua:1**

victory.lua : the potion brewed, and the sequence that shows it off. test carts that have no need of it include tests/stub_victory.lua in its place, which saves them its tokens.

what a recipe brews is settled by what went into it. its colour is the mushrooms' colours mixed as paints mix, round a wheel of hues: each family has its hue (the moonpuffs, white, have none), and the potion is the hue between them, so red and blue brew purple, blue and gold green, red and gold amber. its glints are the colour across the wheel from it, and its bubbles are the mushrooms' own colours.

**victory.lua:18**

moonpuffs alone, or hues that cancel out: moonlight

**victory.lua:25**

the victory, by mode_frames: the pot boils over in the potion's colour for boil_frames, then goes up in a burst and the bottle rises out of it to the middle of the screen, and then the words come

**victory.lua:40**

the potion, its cork's top middle at x,y. what went into it settles its colour (potion), the shape of its bottle (one of five: half the body's width, half its height, the neck's length) and a strangeness in it: the bottle walking on little hen's legs, an eye inside that looks about and blinks, or a mushroom of the recipe floating in it. how fast it was brewed settles its mood: under par it is lively, full to the shoulder, bobbing, its bubbles quick; over, it is drowsy, half full, leaning, its bubbles slow.

**victory.lua:42**

`size` shrinks it, for the cabinet. what went in also settles how thick it is: thin, its bubbles race and its swirls turn quickly; thick, they crawl. a lively potion froths at the top.

**victory.lua:52**

legs, stepping in place

**victory.lua:58**

the glass, white edged, and the liquid in its lower part

**victory.lua:68**

and through it two slow swirls, in the colours of the first and the last mushrooms that went in

**victory.lua:78**

bubbles rising, in the colours of the mushrooms that went in

**victory.lua:95**

`pot_x` is where the pot is on the screen

**victory.lua:98**

the bottle, drawn blue and shown in the potion's colour, rising from the pot to the middle of the screen at twice its size

**victory.lua:102**

and a ring of glints going round it

**victory.lua:112**

green when it beat the level's par

**victory.lua:126**

the cabinet: a slot for each of the nine potions there are to be found, one for each colour, and in it, once it has been brewed, the last one of that colour, as it was: its bottle, strangeness and mood, and the first and last mushrooms that went in. cartdata 20+slot keeps it, as 1 + its kinds' sum mod 20 + 20 if it was lively + 40 times the first mushroom's family + 280 times the last's; 0 until it is found.

**victory.lua:145**

a shelf for each row

## witch.lua

**witch.lua:1**

witch.lua : the player. x is her middle and y her feet, in pixels.

the ground is solid all the way down, so a single point at her feet is enough to stop her at a step; branches never block, they only catch her when she comes down onto them from above.

**witch.lua:6**

poison counts down from poison_full; dose is how many wrong mushrooms deep she is

**witch.lua:13**

the poison is in her for eleven seconds, and another wrong mushroom in that time is a bigger dose; but what it does to her trails off and is gone in the last quarter of it. trip is how strongly she feels it, from 1 down to 0.

**witch.lua:14**

it slows her, a little at one dose and to a third at eight

**witch.lua:15**

and at nine doses she has had too much: she sits down where she is, and can not walk, jump, fly or pick for five seconds

**witch.lua:16**

from six doses, for as long as she feels it, she cannot tell one mushroom from another (draw_mushrooms, pick_mushroom); but once she has sat out nine, her head has cleared enough to tell them again

**witch.lua:17**

and how unsteady the world about her is (unsettled, in forest.lua): a little from three doses, wholly when she is confused

**witch.lua:19**

down: a cackle, for the joy of it

**witch.lua:24**

up: the broom. it carries her a screen's width the way she faces, skimming the ground, and then has to rest.

**witch.lua:27**

it flies level, at the height she was at when she called it

**witch.lua:32**

poisoned, she flies drunk: the broom goes no faster than she walks unpoisoned, and wobbles up and down over the ground, more with the dose, before it sets her down. it keeps the way she was facing and still clears what is ahead.

**witch.lua:35**

two smooth swells in a flight, with no corner at the bottom

**witch.lua:38**

it lifts only for ground that is in its way, just enough to skim it, and does not come down again until the flight is over. it looks two tiles and more ahead, and she is eased towards the height it wants, so that she swoops over a step and does not jump.

**witch.lua:50**

to a stop: left to itself a leftward speed shrinks to the smallest number below zero and stays there, and she creeps for ever

**witch.lua:63**

a jump pressed just before landing, or just after walking off an edge, still counts

**witch.lua:71**

letting go early makes a short hop

**witch.lua:91**

frame 0 stands, 1..4 walk, 5 rises and 6 falls

**witch.lua:97**

on the broom she sits as she falls, and the broom is drawn under her: a brown stick with a yellow brush at its tail

**witch.lua:105**

while she feels a third dose or more her face is green, and her hat and dress and their shadow pulse through the bright colours, out of step

**witch.lua:110**

sat down, she has a picture of her own

**witch.lua:114**

and a ring of little mushrooms goes round her head, one of each family, each changing from form to form of its family as it goes: the confusion has gone to her head
