# sheep.lua

**sheep.lua:1** `function reset_sheep()`
A flock of `sheep_count` grazing in a pasture at (`sheep_x`, `sheep_z`), after wyrmfire where eating heals; the user asked for "things to heal from".

**sheep.lua:6** `function update_sheep(dragon)`
Grazing they drift at `sheep_graze`; within `sheep_fear` of the dragon they bolt straight away at `sheep_run`. Whenever the jaws are open (breathing, or falling in a pounce) and the mouth is within `sheep_bite` of one, it is eaten: `sheep_heal` health, and a new sheep is back in the pasture.

**sheep.lua:24** `for sheep in all(flock) do`
Sprites 78 and 79, 8x8, flipped to face their way.
