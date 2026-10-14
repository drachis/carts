-- effects.lua : sparks, the shake of the view, the beat the mushrooms
-- dance to, and the mushrooms that fly from the witch's pockets into the
-- pot.
--
-- a spark is a pixel with a speed and a life. a flight is a recipe slot
-- on its way to the cauldron: its frame counts up from below zero, so
-- that several leave one after another, to flight_frames, when it lands
-- and the slot is in the pot.

function reset_effects()
 sparks,flights,shake,dance={},{},0,0
end

-- `count` sparks of a colour thrown out from a place, at up to `speed`
function burst(x,y,count,colour,speed)
 for i=1,count do
  local angle,pace=rnd(),rnd(speed)
  add(sparks,{
   x=x,y=y,vx=cos(angle)*pace,vy=sin(angle)*pace-0.5,
   life=20+rnd(20),colour=colour,
  })
 end
end

-- where the brew is: the mouth of the pot
function pot_mouth()
 return near(cauldron_x),clearing_row*8-13
end

function update_effects()
 shake=max(shake-1)
 -- the mushrooms' dance: two beats a second, and six while she is
 -- poisoned, when they are that much harder to tell apart
 -- (and faster again for each dose)
 dance+=witch.poison>0 and dance_poisoned*witch.dose or dance_pace
 for spark in all(sparks) do
  spark.x+=spark.vx
  spark.y+=spark.vy
  spark.vy+=0.04
  spark.life-=1
  if spark.life<0 then del(sparks,spark) end
 end
 for flight in all(flights) do
  flight.frame+=1
  if flight.frame>=flight_frames then
   del(flights,flight)
   flight.slot.state=2
   local x,y=pot_mouth()
   burst(x,y,8,11,0.9)
   sfx(2)
  end
 end
end

function draw_effects()
 for spark in all(sparks) do
  pset(spark.x,spark.y,spark.colour)
 end
 local pot_x,pot_y=pot_mouth()
 for flight in all(flights) do
  if flight.frame>0 then
   -- from her pocket to the pot in an arc
   local share=flight.frame/flight_frames
   spr(95+flight.slot.kind,
    flight.x+(pot_x-flight.x)*share-4,
    flight.y+(pot_y-flight.y)*share-4+sin(share/2)*20)
  end
 end
end

-- poison is a short trip. for as long as it lasts, swelling in and dying
-- away again, rings of colour spread from the witch, the picture ripples,
-- and the sky and the grass change colour. the status bar is drawn after
-- this and is left alone, so the recipe can still be read.
trip_sky=split"2,3,13,3"
trip_grass=split"12,14,10,11"

function draw_trip()
 -- none at either end of the poison, all of it in the middle; and as
 -- many times over as the dose she has taken
 local strength=-sin(witch.poison/poison_frames/2)*witch.dose
 if strength<=0 then return end
 -- three rings for each dose, closer together
 for ring=1,witch.dose*3 do
  circ(64,witch.y+view_drop-8,(t()+ring/witch.dose/2)%1.5*50,
   8+(t()*4+ring*3)\1%7)
 end
 -- the ripple: every row of the screen above the status bar is slid
 -- sideways, off one end and back on at the other, by a wave that runs
 -- down the screen. a byte of the screen is two pixels (manual, memory
 -- layout), so a row moves by twos; 0x4300 is spare memory to hold the
 -- row while it is put back.
 for y=0,116 do
  local slide=((sin(t()+y/40)*strength*trip_wave)\1+64)%64
  local row=0x6000+y*64
  memcpy(0x4300,row,64)
  memcpy(row+slide,0x4300,64-slide)
  memcpy(row,0x4300+64-slide,slide)
 end
 -- the colours are changed on the way to the display, so everything
 -- drawn in the sky's blue or the grass's green changes with them
 local pace=t()*witch.dose
 pal(1,trip_sky[(pace*5)\1%#trip_sky+1],1)
 pal(3,trip_grass[(pace*7)\1%#trip_grass+1],1)
end
