function reset_effects()
 sparks,flights,shake,dance,aura={},{},0,0,0
end

function burst(x,y,sets,tint)
 sets=split(sets)
 for set=1,#sets,3 do
  for i=1,sets[set] do
   local angle,pace=rnd(),rnd(sets[set+2])
   add(sparks,{
    x=x,y=y,vx=cos(angle)*pace,vy=sin(angle)*pace-0.5,
    life=20+rnd(20),colour=sets[set+1]<0 and tint or sets[set+1],
   })
  end
 end
end

function pot_mouth()
 return near(cauldron_x),clearing_row*8-13
end

function update_effects()
 shake=max(shake-1)
 dance+=dance_pace+(dance_poisoned-dance_pace)*witch.trip
 aura+=((witch.poison>0 and max(witch.trip*min(witch.dose,9),0.6) or 0)-aura)/30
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
   burst(x,y,"8,11,0.9")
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
   local share=flight.frame/flight_frames
   spr(63+flight.slot.kind,
    flight.x+(pot_x-flight.x)*share-4,
    flight.y+(pot_y-flight.y)*share-4+sin(share/2)*20)
  end
 end
end

trip_wheel=split"2,5,0,8,3,15,6,13,4,14,9,11,12,7,10"
trip_wheel[0]=1

function turn_colours(steps)
 for colour=0,15 do
  local turned=colour
  for step=1,steps%30 do turned=trip_wheel[turned] end
  pal(colour,turned)
 end
end

function draw_trip()
 if aura<0.05 then return end
 poke(0x5f54,0x60)
 palt(0,false)
 local middle_y=witch.y+view_drop-8
 for ring=0,3 do
  local strength=mid(aura-ring*2.25,1)
  if strength>0 then
   local spread=(t()/1.5+ring/4)%1
   local outer=spread*(22+aura*2)
   local inner=outer-(1-spread)*strength*(5+aura)
   turn_colours(t()%15*4+ring*2+1)
   for y=max(middle_y-outer,0)\1,min(middle_y+outer,116) do
    local across=(y-middle_y)*(y-middle_y)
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

function silhouette()
 for colour=1,15 do pal(colour,(colour==7 or colour==9 or colour==10) and colour or 0) end
end
