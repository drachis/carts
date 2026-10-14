-- effects.lua : sparks, the shake of the view, the beat the mushrooms
-- dance to, and the mushrooms that fly from the witch's pockets into the
-- pot.
--
-- a spark is a pixel with a speed and a life. a flight is a recipe slot
-- on its way to the cauldron: its frame counts up from below zero, so
-- that several leave one after another, to flight_frames, when it lands
-- and the slot is in the pot.

function reset_effects()
 sparks,flights,shake,dance,aura={},{},0,0,0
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
 -- (no faster for more doses: faster than this it stops looking like a dance)
 dance+=dance_pace+(dance_poisoned-dance_pace)*witch.trip
 -- how strong the ripples about her are (draw_trip)
 -- none for a first mistake: they start with a second within the eleven
 -- seconds, and then stay, faint at the least, for as long as any poison
 -- is in her, while another wrong mushroom is a bigger dose still
 aura+=((witch.poison>0 and witch.dose>1 and max(witch.trip*min(witch.dose,9),0.6) or 0)-aura)/30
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
   spr(63+flight.slot.kind,
    flight.x+(pot_x-flight.x)*share-4,
    flight.y+(pot_y-flight.y)*share-4+sin(share/2)*20)
  end
 end
end

-- poison is a short trip. for as long as she feels it the witch pulses
-- through colours (draw_witch) and rings of turned colour spread out
-- from her over whatever is there: everything a ring is passing over is
-- moved some steps round a wheel of colours, and the wheel turns with
-- time. nothing is moved: no pixel leaves its place, only changes
-- colour. the status bar is drawn after this and is left alone, so the
-- recipe can still be read.
--
-- the wheel: each colour's place in this list is the colour it becomes.
-- there are three rings in it, so that dark stays dark and bright stays
-- bright and shapes keep their outlines: black, the blues, purple, grey
-- and dark green go round one; brown, red, lavender, blue, green and
-- orange another; and the pale colours a third.
trip_wheel=split"2,5,0,8,3,15,6,13,4,14,9,11,12,7,10"
trip_wheel[0]=1

-- sets the draw palette to `steps` steps round the wheel
function turn_colours(steps)
 for colour=0,15 do
  local turned=colour
  for step=1,steps%30 do turned=trip_wheel[turned] end
  pal(colour,turned)
 end
end

-- the aura about her is ripples, like rings on water: each is born at
-- her, spreads outward, thinning as it goes, and is gone when it has
-- spread as far as it will. they never draw back in. up to four are on
-- their way at once, a quarter of a spread apart. `aura` (update_effects)
-- is how strong it all is, from 0 to 9: it follows what she feels times
-- her dose, but eased, so that another wrong mushroom deepens what is
-- already there and does not start it again, and it thins away at the
-- end. more of it is more rings, thicker, reaching further: three times
-- her own size across at one dose and five times at nine, never the
-- whole screen (a circle wider than the screen shows as a flat stripe).
-- the view is never shaken by the trip.
function draw_trip()
 if aura<0.05 then return end
 -- the screen is used as the sprite sheet (manual: 0x5f54), and each
 -- ring is drawn onto itself a row at a time through a turned palette,
 -- black included: on each row, the piece of it left of her and the
 -- piece right, or one piece where the row misses its hollow middle.
 poke(0x5f54,0x60)
 palt(0,false)
 local middle_y=witch.y+view_drop-8
 for ring=0,3 do
  -- the second ring comes in a little past two doses, and so on
  local strength=mid(aura-ring*2.25,1)
  if strength>0 then
   -- how far through its spread it is
   local spread=(t()/1.5+ring/4)%1
   local outer=spread*(22+aura*2)
   local inner=outer-(1-spread)*strength*(5+aura)
   -- (fifteen seconds is a whole number of times round the wheel)
   turn_colours(t()%15*4+ring*2+1)
   for y=max(middle_y-outer,0)\1,min(middle_y+outer,116) do
    local across=(y-middle_y)*(y-middle_y)
    -- whole pixels, so that a row is copied exactly onto itself
    local half=sqrt(outer*outer-across)\1
    local hollow=inner>0 and sqrt(inner*inner-across)\1 or 0
    sspr(64-half,y,half-hollow,1,64-half,y)
    sspr(64+hollow,y,half-hollow,1,64+hollow,y)
   end
  end
 end
 pal()
 palt()
 poke(0x5f54,0)
end
