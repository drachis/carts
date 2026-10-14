potion_wheel=split"8,9,10,11,11,12,12,13,2,14"
family_hues=split"0,0.6,0.16,-1,0.72,0.33,0.08"
potion_order=split"8,9,10,11,12,13,2,14,7"
potion_colour_words=split"crimson,amber,golden,green,blue,violet,plum,rose,moonlight"
potion_types=split"draught,tonic,elixir,brew,philtre,tincture,syrup,cordial,essence,tea"

function settle_potion()
 local x,y=0,0
 potion_kinds,potion_mix,potion_mushroom=0,{},recipe[1].kind
 for slot in all(recipe) do
  local family=(slot.kind-1)\4+1
  local hue=family_hues[family]
  if hue>=0 then
   x+=cos(hue)
   y+=sin(hue)
  end
  potion_kinds+=slot.kind
  add(potion_mix,family_colours[family])
 end
 potion_kinds%=10
 potion_colour,potion_glint=7,13
 if abs(x)+abs(y)>0.1 then
  local spoke=flr(atan2(x,y)*10+0.5)
  potion_colour,potion_glint=potion_wheel[spoke%10+1],potion_wheel[(spoke+5)%10+1]
 end
 for slot,colour in ipairs(potion_order) do
  if colour==potion_colour then potion_slot=slot end
 end
end

boil_frames,words_frame,again_frame=70,115,150

function update_victory()
 local x,y=pot_mouth()
 if mode_frames<boil_frames and mode_frames%3==0 then
  burst(x,y,"3,-1,1.4",potion_colour)
 elseif mode_frames==boil_frames then
  burst(x,y,"40,-1,2.5,15,7,1.5",potion_colour)
  shake=16
  sfx(4)
 end
end

potion_shapes=split("12,11,6|7,12,9|15,8,5|10,11,10|12,9,7","|")

