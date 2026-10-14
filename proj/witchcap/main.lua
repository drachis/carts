cartdata("witchcap_1")

function _init()
 mode,mode_frames,unlocked="title",0,mid(1,dget(1),9)
 level=unlocked
 reset_title()
end

function start_run(from)
 make_forest(flr(rnd(9999)))
 local was=witch.x
 reset_witch()
 if from then
  local shift=witch.x-was+(from=="title" and title_view-64 or 0)
  hut.x+=shift
  hut.body_x+=shift
  for foot in all(hut.feet) do
   foot.x+=shift
   foot.to_x=(foot.to_x or 0)+shift
  end
  for puff in all(hut.smoke) do puff.x+=shift end
  hut.seen_x=witch.x
 else
  reset_hut()
 end
 intro=from=="title" and 0 or 999
 reset_effects()
 frames_left=level_seconds*60
 mode="play"
end

function play_music(pattern)
 if pattern!=playing_music then music(pattern,0,7) end
 playing_music=pattern
end

function axis(less,more)
 return (btnp(more) and 1 or 0)-(btnp(less) and 1 or 0)
end

function choose_level()
 if not cabinet_open then level=mid(1,level+axis(3,2),unlocked) end
end

function level_text()
 return (level>1 and "\131" or "  ").."level "..level..(level_stars[level] and "\146" or "")
  ..(level<unlocked and "\148" or "  ")
end

function end_run(brewed)
 mode,mode_frames=brewed and "brewed" or "cold",0
 run_frames=level_seconds*60-frames_left
 best_frames=dget(10+level)
 new_best=brewed and (best_frames==0 or run_frames<best_frames)
 if new_best then
  best_frames=run_frames
  dset(10+level,best_frames)
 end
 if brewed and level==unlocked and level<9 then
  unlocked+=1
  dset(1,unlocked)
 end
 settle_potion()
 potion_quick=run_frames<=level_par[level]*60
 if brewed then keep_potion() end
 sfx(brewed and 2 or 5)
 play_music(brewed and 6 or 8)
end

function _update60()
 if mode=="title" then
  update_title()
 else
  update_effects()
  update_witch()
  update_hut()
 end
 if mode=="play" then
  if btnp(5) and not witch.sat then pick_mushroom() end
  play_music(witch.poison<1 and 0 or witch.sat and 15 or witch.trip<=0 and 16 or 9+min(witch.dose\3,2)*2)
  frames_left=max(frames_left-1)
  intro+=1
  message_frames=max(message_frames-1)
  if deliver() then
   end_run(true)
  elseif frames_left==0 and #flights==0 then
   end_run(false)
  end
 else
  mode_frames=min(mode_frames+1,300)
  if mode=="brewed" then
   update_victory()
  else
   choose_level()
  end
  if mode_frames>(mode=="brewed" and again_frame or 30) then
   if btnp(5) then
    if mode=="brewed" then level=min(level+1,unlocked) end
    start_run(mode)
   elseif mode=="brewed" and btnp(4) then
    start_run(mode)
   elseif mode=="brewed" and btnp(3) then
    mode="title"
    reset_title()
   end
  end
 end
end

function seconds_text(frames)
 return flr(frames/6)/10 .."\147"
end

function print_all(lines)
 for line in all(split(lines,";")) do
  local text,x,y,colour=unpack(split(line,"|"))
  print(text,x,y,colour)
 end
end

function print_centred(text,y,colour)
 print(text,64-#text*2,y,colour)
end

function draw_hud()
 rectfill(0,117,127,127,0)
 for number,slot in ipairs(recipe) do
  local x=number*11-8
  spr(63+slot.kind,x,119)
  if slot.state>0 then
   rect(x-1,118,x+8,127,slot.state==2 and 11 or 10)
  end
 end
 local away=near(cauldron_x)-witch.x
 if abs(away)>70 then
  circfill(68,122,5,3)
  circ(68,122,5+t()*2%2,11)
  pal(5,0)
  sspr(112,16,16,16,64,118,8,8)
  pal()
  print(away>0 and ">" or "<",away>0 and 76 or 57,120,11)
 end
 print(ceil(frames_left/60),114,121,frames_left<600 and 8 or 7)
 print("l"..level,83,121,6)
 local rested=1-witch.broom_wait/broom_rest
 for colour in all(split"10,9,4") do pal(colour,rested<1 and 5 or colour) end
 spr(21,95,118)
 pal()
 line(95,127,95+rested*10,127,rested==1 and 11 or 6)
end

function draw_banner(name,colour,border,buttons,buttons_colour,stats,stats_colour)
 local edge=#name*2+5
 rectfill(64-edge,3,64+edge,13,0)
 rect(64-edge,3,64+edge,13,border)
 print_centred(name,6,colour)
 rectfill(0,104,127,116,0)
 print(buttons,2,105,buttons_colour)
 print(stats,2,111,stats_colour)
end

function draw_cold()
 local delivered=0
 for slot in all(recipe) do
  if slot.state==2 then delivered+=1 end
 end
 draw_banner("the pot went cold",8,5,"\151 try again "..level_text(),10,
  delivered.." of "..#recipe.." in the pot",7)
end

function _draw()
 pal()
 if mode=="title" then
  if cabinet_open or cabinet_door<1 then draw_cabinet() else draw_title() end
  return
 end
 local camera_x=witch.x-64
 cls(1)
 draw_backdrop(camera_x,frames_left/60/level_seconds)
 if mode=="brewed" then silhouette() end
 draw_hut(camera_x)
 local view_x,view_y=camera_x+rnd(shake/4)-shake/8,rnd(shake/4)-shake/8-view_drop
 camera(view_x,view_y)
 draw_forest(camera_x)
 camera()
 draw_trip()
 if mode=="brewed" then silhouette() end
 camera(view_x,view_y)
 draw_mushrooms()
 draw_witch()
 pal()
 draw_effects()
 if message_frames>0 then
  local age=90-message_frames
  for letter=1,#message do
   local x,y=witch.x-#message*2,witch.y-24
   if message_drifts then
    x,y=message_x+age*0.35+sin(age/50+letter/7)*2,
     message_y-age*0.2+cos(age/40+letter/5)*1.5
   end
   print(sub(message,letter,letter),x+letter*4-4,y,message_colour)
  end
 end
 camera()
 draw_foreground(camera_x)
 draw_hud()
 if mode=="brewed" then
  draw_victory(near(cauldron_x)-camera_x)
 elseif mode=="cold" then
  draw_cold()
 end
end
