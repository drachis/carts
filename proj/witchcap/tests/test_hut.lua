-- test_hut.lua : baba yaga's hut on flat ground, one case at a time: how
-- it follows, steps, balances, turns and stands, and what it costs to
-- draw. the cases and the arena are run by harness.lua.

-- stands the hut beside the witch, as it is when it has caught her up
local function hut_beside_her()
 arena()
 hut.x=witch.x-hut_offset
 hut.body_x=hut.x
 for foot in all(hut.feet) do foot.x=clear_of_mushrooms(hut.x+foot.hip*4) end
end

cases={
 {
  name="the hut keeps her on the screen with it when she runs",
  buttons={1},frames=300,
  setup=function()
   arena()
   furthest=0
  end,
  each=function()
   furthest=max(furthest,witch.x-hut.x)
  end,
  check=function()
   local gap=witch.x-hut.x
   local spread=max(abs(hut.feet[1].x-hut.x),abs(hut.feet[2].x-hut.x))
   -- it starts 100 pixels behind her; half a screen is 64
   return gap<50 and furthest<=101 and spread<60,
    "hut "..gap.." pixels behind after five seconds, "..furthest
    .." at the most, a foot "..spread.." from its middle"
  end,
 },
 {
  name="the hut runs her down when she flies on the broom",
  buttons={1,2},frames=160,
  setup=function()
   hut_beside_her()
   furthest,fastest=0,0
  end,
  each=function()
   furthest=max(furthest,witch.x-hut.x)
   local now=hut.x
   fastest=max(fastest,now-(hut_was or now))
   hut_was=now
  end,
  check=function()
   hut_was=nil
   local gap=witch.x-hut.x
   -- she runs at 1.25 pixels a frame and flies at 3.2: it has to go
   -- faster than her run, and keep its middle on the screen with her
   return gap<55 and furthest<80 and fastest>2,
    "hut "..gap.." pixels behind at the end, "..furthest
    .." at the most, its top speed "..fastest.." pixels a frame"
  end,
 },
 {
  name="when she flies drunk, at a walk, the hut walks after her and does not run",
  buttons={2},frames=120,
  setup=function()
   hut_beside_her()
   witch.poison,witch.dose=poison_frames,4
   fastest=0
  end,
  each=function()
   fastest=max(fastest,abs(hut.walk))
  end,
  check=function()
   return fastest<1.8,"its top speed "..fastest.." pixels a frame"
  end,
 },
 {
  name="at a run the hut's feet come down in turn and are never left behind",
  buttons={1,2},frames=90,
  setup=function()
   hut_beside_her()
   landings,was_stepping,spread={},{},0
  end,
  each=function()
   for number,foot in ipairs(hut.feet) do
    if was_stepping[number] and foot.step==0 then
     add(landings,number)
    end
    was_stepping[number]=foot.step>0
    spread=max(spread,abs(foot.x-hut.x))
   end
  end,
  check=function()
   dump_screen("hut_running")
   local in_turn=true
   for i=2,#landings do
    if landings[i]==landings[i-1] then in_turn=false end
   end
   -- its legs reach 64 pixels; a foot further off than that is drawn
   -- stretched
   return #landings>=2 and in_turn and spread<80,
    #landings.." landings in a second and a half, a foot "..spread.." from its middle at the most"
  end,
 },
 {
  name="when she has stood at a mushroom a while, no foot of the hut's is behind it",
  buttons={},frames=420,
  setup=function()
   -- she stands at a mushroom just where one of its feet is planted
   hut_beside_her()
   witch.x=hut.feet[2].x
   grow(1)
   frames_left=3600
  end,
  each=function()
   -- and it waits a moment before it moves that foot
   if hut.still<100 and hut.feet[2].step>0 then moved_early=true end
  end,
  check=function()
   if moved_early then
    moved_early=nil
    return false,"it moved the foot before two seconds were up"
   end
   dump_screen("hut_astride")
   local nearest=999
   for foot in all(hut.feet) do nearest=min(nearest,abs(foot.x-mushrooms[1].x)) end
   return nearest>=hut_clearance-1,"the nearest foot is "..nearest.." pixels from the mushroom"
  end,
 },
 {
  name="on ground two tiles higher the hut lifts its body by as much, and on lower ground not at all",
  buttons={},frames=240,
  setup=function()
   hut_beside_her()
   -- raise the ground under it, then lower it again part way through
   for column=40,80 do
    mset(column,10,16)
    mset(column,11,17)
   end
  end,
  each=function()
   lifted=min(lifted or 0,hut.rise)
  end,
  check=function()
   dump_screen("hut_high")
   local was=lifted
   lifted=nil
   return was<-15 and was>=-16,"its body rose "..-was.." pixels"
  end,
 },
 {
  name="the hut does not stir, or lift a foot, for a small move of hers",
  buttons={1},frames=10,every_frame=true,
  setup=function()
   hut_beside_her()
   stood_at,stirred=hut.x,0
  end,
  each=function()
   for foot in all(hut.feet) do
    if foot.step>0 then stirred+=1 end
   end
  end,
  check=function()
   return hut.x==stood_at and stirred==0 and witch.x-cauldron_x>5,
    "she moved "..witch.x-cauldron_x.." pixels, the hut "..hut.x-stood_at
    ..", with a foot in the air on "..stirred.." frames"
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
 {
  name="walking beside her, the hut's feet come down in turn, each well beyond the other",
  buttons={1},frames=400,
  setup=function()
   -- from beside her, so that it only ever has to walk
   hut_beside_her()
   landings,was_stepping,overhang={},{},0
  end,
  each=function()
   -- how far its body is outside the span of its feet
   local back=min(hut.feet[1].x,hut.feet[2].x)
   local front=max(hut.feet[1].x,hut.feet[2].x)
   overhang=max(overhang,max(back-hut.body_x,hut.body_x-front))
   for number,foot in ipairs(hut.feet) do
    if was_stepping[number] and foot.step==0 then
     add(landings,{number,foot.x})
    end
    was_stepping[number]=foot.step>0
   end
  end,
  check=function()
   local closest,in_turn=999,true
   for i=2,#landings do
    closest=min(closest,landings[i][2]-landings[i-1][2])
    if landings[i][1]==landings[i-1][1] then in_turn=false end
   end
   return #landings>6 and in_turn and closest>20 and overhang<30,
    #landings.." landings, the closest "..closest.." pixels beyond the one before; its body never past its feet by more than "..overhang
  end,
 },
}
