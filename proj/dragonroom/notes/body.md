# body.lua

**body.lua:1** `function insert_sorted(list,thing,x,y,z)`
Things to draw go into `items` (the scene) or `parts` (the dragon's one-piece body), each with a depth; insertion keeps them sorted, farthest first. Breath is not sorted in: it is drawn in two layers (`draw_puffs`) because sorting 160 puffs in cost more than the frame.

**body.lua:12** `function add_part(x,y,z,outline,fill)`
A part of the body has an outline and a fill. Parts are gathered into a group (`add_group`); a group draws all its outlines, then all its fills, so it has one outline round its whole shape and no lines between its sections, like witchcap's hut legs. The user asked for this.

**body.lua:18** `function add_group(x,z)`
A group is one item in the scene, sorted at chest height at the given place. There are three: torso (chest to hips), tail (hips to tip) and neck with the head, so legs and wings can go between them: the tail passes behind a leg or behind the torso instead of through it (the user found the one-group body's z order messy and the tail clipping through).
**Keep:** groups and legs all sort at chest height, so they are ordered by nearness on the ground alone.

**body.lua:39** `function limb_pass(x0,y0,x1,y1,from_radius,to_radius,pass,fi`
One pass of a solid limb: a row of circles shrinking from one radius to the other, a step every 2 px, from `first` of the way along. Pass 0 is the dark outline, 1 the main colour a pixel smaller, 2 a light stripe along the top, 3 a band in the belly colour along the underside (the user asked for a line under the chin "for clarity and volume"; the jaw sphere carries the same band as `chin`). Solid rather than a stretched sprite, which shimmers when it rotates (pico8-facts, Drawing).

**body.lua:55** `function add_chain(points,joined)`
Neck, torso and tail are tubes between consecutive points (x,y,z,radius), each sorted by its middle, with a spike on the back at each joint drawn with the outline. They replaced a sphere a node, which read as beads. `joined` leaves the outline off the first part of the first tube, where the tail and neck grow out of the torso, so no line shows at the join.

**body.lua:70** `function add_leg(dragon,leg)`
A leg draws both bones' outlines and then both fills, so there is no line at the knee. It sorts at its foot, at chest height, so the comparison with the body is by nearness alone: legs on the camera's side are drawn over the body, the others under it.

**body.lua:89** `function add_wing(dragon,side)`
A wing is a fan of lines in the belly colour from the shoulder to every pixel along the edge wrist, tips, body; then the bones in the dark colour. The flap moves the points up and down in proportion to how far out they are. It sorts at the middle of its points, so a folded wing lies on top of the back.

**body.lua:124** `function add_head(dragon)`
Head, snout and jaw are spheres; the jaw drops as `dragon.jaw` opens for breath. Horns are parts with no outline, sorted with the head so they go behind it when it faces the camera. An eye is drawn only on the side nearer the camera.

**body.lua:148** `function draw_items(colours)`
Each item resets the palette; the dragon's items (not `plain`) are drawn in red's ramp (2, 8, 14, 9), which the draw palette swaps for the chosen colour: the engine's own way to recolour pixel art, and it will recolour sprite parts drawn later too.
**Keep:** 10 (eyes), 0, 4 and 15 are not swapped.

**body.lua:159** `function add_dragon(dragon)`
Torso sorts at the middle of chest and hips, tail at its fourth node, neck at its middle.
