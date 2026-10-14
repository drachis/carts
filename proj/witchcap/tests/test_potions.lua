-- test_potions.lua : every bottle and every strangeness drawn at once, to
-- look at (potions.png): the five shapes along the top, lively; along the
-- bottom, drowsy, the plain one, the hen's legs, the eye and the mushroom.

function _draw() end

function _update60()
 run_frame(gallery)
end

local frame=0
function gallery()
 frame+=1
 if frame==1 then
  start_run()
  recipe={{kind=17,state=2}}
 end
 cls(1)
 potion=3
 for shape=0,4 do
  potion_kinds,potion_quick=shape*4,true
  draw_potion(12+shape*26,4)
 end
 for odd=0,3 do
  potion_kinds,potion_quick=odd*5,false
  draw_potion(16+odd*32,66)
 end
 if frame==30 then
  dump_screen("potions")
  printh("ok potions")
  extcmd("shutdown")
 end
end
