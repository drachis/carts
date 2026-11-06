function set_colour(number)
 colour_number=(number-1)%#dragon_colours+1
 colours=dragon_colours[colour_number]
 breath=breaths[colours.breath]
end

function start_pick()
 mode,showing,menu_held=nil,0,btn()
 start_play("pick")
end

function start_play(next_mode)
 dragon=new_dragon(plane_size/2,plane_size/2,0.875)
 new_view(dragon)
 reset_breath()
 block_at={}
 reset_blocks()
 srand(0)
 reset_swarm()
 shock=nil
 hitstop,shake=0,0
 mode,menu_held=next_mode or "play",btn()
end

function next_input()
 menu_held&=btn()
 return btn()&~menu_held
end

function update_pick()
 menu_held&=btn()
 local fresh=btnp()&~menu_held
 for side=0,1 do
  if fresh&1<<side>0 then
   set_colour(colour_number+side*2-1)
   reset_breath()
   showing,dragon.wings_held=wing_show,wing_show
  end
 end
 if fresh&48>0 then
  start_play()
  return
 end
 dragon.heading+=0.003
 showing=max(showing-1,0)
 update_dragon(dragon,showing>0 and showing<wing_show-5 and 16 or 0)
end

function _init()
 set_colour(1)
 menuitem(1,"change colour",start_pick)
 menuitem(2,"restart",function() start_play() end)
 start_pick()
end

function impact(amount)
 hitstop=max(hitstop,min(flr(amount*impact_stop),impact_max))
 shake=max(shake,amount*impact_shake)
end

function _update()
 shake*=shake_decay
 if hitstop>0 then
  hitstop-=1
  return
 end
 if mode=="pick" then
  update_pick()
 else
  update_dragon(dragon,next_input())
 end
 update_breath(dragon,breath)
 update_blocks(dragon)
 if mode!="pick" then update_swarm(dragon) end
 update_shock()
 if dragon.hp<=0 then
  fallen=(fallen or fall_banner)-1
  if fallen<=0 then
   fallen=nil
   start_play()
  end
 end
 update_view(dragon)
end

function _draw()
 cls(1)
 shake_x=sin(t()*9)*shake
 draw_plane()
 draw_marks()
 if shock then
  local x,y=project(shock.x,0,shock.z)
  local across=shock.r*pixels_per_metre
  local down=across*depth_squash
  if shock.r>slam_radius*0.6 then fillp(0x5a5a.8) end
  oval(x-across,y-down,x+across,y+down,7)
  oval(x-across+1,y-down+1,x+across-1,y+down-1,6)
  fillp()
 end
 items={}
 add_dragon(dragon)
 add_blocks()
 if mode!="pick" then add_soldiers() end
 draw_puffs(false)
 draw_items(colours)
 draw_puffs(true)
 if mode=="pick" then
  rectfill(0,103,127,127,0)
  circfill(8,112,4,colours.main)
  circ(8,112,4,colours.light)
  print("⬅️ "..colours.name.." dragon ➡️",17,106,7)
  print("breath: "..breath.name,17,114,6)
  print("🅾️ begin",94,121,10)
  print("pick your dragon",33,2,7)
 else
  rectfill(0,0,127,14,0)
  print(breath.name.."  "..flr(dragon.throttle*100).."%",1,1,7)
  rect(86,2,127,6,5)
  rectfill(87,3,87+39*dragon.heat,5,dragon.overheat>0 and dragon.age%4<2 and 7 or dragon.heat>vent_at and 8 or 9)
  rect(86,9,127,13,5)
  rectfill(87,10,87+39*dragon.hp/dragon_hp,12,11)
  if dragon.hp<=0 then print("\#0the horde wins",36,60,8) end
  rectfill(0,120,127,127,0)
  print("⬆️⬇️ throttle 🅾️ fire ❎ leap",6,121,6)
 end
end
