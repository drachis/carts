-- test_potions.lua : potions drawn to look at (potions.png). along the
-- top, the five shapes, lively, each from a different pair of mushrooms
-- (red and blue, blue and gold, red and gold, moss and violet, which
-- meet at blue, and moon
-- alone); along the bottom, drowsy, the four strangenesses. prints the
-- colour each pair brews, which must be what paints would make.

function _draw() end

function _update60()
 run_frame(gallery)
end

-- pairs of kinds (the first form of a family is kind family*4+1) and the
-- colour each should brew
local pairs_of=split("1,5,2|5,9,11|1,9,9|21,17,12|13,13,7","|")
local frame=0
function gallery()
 frame+=1
 if frame==1 then start_run() end
 cls(1)
 for shape=0,4 do
  local kinds=split(pairs_of[shape+1])
  recipe={{kind=kinds[1]},{kind=kinds[2]}}
  settle_potion()
  if frame==1 then
   printh((potion_colour==kinds[3] and "pass: " or "error: ").."kinds "..kinds[1]
    .." and "..kinds[2].." brew colour "..potion_colour..", wanted "..kinds[3])
  end
  potion_kinds,potion_quick=shape*4,true
  draw_potion(12+shape*26,4)
 end
 recipe={{kind=1},{kind=9}}
 settle_potion()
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
