-- test_potions.lua : potions drawn to look at (potions.png). along the
-- top, the five shapes, lively, each from a different pair of mushrooms
-- (red and blue, blue and gold, red and gold, moss and violet, which
-- meet at blue, and moon
-- alone); along the bottom, drowsy, the four strangenesses. prints the
-- colour each pair brews, which must be what paints would make.

function _draw() end

-- the save, in memory: this cart must not write the player's
local saved={}
function dget(slot) return saved[slot] or 0 end
function dset(slot,value) saved[slot]=value end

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
  potion_kinds,potion_quick=shape,true
  draw_potion(12+shape*26,4,1)
 end
 recipe={{kind=1},{kind=9}}
 settle_potion()
 for odd=0,3 do
  potion_kinds,potion_quick=split"1,5,9,8"[odd+1],false
  draw_potion(16+odd*32,66,1)
 end
 if frame==30 then dump_screen("potions") end
 -- then the cabinet, with some found: every kind of the first colour,
 -- lively, and a few of the second, kept the way a brew keeps them
 if frame==31 then
  for kind=0,9 do
   potion_slot,potion_kinds,potion_quick=1,kind,true
   keep_potion()
  end
  for kind=2,6,2 do
   potion_slot,potion_kinds,potion_quick=2,kind,false
   keep_potion()
  end
  cabinet_row,cabinet_y,cabinet_door,cabinet_page,cabinet_next=0,0,0,2,2
  -- every potion level 1 can brew, found: level 1 has its star and
  -- level 2, which can brew more, does not
  for slot=1,9 do dset(30+slot,bor(dget(30+slot),%(0x27fe+slot*2))) end
  count_stars()
  printh((level_stars[1] and not level_stars[2] and "pass: " or "error: ")
   .."with level 1's potions all found, level 1's star "..tostr(level_stars[1])
   ..", level 2's "..tostr(level_stars[2]))
 end
 if frame>31 then draw_cabinet() end
 if frame==60 then
  dump_screen("cabinet")
  -- and turning to level 3: shut, half way along to the next cabinet
  cabinet_next,cabinet_door=3,2.03
 end
 if frame==61 then
  dump_screen("cabinet_slide")
  printh("ok potions")
  extcmd("shutdown")
 end
end
