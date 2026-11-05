# body.lua

**body.lua:1** `function add_item(x,y,z,draw)`
Everything of the dragon goes into `items`, each with a depth and a function that draws it; insertion keeps them sorted, farthest first. Only the dragon's parts go here (some 30); breath is drawn in two layers instead (`draw_puffs`) because sorting 160 puffs in cost more than the frame.

**body.lua:21** `function draw_limb(x0,y0,x1,y1,from_radius,to_radius,shine)`
A solid limb: a row of circles shrinking from one radius to the other, a step every 2 px, dark then a pixel smaller in the main colour, and with `shine` a stripe of the light colour along its top. Solid rather than a stretched sprite, which shimmers when it rotates (pico8-facts, Drawing).

**body.lua:37** `function add_chain(points)`
Neck, torso and tail are tubes between consecutive points (x,y,z,radius), each sorted by its middle, with a spike on the back at each joint. They replaced a sphere a node, which read as beads.

**body.lua:67** `function add_wing(dragon,side)`
A wing is a fan of lines in the belly colour from the shoulder to every pixel along the edge wrist, tips, body; then the bones in the dark colour. The flap moves the points up and down in proportion to how far out they are.

**body.lua:98** `function add_head(dragon)`
Head, snout and jaw are spheres; the jaw drops as `dragon.jaw` opens for breath. Horns are items of their own so they go behind the head when it faces the camera. An eye is drawn only on the side nearer the camera.

**body.lua:124** `function draw_items(colours)`
The dragon is drawn in red's ramp (2, 8, 14, 9) and the draw palette swaps it for the chosen colour: the engine's own way to recolour pixel art, and it will recolour sprite parts drawn later too.
**Keep:** 10 (eyes), 0, 4 and 15 are not swapped.
