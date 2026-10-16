# attack.lua

X attacks (O is jump and dash, the user's split). After Dustforce's light and heavy attacks (its API has light_intent and heavy_intent); with no enemies yet, an attack's job is cleaning the filth in its reach.

**attack.lua:1** `function start_attack(hero,input,heavy)`
A swing (snd_light or snd_heavy as it starts): its frames, reach and height (light_* or heavy_* in data.lua), and its aim: up with up held, down with down held in the air (not on the ground), else to the side the hero faces.

**attack.lua:12** `function attack_box(hero)`
The swing's box, worked out from where the hero is each frame (the swing moves with it): reach out from the hero's edge in the aim's direction, height across it.

**attack.lua:21** `function update_attack(hero,input)`
A press of X starts a light swing at once (not on release, so a tap feels immediate). Holding X counts frames in hero.charge; letting go after heavy_hold or more frames starts a heavy swing (the light one has ended by then, as heavy_hold is longer than light_frames). While a swing lasts, clean_box (filth.lua) cleans every dirty face strip its box overlaps, every frame.
Keep: tests/test_moves.lua checks a light swing cleans the two pillar face tiles beside the hero and not those above and below, and a heavy one reaches the tile above.

**attack.lua:40** `function draw_attack(hero)`
The slash sprite in the middle of the box, for the first half of the swing only: 21 light, 32 (16x16) heavy, facing right; 22 and 34 face up (gen_cart.py turns the art a quarter, as PICO-8 can flip sprites but not turn them); down is up flipped, left is side flipped.
