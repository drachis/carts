-- test_title.lua : the hut on the title and coming from it into the
-- forest, and its lantern, one case at a time. (split from test_turns.lua
-- and test_hut.lua when those carts passed 8192 tokens.)

-- stands the hut beside the witch, as it is when it has caught her up
local function hut_beside_her()
 arena()
 hut.x=witch.x-hut_offset
 hut.body_x=hut.x
 for foot in all(hut.feet) do foot.x=clear_of_mushrooms(hut.x+foot.hip*4) end
end

cases={
 {
  name="on the title the hut walks, one foot out ahead and then the other past it (logged as title_legs lines)",
  buttons={},frames=300,
  setup=function()
   mode="title"
   reset_title()
   title_landings,passed_by,was_up=0,0,{}
  end,
  each=function()
   local a,b=hut.feet[1],hut.feet[2]
   printh("title_legs 0 "..witch.x.." "..hut.x.." "..hut.body_x.." "
    ..hut.turn.." "..a.x.." "..a.step.." "..b.x.." "..b.step)
   for number,foot in ipairs(hut.feet) do
    -- each landing, and whether it came down ahead of the other foot
    if was_up[number] and foot.step==0 then
     title_landings+=1
     if foot.x>hut.feet[3-number].x then passed_by+=1 end
    end
    was_up[number]=foot.step>0
   end
  end,
  check=function()
   dump_screen("title")
   -- and it keeps its place on the screen as it walks, left of the middle
   local place=hut.body_x-witch.x+title_view
   return title_landings>4 and passed_by==title_landings and place>20 and place<60,
    passed_by.." of "..title_landings.." steps came down past the other foot; its middle at "..place
  end,
 },
 {
  name="from the title the hut is where it was on the screen, and the ground ripples out from her into its shape",
  buttons={},frames=100,every_frame=true,
  setup=function()
   level,unlocked=5,5
   reset_title()
   on_title=hut.body_x-(witch.x-title_view)
   start_run("title")
   in_forest=hut.body_x-(witch.x-64)
   -- somewhere near her that is not level with the clearing
   uneven=nil
   for x=witch.x-120,witch.x+120,8 do
    if ground_top(x)!=clearing_row*8 then uneven=x end
   end
   level_at_first=uneven and unsettled(uneven)+ground_top(uneven)
  end,
  each=function()
   if intro==25 then dump_screen("ripple_in") end
  end,
  check=function()
   -- and it stops beside her: it does not stride off or turn about
   local now=hut.body_x-(witch.x-64)
   return abs(on_title-in_forest)<0.01 and abs(now-(64-hut_offset))<hut_lazy+4
    and hut.facing==1 and uneven
    and level_at_first==clearing_row*8 and unsettled(uneven)==0,
    "the hut at "..on_title.." on the title, "..in_forest
    .." in the forest and "..now.." when it had stopped; ground at "..tostr(uneven).." began at height "
    ..tostr(level_at_first).." and is now "..tostr(uneven and unsettled(uneven))
    .." out of place"
  end,
 },
 {
  name="the hut's lantern trails behind it at a run",
  buttons={1,2},frames=60,
  setup=hut_beside_her,
  check=function()
   return hut.sway<-3 and hut.sway>-14,"hanging "..hut.sway.." pixels off plumb"
  end,
 },
 {
  name="the lantern swings past plumb and settles when the hut stands",
  buttons={},frames=240,
  setup=function()
   hut_beside_her()
   hut.sway,furthest=-8,-8
  end,
  each=function()
   furthest=max(furthest,hut.sway)
  end,
  check=function()
   return furthest>1 and abs(hut.sway)<0.5,
    "swung to "..furthest.." the other side, and came to rest at "..hut.sway
  end,
 },
}
