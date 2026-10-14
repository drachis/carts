function reset_title()
 witch,cabinet_open,cabinet_row,cabinet_y,cabinet_door={x=cauldron_x},false,0,0,1
 reset_hut()
 local start=witch.x-hut_offset-title_pace*hut_keenness
 for foot in all(hut.feet) do foot.x+=start-hut.x end
 hut.x,hut.body_x=start,start
 hut.walk,hut.going=title_pace,true
 title_family=flr(rnd(7))
 for frame=1,120 do update_title() end
end

function update_title()
 witch.x+=title_pace
 update_hut()
 if btnp(4) then cabinet_open=not cabinet_open end
 cabinet_door=mid(0,cabinet_door+(cabinet_open and -0.06 or 0.06),1)
 if cabinet_open then
  cabinet_row=mid(0,cabinet_row+(btnp(3) and 1 or btnp(2) and -1 or 0),35)
 end
end

function draw_title_hut(camera_x)
 for colour=1,15 do pal(colour,0) end
 pal(7,7)
 pal(9,9)
 pal(10,10)
 draw_hut(camera_x,title_ground+1)
 pal()
end

function draw_title_ground()
 rectfill(0,title_ground,127,127,0)
end

function draw_title_mushrooms(camera_x)
 for cluster=camera_x\44,camera_x\44+3 do
  local family=title_family
  if cluster%4==3 then family=(family+1+cluster%6)%7 end
  local dark=family_colours[family+1]
  pal(dark,0)
  for place=0,2 do
   local beat=t()*2+cluster+place/3
   spr(64+family*4+(cluster*3+place)%4+beat%2\1*32,
    cluster*44+place*10-camera_x,title_ground-8-hop(beat))
  end
  pal(dark,dark)
 end
 for edge=1,0,-1 do
  print("beware the changelings",20+edge,88+edge,edge*-8+8)
 end
end

function draw_title()
 local camera_x=witch.x-title_view
 cls(1)
 draw_backdrop(camera_x,1)
 draw_title_hut(camera_x)
 draw_title_ground()
 draw_title_mushrooms(camera_x)
 draw_title_logo()
 draw_title_controls()
end

title_w=split"xx....xx,xx....xx,xx....xx,xx....xx,xx.xx.xx,xx.xx.xx,xxxxxxxx,xxx..xxx,xx....xx,x......x"

function draw_title_logo()
 print("\^w\^t itchcap",33,10,2)
 print("\^w\^t itchcap",32,9,7)
 for pass=0,1 do
  for row,pixels in ipairs(title_w) do
   for column=1,8 do
    if sub(pixels,column,column)=="x" then
     pset(32+column-pass,9+row-pass,pass==0 and 2 or 7)
    end
   end
  end
 end
 sspr(0,16,16,8,24,1,16,8)
 spr(64,40,2)
 print_centred("harvest carefully and brew",22,6)
end

function draw_title_controls()
 print("\139\145run \142jump \151harvest \148",5,108,6)
 spr(21,113,107)
 print(level_text(),9,115,10)
 local best=dget(10+level)
 print(best>0 and t()%4<2 and "best "..seconds_text(best)
  or "par "..level_par[level].."\147",80,115,11)
 if t()%1<0.6 then print("\151 to play",44,122,7) end
 print("\142 cabinet",4,122,13)
end
