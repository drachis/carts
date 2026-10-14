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
 -- (no faster for more doses: faster than this it stops looking like a dance)
 dance+=witch.poison>0 and dance_poisoned or dance_pace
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
-- away again, the witch pulses through colours (draw_witch) and the
-- colours of the world turn: everything inside a circle about her is
-- moved a step round a wheel of colours, everything inside a smaller
-- circle a step further, and so on inwards, so that the hut, the moon,
-- the trees, the sky and the ground are all in bands of shifted colour,
-- with a ripple running out through them, and the whole wheel turns
-- with time. more
-- doses bring more bands and a faster wheel. nothing is moved: no pixel
-- leaves its place, only changes colour. the status bar is drawn after
-- this and is left alone, so the recipe can still be read.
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

-- how the trip grows with the dose, one entry for each of nine doses
-- (past nine it only lasts longer). the first mushroom is mild: one
-- small band, turning slowly. by the third there are two wide ones and
-- the wheel is quick. by the sixth there are four, reaching past the
-- edges of the screen, the ripple through them is deep, and the view
-- shakes. from there to the ninth the bands are as big as they get, and
-- what grows is the shake, the speed of the wheel and the depth of the
-- ripple, while she slows to a tenth of her speed (witch.lua): by nine
-- the game can hardly be played.
trip_bands=split"1,1,2,3,3,4,4,4,4"
trip_reach=split"30,44,64,80,88,92,86,84,82"

function draw_trip()
 -- none at either end of the poison, all of it in the middle
 local swell,dose=-sin(witch.poison/witch.poison_full/2),min(witch.dose,9)
 if swell<=0 then return end
 -- the bands. the screen is used as the sprite sheet (manual: 0x5f54),
 -- and each circle is drawn onto itself a row at a time through the
 -- turned palette, black included. the widest goes first, turned by as
 -- many steps as the wheel has gone round; each one inside it is turned
 -- one step more. each band is a pass over that much of the screen,
 -- which is what the trip costs.
 poke(0x5f54,0x60)
 palt(0,false)
 local bands,middle_y=trip_bands[dose],witch.y+view_drop-8
 -- (fifteen seconds is a whole number of times round, so it never jumps)
 turn_colours(t()%15*dose*2)
 for band=bands,1,-1 do
  -- each band's edge breathes in and out along the radius, each a
  -- little after the one inside it, so that a ripple runs outward
  -- through them, deeper with the dose. they stay circles: nothing
  -- about them goes by rows.
  local radius=swell*trip_reach[dose]
   *(band+sin(t()*1.5-band/bands)*trip_wobble*min(dose,6))/bands
  for y=max(middle_y-radius,0)\1,min(middle_y+radius,116) do
   -- whole pixels, so that a row is copied exactly onto itself
   local half=sqrt(radius*radius-(y-middle_y)*(y-middle_y))\1
   sspr(64-half,y,half*2,1,64-half,y)
  end
  turn_colours(1)
 end
 pal()
 palt()
 poke(0x5f54,0)
 -- from the fifth dose the view shakes as well
 if dose>4 then shake=max(shake,(dose-4)*3) end
end
