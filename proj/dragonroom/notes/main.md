# main.lua

**main.lua:1** `function start_play()`
Every run starts the dragon at the plane's centre facing three quarters to the camera; the press held at the start (a menu's "restart") is held back (`menu_held`) until it is let go, so it does not act in the game.

**main.lua:19** `function _init()`
The game is one fire dragon, as the user asked ("cut to just a fire dragon"): `breath` is the fire row, there is no picker, and the pause menu only restarts. The colour picker, its five colours and the palette swap were cut.

**main.lua:26** `function impact(amount)`
An impact freezes the game for `impact_stop` frames per unit of strength (at most `impact_max`) and shakes the view side to side by `impact_shake` pixels, decaying by `shake_decay` a frame. The shake reads the clock, in drawing only. Side to side because shaking up and down shows the void under the plane (pico8-facts).
**Keep:** the user asked for physicality "like a car crashing into things".

**main.lua:31** `function _update()`
The title (`title`, set by `_init` only, cleared by any `start_play`): the scene idles with the dragon turning slowly and no soldiers drawn, the name and a blinking "press O or X to start" over it, so the game can be left idle; the press only starts (start_play holds it back). The user asked for this. Restart from the menu goes straight into play.
