function make_forest(seed)
 srand(seed)
 new_recipe()
 memset(0x2000,0,0x800)
 mushrooms={}
 local kinds,wanted,wanted_family={},{},{}
 for slot in all(recipe) do
  add(kinds,slot.kind)
  wanted[slot.kind]=true
  wanted_family[(slot.kind-1)\4]=true
 end
 while #kinds<#recipe+level_imposters[level] do
  local imposter=(rnd(recipe).kind-1)\4*4+flr(rnd(4))+1
  if not wanted[imposter] then add(kinds,imposter) end
 end
 while #kinds<22 do
  local other=flr(rnd(28))+1
  if not wanted_family[(other-1)\4] then add(kinds,other) end
 end
 local top=clearing_row
 for first=0,125,5 do
  local clearing=abs(first-62)<8
  if clearing then
   top=clearing_row
  else
   top=mid(highest_row,top+flr(rnd(5))-2,lowest_row)
  end
  for column=first,min(first+4,127) do
   for row=top,15 do
    mset(column,row,row==top and 16 or 17)
   end
  end
  if not clearing and first<125 then
   local column,row=first+flr(rnd(5)),top
   if rnd()<0.5 then
    for branch=first+1,first+3 do mset(branch,top-3,18) end
    if rnd()<0.7 then column,row=first+2,top-3 end
   end
   add(mushrooms,{x=column*8+4,y=row*8,kind=del(kinds,rnd(kinds))})
  end
 end
end

function tile_at(x,y)
 return mget((x\8+3840)%128,y\8)
end

function ground_at(x,y)
 return fget(tile_at(x,y),0)
end

function near(x)
 return x+flr((witch.x-x)/1024+0.5)*1024
end

function ground_top(x)
 for row=0,15 do
  if ground_at(x,row*8) then return row*8 end
 end
 return 128
end

function draw_moss(x,y,seed)
 ovalfill(x-11,y-3,x+11,y+3,0)
 for strand=0,20,3 do
  local strand_x=x-10+strand
  line(strand_x,y,strand_x,y+5+(strand*7+seed*5)%10,0)
 end
end

function draw_tree(x,top,seed)
 local crown=x+seed%5*2-4
 for offset=-5,5 do
  line(x+offset,127,crown+offset/4,top,0)
 end
 for side=-1,1,2 do
  local limb_x=crown+side*(13+(seed+side)%3*4)
  local limb_y=top-2-(seed+side)%4*2
  line(crown,top+8,limb_x,limb_y,0)
  line(crown,top+9,limb_x,limb_y+1,0)
  draw_moss(limb_x,limb_y,seed+side)
 end
 draw_moss(crown,top-2,seed)
end

function draw_snag(x,top,seed)
 for offset=-3,3 do
  line(x+offset,127,x+offset/3,top,0)
 end
 for fork=0,3 do
  local y=top+6+fork*10
  local reach=(fork%2*2-1)*(9+(seed+fork)%3*5)
  line(x,y+8,x+reach,y-3,0)
  line(x+reach,y-3,x+reach*1.3,y-12,0)
  line(x+reach*0.6,y+1,x+reach*0.5,y-9,0)
 end
end

function draw_toadstool(x,top,seed)
 local half=16+seed%3*4
 rectfill(x-3,top,x+3,127,0)
 clip(x-half,top-12,half*2+1,13)
 ovalfill(x-half,top-12,x+half,top+12,0)
 clip()
 for gill=-half+3,half-3,4 do
  line(x+gill,top,x+gill,top+2,0)
 end
end

function draw_moon(moon,x,y,size)
 circfill(x,y,size,5)
 for row=-size,size do
  local half=sqrt(size*size-row*row)
  local lit=half*(moon*2-1)
  if lit>-half then
   rectfill(x-half,y+row,x+lit,y+row,7)
   pset(x+lit,y+row,6)
  end
 end
 for crater=1,3 do
  local across,down=(crater*5%7-3)*size/5,(crater*3%5-2)*size/5
  if across<sqrt(size*size-down*down)*(moon*2-1) then
   circ(x+across,y+down,size/8,6)
  end
 end
