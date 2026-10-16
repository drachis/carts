function reset_filth()
 reload(0x2800,0x2800,0x800)
 filth_left,puffs=0,{}
 for tx=0,room_w\8-1 do
  for ty=0,room_h\8-1 do
   for face=0,3 do filth_left+=mget(tx,ty+16)>>face&1 end
  end
 end
end

function touch(x,y,face)
 if x<0 or x>=room_w or y<0 or y>=room_h or not fget(mget(x\8,y\8),0) then return end
 local tx,ty=x\8,y\8
 local bits=mget(tx,ty+16)
 if bits&face==0 then return end
 mset(tx,ty+16,bits&~face)
 filth_left-=1
 sfx(bits&16>0 and snd_leaves or snd_dust)
 for i=1,5 do add(puffs,{x=x,y=y,vx=(i-3)*.3,vy=-.3-i%2*.4,life=24,leaves=bits&16>0}) end
end

function clean_around(hero)
 local left,top,right,bottom=hero.x,hero.y,hero.x+hero_w-1,hero.y+hero_h-1
 for x=left,right do
  touch(x,bottom+1,1)
  touch(x,top-1,2)
 end
 for y=top,bottom do
  touch(left-1,y,8)
  touch(right+1,y,4)
 end
end

function clean_box(x0,y0,x1,y1)
 for tx=max(x0\8,0),min(x1\8,room_w\8-1) do
  for ty=max(y0\8,0),min(y1\8,room_h\8-1) do
   for face in all(filth_faces) do
    local fx,fy=tx*8+face[2],ty*8+face[3]
    if x1>=fx and x0<=tx*8+face[4] and y1>=fy and y0<=ty*8+face[5] then touch(fx,fy,face[1]) end
   end
  end
 end
end

function update_puffs()
 for puff in all(puffs) do
  puff.x+=puff.vx+(puff.leaves and sin(puff.life/24)*.3 or 0)
  puff.y+=puff.vy
  puff.vy+=puff.leaves and .02 or .01
  puff.life-=1
  if puff.life<0 then del(puffs,puff) end
 end
end

function draw_filth(view)
 for tx=view.x\8,view.x\8+16 do
  for ty=0,room_h\8-1 do
   local bits,px,py,tile=mget(tx,ty+16),tx*8,ty*8,mget(tx,ty)
   if bits>0 then
    local colour=bits&16>0 and 0x49 or 13
    fillp(bits&16>0 and 0x5a5a or 0)
    if tile>1 then
     for depth=0,1 do line(px,py+depth+(tile==2 and 7 or 0),px+7,py+depth+(tile==2 and 0 or 7),colour) end
    else
     for face in all(filth_faces) do
      if bits&face[1]>0 then rectfill(px+face[2],py+face[3],px+face[4],py+face[5],colour) end
     end
     if bits&17==1 then pset(px+2+tx%4,py,7) end
    end
    fillp()
   end
  end
 end
 for puff in all(puffs) do pset(puff.x,puff.y,puff.leaves and (puff.life%8<4 and 9 or 4) or 6) end
end

filth_faces={{1,0,0,7,1},{2,0,6,7,7},{4,0,0,1,7},{8,6,0,7,7}}