function draw_potion(x,y,size)
 local half,tall,neck=unpack(split(potion_shapes[potion_kinds%5+1]))
 half,tall,neck=half*size,tall*size,neck*size
 local odd,quick,thin,now=potion_kinds%4,potion_quick,1+potion_kinds%3,t()+x/37+y/53
 x+=quick and 0 or sin(now/5)*3
 y+=(quick and sin(now*1.5)*2 or 0)-(odd==1 and 8*size or 0)
 local body_y,leg=y+neck+3,size*0.45
 local bottom=body_y+tall*2
 local skin=split(split("14,4,2|11,3,1|6,5,13","|")[potion_kinds\4+1])
 for part,colour in ipairs(split"14,4,2") do pal(colour,skin[part]) end
 if odd==0 then
  draw_feathers(x+half*0.6,body_y+tall,-1,leg*1.2)
 elseif odd==1 then
  for side=-1,1,2 do
   local lift=max(sin(now*2+side/4))*2
   draw_leg(x+side*half*0.4,bottom-3,x+side*half*0.6,bottom+18*leg-lift,1,leg,
    potion_kinds\4<2 and (lift>0 and 8 or 0),side<0)
  end
 end
 pal()
 for edge=2,0,-1 do
  ovalfill(x-half-edge,body_y-edge,x+half+edge,bottom+edge,split"1,7,0"[edge+1])
 end
 local surface=body_y+tall*(quick and 0.4 or 1)+sin(now*thin/2)*1.5
 clip(0,surface,128,128)
 ovalfill(x-half,body_y,x+half,bottom,potion_colour)
 if quick then
  for froth=-half*0.6,half*0.6,3 do
   circfill(x+froth,surface+1+sin(now*thin+froth/7),1,7)
  end
 end
 for swirl=0,1 do
  local colour=potion_mix[swirl==0 and 1 or #potion_mix]
  for across=-half*0.7,half*0.7 do
   pset(x+across,body_y+tall*(1.35+swirl*0.3)+sin(across/half/2+now*thin/6+swirl/2)*tall*0.25,colour)
  end
 end
 clip()
 local width=4*size
 rectfill(x-width-1,y-2,x+width+1,body_y,0)
 rectfill(x-width,y+2,x+width,body_y+1,7)
 rectfill(x-width+1,y+3,x+width-1,body_y+1,1)
 rectfill(x-width,y-1,x+width,y+2,15)
 for bubble=0,2 do
  circfill(x-half/2+bubble*half/2,bottom-2-(now*thin*(quick and 7 or 2)+bubble*7)%(tall*1.5),1,
   potion_mix[bubble%#potion_mix+1])
 end
 local middle=body_y+tall
 if odd==2 then
  circfill(x,middle,3,7)
  if now%3>0.15 then
   pset(x+cos(now/4)*1.5,middle+sin(now/3),0)
  else
   line(x-3,middle,x+3,middle,1)
  end
 elseif odd==3 then
  spr(63+potion_mushroom,x-4,middle-4+sin(now/2)*2)
 end
end

function draw_victory(pot_x)
 if mode_frames>=boil_frames then
  local share=min((mode_frames-boil_frames)/40,1)
  local pot_y=clearing_row*8+view_drop-40
  local x,y=pot_x+(64-pot_x)*share,pot_y+(34-pot_y)*share
  if level>4 then
   fillp(0x5a5a.8)
   circfill(x,y+20,35+sin(t())*2,potion_glint)
   fillp()
  end
  draw_moon(frames_left/60/level_seconds,x,y+20,31)
  draw_potion(x,y,1)
 end
 if mode_frames>=words_frame then
  local name=(potion_quick and "lively " or "drowsy ")..potion_colour_words[potion_slot].." "..potion_types[potion_kinds+1]
  local edge,style=#name*2+5,96+potion_kinds%2*10
  pal(14,potion_mix[1])
  pal(2,potion_glint)
  sspr(style,88,10,11,56-edge,5)
  sspr(style,88,10,11,62+edge,5,10,11,true)
  pal()
  draw_banner(name,potion_colour,potion_glint,"\151 gather on \142 again \131 title",
   mode_frames>again_frame and 7 or 5,
   seconds_text(run_frames).." par "..level_par[level].."\147 best "..seconds_text(best_frames),
   new_best and 10 or run_frames<=level_par[level]*60 and 11 or 6)
 end
end

function keep_potion()
 local bit=shl(1,potion_kinds)
 dset(30+potion_slot,bor(dget(30+potion_slot),bit))
 if potion_quick then dset(40+potion_slot,bor(dget(40+potion_slot),bit)) end
end

function potion_new()
 settle_potion()
 return band(dget(30+potion_slot),shl(1,potion_kinds))==0
end

function count_stars()
 level_stars={}
 for each=1,9 do
  level_stars[each]=true
  for slot=1,9 do
   local need=%(0x27ec+each*18+slot*2)
   if band(dget(30+slot),need)!=need then level_stars[each]=false end
  end
 end
end

function draw_cabinet()
 cls(2)
 cabinet_y+=(cabinet_row*112-cabinet_y)/4
 local found,shown=0,0
 for potion=0,89 do
  local slot,type=potion\10+1,potion%10
  local bit=shl(1,type)
  if band(%(0x27ec+cabinet_page*18+slot*2),bit)>0 then
   local x,y=22+shown%3*42,14+shown\3*56-cabinet_y
   shown+=1
   rectfill(x-19,y+24,x+20,y+25,4)
   line(x-19,y+26,x+20,y+26,0)
   if band(dget(30+slot),bit)>0 then
    found+=1
    potion_colour,potion_kinds,potion_quick,potion_mix,potion_mushroom=
     potion_order[slot],type,band(dget(40+slot),bit)>0,{7},type*3+1
    draw_potion(x,y,0.45)
    local words={potion_quick and "lively" or "drowsy",potion_colour_words[slot],potion_types[type+1]}
    for line,colour in ipairs{potion_quick and 11 or 13,potion_order[slot],6} do
     print(words[line],x-#words[line]*2,y+22+line*6,colour)
    end
   else
    print("?",x-1,y+14,potion_order[slot])
   end
  end
 end
 cabinet_last=(shown-1)\6
 rectfill(0,0,127,7,4)
 print_centred("\139 level "..cabinet_page..(level_stars[cabinet_page] and "\146 " or " ")
  ..found.."/"..shown.." \145",1,10)
 rectfill(0,121,127,127,4)
 print("\148\131 browse \142 shut",2,122,9)
 local door,near=min(cabinet_door,1)*64,mid(0,cabinet_door*1.6-2.75,1)
 for side=0,3 do
  local left,page=(side\2-near)*sgn(cabinet_next-cabinet_page)*128+side%2*(128-door),side<2 and cabinet_page or cabinet_next
  rectfill(left,0,left+door,127,4)
  rect(left,0,left+door,127,0)
  rect(left+3,4,left+door-3,123,2)
  clip(left+3,4,door-5,120)
  pal(split"1,2,3,4,2,4,9")
  draw_moon(page/10,side%2<1 and left+door or left,48,18)
  pal()
  rectfill(left,90,left+door,95,potion_order[page])
  clip()
  circfill(side%2<1 and left+door-6 or left+6,64,1,10)
 end
end
