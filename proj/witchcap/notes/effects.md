# effects.lua notes

Notes on effects.lua, one per heading: the quoted code, short facts, and a **Keep:** line where a change must respect something. Format and upkeep: ../CODE_NOTES.md.

**effects.lua:1** `function reset_effects()`

Sparks (pixel, velocity, life), view shake, the mushrooms' dance beat, the trip aura, and flights (recipe slots flying to the pot). A flight's frame counts up from below 0, so several leave in turn, and it lands at flight_frames.

**effects.lua:5** `function burst(x,y,sets,tint)`

`sets` is a string of count,colour,speed triples, so a multi-colour burst is one call. Colour -1 means `tint`.
Keep: the string form; it replaced several calls to save tokens.

**effects.lua:18** `function pot_mouth()`

The cauldron's mouth in world pixels: where bursts and flights aim.

**effects.lua:24** `dance+=dance_pace+(dance_poisoned-dance_pace)*witch.trip`

Dance tempo: 2 beats/s, 6 while poisoned. Faster beats make mushrooms harder to tell apart.
Keep: no faster with more doses; above this it stops reading as a dance.

**effects.lua:25** `aura+=((witch.poison>0 and max(witch.trip*min(witch.dose,9),`

Ripple strength, 0-9: trip x dose, eased. Floors at a faint 0.6 while any poison remains.
Keep: eased, so another mistake deepens the ripples instead of restarting them (user request). Ripples continue faintly until the 11s poison clears.

**effects.lua:52** `local share=flight.frame/flight_frames`

A delivered mushroom arcs from her pocket to the pot.

**effects.lua:60** `trip_wheel=split"2,5,0,8,3,15,6,13,4,14,9,11,12,7,10"`

The trip recolours, never moves pixels: rings spread from the witch and shift colours round this wheel, which turns over time. Index = colour, value = what it becomes. Three cycles keep brightness, so outlines survive: darks (0,1,2,5,3), mids (4,8,13,12,11,9), pales (6,7,10,15,14).
Keep: the status bar is drawn after the trip, so the recipe stays readable.

**effects.lua:63** `function turn_colours(steps)`

Sets the draw palette to `steps` steps round trip_wheel.

**effects.lua:71** `function draw_trip()`

Ripples like rings on water: up to 4 at once, a quarter-spread apart, born at the witch, thinning outward, then gone. More aura means more rings, thicker and wider: 3x her size at dose 1, 5x at 9.
Keep: rings only spread outward and fade, never shrink back (user request). Never screen-wide; a circle wider than the screen shows as a flat band (an old horizontal-banding bug). The trip never shakes the view.

**effects.lua:73** `poke(0x5f54,0x60)`

Uses the screen as the sprite sheet (0x5f54), so each ring row is copied onto itself through a shifted palette: two spans per row (left and right of the hollow), or one where the row misses the hole.

**effects.lua:77** `local strength=mid(aura-ring*2.25,1)`

Each further ring appears about 2.25 aura later.

**effects.lua:79** `local spread=(t()/1.5+ring/4)%1`

The ring's progress through its spread, 0-1.

**effects.lua:82** `turn_colours(t()%15*4+ring*2+1)`

15s is a whole number of turns of the wheel, so the cycle has no jump.

**effects.lua:85** `local half=sqrt(outer*outer-across)\1`

Whole pixels, so each row copies exactly onto itself.

**effects.lua:97** `function silhouette()`

Maps colours 1-15 to black except 7, 9, 10: everything becomes a silhouette with only white, orange and yellow (windows, lantern, flame) showing. Used for the title hut and the world after a brew.
Keep: the hut's roof avoids 9 and 10 so it stays black in silhouette.
