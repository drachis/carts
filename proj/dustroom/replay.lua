function start_room(next_mode)
 hero=new_hero(spawn_x,spawn_y)
 view=new_camera(hero)
 reset_filth()
 mode,frame,menu_held=next_mode or "play",0,btn()
 if mode=="play" then recording={held=menu_held} end
 hero.held=recording.held
end

function next_input()
 frame+=1
 menu_held&=btn()
 if mode=="replay" then
  if frame>#recording or btn()&~menu_held>0 then start_room() return btn() end
  return recording[frame]
 end
 local input=btn()
 if #recording<replay_max then add(recording,input) end
 return input
end

function setup_menu()
 menuitem(1,"replay run",function() start_room("replay") end)
 menuitem(2,"restart room",function() start_room() end)
end