end

function draw_backdrop(camera_x,moon)
 for star=1,24 do
  if (t()/3+star/7)%1<0.85 then
   pset(star*37%128,star*23%70,star%3==0 and 7 or 13)
  end
 end
 if mode!="brewed" then draw_moon(moon,116,12,9) end
 local scroll=camera_x/2
 for tree=flr(scroll*3/128)-1,flr(scroll*3/128)+4 do
  local seed=(tree%12+12)%12+1
  local x,top=tree*128/3-scroll,40+seed%3*11
  if seed%4==0 then
   draw_toadstool(x,top+14,seed)
  elseif seed%4==2 then
   draw_snag(x,top-8,seed)
  else
   draw_tree(x,top,seed)
  end
 end
 for bat=1,4 do
  local x,y=bat_place(bat,9+bat*2)
  local flap=(t()*5+bat)%2\1*2-1
  line(x-2,y+flap,x,y,0)
  line(x+2,y+flap,x,y,0)
 end
end

function bat_place(bat,period)
 local crossing=t()\period+bat*5
 local share=t()%period/period
 local x=share*300-90
 if crossing%2==0 then x=120-x end
 return x,4+crossing*29%44+share*(crossing%3-1)*36+sin(t()+bat/3)*3
end

function draw_foreground(camera_x)
 local scroll=camera_x*1.5
 for clump=flr(scroll/32)-1,flr(scroll/32)+5 do
  local seed=(clump%48+48)%48
  if seed%3>0 then
   local x=clump*32-scroll
   ovalfill(x-9-seed%5,-7,x+9+seed%4,2+seed%3,0)
   for creeper=-1,1 do
    local length=5+(seed*7+creeper*5)%11
    local end_x=x+creeper*6+sin(t()/4+seed/5+creeper/7)*2
    line(x+creeper*6,0,end_x,length,0)
    circfill(end_x,length,1,3)
   end
  end
 end
 for bat=5,6 do
  local x,y=bat_place(bat,bat-1)
  spr(19+(t()*8+bat)%2\1,x,y)
 end
end

intro=999

function unsettled(x)
 local away,wave,unsteady=abs(x-witch.x),0,witch.unsteady
 local settled=mid((intro-away/2)/20,1)
 if unsteady>0 then
  settled=min(settled,1-(1-mid(2.3-away/28,1))*unsteady)
  wave=sin(t()+x/32)*4
 end
 return ((clearing_row*8-ground_top(x))*cos(settled*0.75)+wave)*(1-settled)
end

function draw_forest(camera_x)
 for column=camera_x\8,camera_x\8+16 do
  map((column+3840)%128,0,column*8,unsettled(column*8+4),1,16)
 end
 local cauldron_y=clearing_row*8-16
 pal(5,0)
 local pot_x=near(cauldron_x)
 spr(46,pot_x-8,cauldron_y,2,2)
 pal(5,5)
 for bubble=0,2 do
  local rise=(t()*8+bubble*5)%12
  pset(pot_x-5+bubble*4,cauldron_y+2-rise,11)
 end
end

function hop(beat)
 return beat%1<0.4 and -sin(beat%1*1.25)*2 or 0
end

function draw_mushrooms()
 for mushroom in all(mushrooms) do
  local beat=dance+mushroom.x/40
  local shown=mushroom.kind
  if witch.confused then
   shown=(shown+3+beat\1%6*4)%28+1
  end
  local x=near(mushroom.x)
  if intro>abs(x-witch.x)/2 then
   spr(63+shown+beat%2\1*32,x-4,mushroom.y-8-hop(beat)+unsettled(x))
  end
 end
end
