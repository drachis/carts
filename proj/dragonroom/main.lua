function start_play()
 dragon=new_dragon(plane_size/2,plane_size/2,0.875)
 new_view(dragon)
 reset_breath()
 block_at={}
 reset_blocks()
 srand(0)
 reset_swarm()
 reset_sheep()
 shock=nil
 hitstop,shake,menu_held,title=0,0,btn()
end

function next_input()
 menu_held&=btn()
 return btn()&~menu_held
end

function _init()
 breath=breaths.fire
 menuitem(1,"restart",start_play)
 start_play()
 title=true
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
 if title then
  dragon.heading+=0.002
  update_dragon(dragon,0)
  if btnp()&48>0 then start_play() end
  return
 end
 update_dragon(dragon,next_input())
 update_breath(dragon,breath)
 update_blocks(dragon)
 update_swarm(dragon)
 update_sheep(dragon)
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
 if not title then add_soldiers() end
 add_sheep()
 draw_puffs(false)
 draw_items()
 draw_puffs(true)
 if title then
  print("\^w\^tdragonroom",25,21,2)
  print("\^w\^tdragonroom",24,20,8)
  if t()%1<0.6 then print("\#0press 🅾️ or ❎ to start",19,108,7) end
  return
 end
 rectfill(0,0,127,14,0)
 print("throttle "..flr(dragon.throttle*100).."%",1,1,7)
 rect(86,2,127,6,5)
 rectfill(87,3,87+39*dragon.heat,5,dragon.overheat>0 and dragon.age%4<2 and 7 or dragon.heat>vent_at and 8 or 9)
 rect(86,9,127,13,5)
 rectfill(87,10,87+39*dragon.hp/dragon_hp,12,11)
 if dragon.hp<=0 then print("\#0the horde wins",36,60,8) end
 rectfill(0,120,127,127,0)
 print("⬆️⬇️ throttle 🅾️ fire ❎ leap",6,121,6)
end
