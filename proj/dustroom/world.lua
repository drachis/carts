function solid_at(x,y)
 if x<0 or x>=room_w or y<0 or y>=room_h then return true end
 local tile=mget(x\8,y\8)
 return tile==1 or tile==2 and y%8>=7-x%8 or tile==3 and y%8>=x%8
end

function box_hits(x,y,w,h)
 for corner_y=y,y+h-1,max(1,h-1) do
  for corner_x=x,x+w-1,max(1,w-1) do
   if solid_at(corner_x,corner_y) then return true end
  end
 end
 for middle_y=y+4,y+h-2,4 do
  if solid_at(x,middle_y) or solid_at(x+w-1,middle_y) then return true end
 end
 return false
end
