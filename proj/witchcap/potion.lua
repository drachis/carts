-- potion.lua : the recipe, and what picking and delivering do to it.
--
-- mushrooms are kinds 1..28: seven families of four forms, kind
-- family*4+form+1. the forms of a family are nearly alike, and none is
-- the good one: each run the recipe names its own kinds, all different,
-- and the other forms of their families are the lookalikes. exactly one
-- of each wanted kind grows.
--
-- the recipe is a list of slots, each a mushroom kind and a state:
-- 0 still wanted, 1 in the basket, 3 in the air on its way to the
-- cauldron, 2 in the cauldron. nothing is ever taken back out: picking
-- the wrong mushroom poisons her, which slows her, grounds her broom and
-- sets the mushrooms dancing faster (see `dance` in effects.lua).

-- the colour each family is mostly made of: redcaps, bluecaps, goldcups,
-- moonpuffs, duskbells, mosshoods, morels
family_colours=split"8,12,10,7,13,11,4"

-- as many mushrooms as the level wants, no two the same and no more than
-- two of a family. one family, picked at random, is left out of every
-- recipe, so that there is always something that is plainly not wanted.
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

-- words over her head. with `drifts`, they are let go where she said
-- them and waft away on the breeze like smoke, letter by letter;
-- otherwise they stay over her as she goes.
function say(text,colour,drifts)
 message,message_colour,message_frames,message_drifts=text,colour,90,drifts
 message_x,message_y=witch.x-#text*2,witch.y-24
end

-- the first slot in a state (or in any, given nil), of one kind or of any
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
   -- while the mushrooms are shape-shifting she cannot pick a right
   -- one: it is eaten and poisons her like any other. but it was the
   -- only one of its kind, so some mushroom the recipe does not want
   -- turns into one, somewhere in the forest. (if there is none left
   -- to turn, she has it after all.)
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
    -- a good one goes off in gold
    burst(witch.x,witch.y-6,12,10,1.2)
    burst(witch.x,witch.y-6,5,7,0.7)
    sfx(1)
   else
    -- a bad one poisons her: it bursts in a sick green cloud and jolts
    -- the view. it costs her the time the poison lasts and nothing else;
    -- what she has gathered is safe.
    -- another within the eleven seconds it stays in her is a bigger
    -- dose, with no ceiling, and starts the eleven seconds again; left
    -- alone that long she is clean, and the next is a first dose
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

-- at the cauldron the basket empties: each mushroom flies from her
-- pocket to the pot, one after another. anywhere over the pot will do,
-- in the air as well as on the ground, so that she cannot jump or fly
-- past it by mistake: the broom covers 3.2 pixels a frame, and the pot
-- is 24 across. true once every mushroom of the recipe has landed in it.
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
