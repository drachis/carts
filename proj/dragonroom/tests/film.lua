function sfx() end
music=sfx
local held,n=0,0
local game_update,game_draw=_update,_draw
function btn() return held end
btnp=btn
function _draw() end

local script=split(film_script,"|")

function _update()
 run_frame(function()
  if n==0 then
   set_colour(1)
   start_play()
   dragon=new_dragon(5,26,0)
   view=new_view(dragon)
  end
  n+=1
  local left=n
  held=nil
  for step in all(script) do
   local frames,input,every=unpack(split(step,":"))
   if not held and left<=frames then
    held=input
    if every>0 and left%every==0 then
     game_update()
     game_draw()
     dump_screen("film_"..n)
     return
    end
   end
   if not held then left-=frames end
  end
  if not held then
   printh("ok film")
   extcmd("shutdown")
   return
  end
  game_update()
 end)
end
