function sfx() end
music=sfx

local n,held,case,case_start=0,0,0,0
local game_update,game_draw=_update,_draw
function btn() return held end
btnp=btn

function _draw() end

local cases={
 {"fire",150,true},{"lightning",150,true},{"poison",60},{"frost",60},{"acid",150},
}

local function start_case()
 case+=1
 local wanted=cases[case]
 if not wanted then
  return true
 end
 for number,row in ipairs(dragon_colours) do
  if row.breath==wanted[1] then set_colour(number) end
 end
 held=0
 start_play()
 dragon=new_dragon(building.x-6,building.z+5,0.125)
 view=new_view(dragon)
 case_start=n
end

local function finish_case()
 local wanted=cases[case]
 local lost=building.max_hp-max(building.hp,0)
 printh("measure "..wanted[1]..": "..flr(lost).." of "..building.max_hp.." hp in "..wanted[2].." frames, "
  ..(building.burning and "burning" or "not burning")..(building.hp<=0 and ", fallen" or ""))
 if breath.harms>0 and lost<=0 then printh("error: "..wanted[1].." did not harm the building") end
 if breath.harms==0 and lost>0 then printh("error: "..wanted[1].." harmed the building") end
 if (breath.ignites>0)!=building.burning then printh("error: "..wanted[1].." burning is "..tostr(building.burning)) end
end

function building_frame()
 n+=1
 local t=n-case_start
 held=t<120 and 16 or 0
 game_update()
 game_draw()
 if case==1 then
  if t==20 then dump_screen("building_lit") end
  if t==100 then dump_screen("building_burning") end
 end
 if t==cases[case][2] then
  finish_case()
  if case==1 then
   while building.hp>0 and n<9000 do
    n+=1
    update_building()
    update_breath(dragon,breath)
   end
   for frame=1,90 do update_building() update_breath(dragon,breath) end
   game_draw()
   dump_screen("building_ruin")
   printh("measure fire: burnt down by itself "..(n-case_start).." frames after the first breath")
   if building.hp>0 then printh("error: the fire never burnt the building down") end
  end
  if case==4 then
   building.burning=true
   held=16
   for frame=1,20 do game_update() end
   if building.burning then printh("error: frost did not put the fire out") end
  end
  if start_case() then walk_into() end
 end
end

function walk_into()
 set_colour(1)
 start_play()
 dragon=new_dragon(building.x-8,building.z,0)
 game_draw()
 dump_screen("building_standing")
 local deepest=0
 for frame=1,150 do
  held=2
  game_update()
  local u,v=to_building(dragon.x,dragon.z)
  deepest=max(deepest,min(building.width/2+building_pad-abs(u),building.depth/2+building_pad-abs(v)))
 end
 printh("measure walking into the building, the chest got "..deepest.."m inside its pad")
 if deepest>0.01 then printh("error: the dragon walked into the building") end
 printh("ok building")
 extcmd("shutdown")
end

function _update()
 if case==0 then start_case() end
 run_frame(building_frame)
end
