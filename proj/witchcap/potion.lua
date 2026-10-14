family_colours=split"8,12,10,7,13,11,4"

function new_recipe()
 recipe={}
 local from_family={0,0,0,0,0,0,0}
 from_family[flr(rnd(7))+1]=2
 while #recipe<level_wanted[level] do
  local kind=flr(rnd(28))+1
  local family=(kind-1)\4+1
  if from_family[family]<2 and not slot_in(nil,kind) then
   from_family[family]+=1
   add(recipe,{kind=kind,state=0})
  end
 end
 message_frames=0
end

function say(text,colour,drifts)
 message,message_colour,message_frames,message_drifts=text,colour,90,drifts
 message_x,message_y=witch.x-#text*2,witch.y-24
end

function slot_in(state,kind)
 for slot in all(recipe) do
  if (not state or slot.state==state) and (not kind or slot.kind==kind) then
   return slot
  end
 end
end

function pick_mushroom()
 for mushroom in all(mushrooms) do
  if abs(near(mushroom.x)-witch.x)<7 and abs(mushroom.y-witch.y)<10 then
   local wanted=slot_in(0,mushroom.kind)
   if wanted and witch.confused then
    local others={}
    for other in all(mushrooms) do
     if not slot_in(0,other.kind) then add(others,other) end
    end
    if #others>0 then
     rnd(others).kind=mushroom.kind
     wanted=nil
    end
   end
   del(mushrooms,mushroom)
   if wanted then
    wanted.state=1
    burst(witch.x,witch.y-6,12,10,1.2)
    burst(witch.x,witch.y-6,5,7,0.7)
    sfx(1)
   else
    witch.dose=witch.poison>0 and witch.dose+1 or 1
    witch.poison=poison_frames
    burst(witch.x,witch.y-6,18,11,1.6)
    burst(witch.x,witch.y-6,10,2,1)
    shake=14
    say("a changeling!",8)
    sfx(3)
   end
   return
  end
 end
end

function deliver()
 if abs(witch.x-near(cauldron_x))<=12 then
  local wait=#flights*8
  for slot in all(recipe) do
   if slot.state==1 then
    slot.state=3
    add(flights,{slot=slot,x=witch.x,y=witch.y-6,frame=-wait})
    wait+=8
   end
  end
 end
 for slot in all(recipe) do
  if slot.state!=2 then return end
 end
 return true
end
