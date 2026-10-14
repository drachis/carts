-- bot.lua : a player made of rules, for carts that play whole runs
-- (pace.p8, test_greed.p8). included after the game's modules and
-- dump.lua. it replaces the buttons, silences the sound and saves
-- nothing.
--
-- bot_begin(level,seed) starts a run in that forest. bot_play(way) is
-- called before each frame of the game and holds the buttons for it.
-- `way` says what kind of player it is:
--   read_frames  how long it stands at every mushroom it comes within
--                reach of, wanted or not, as a person reading would
--   broom        whether it flies when its goal is far off
--   greedy       whether it picks every mushroom there is, right or
--                wrong, before it thinks of the pot
-- a bot that is not greedy knows which mushrooms the recipe wants and
-- never picks another. either kind goes for the nearest first.

function music() end
function sfx() end
dset=sfx

local held={}
function btn(i) return held[i] or false end
btnp=btn

game_update=_update60
function _draw() end

local read,pause,still,last_x

function bot_begin(bot_level,seed)
 level=bot_level
 make_forest(seed)
 reset_witch()
 reset_hut()
 reset_effects()
 frames_left,mode=level_seconds*60,"play"
 read,pause,still,last_x={},0,0,witch.x
end

-- the nearest mushroom it is after, or the pot when there are no more
local function target(greedy)
 local best,best_distance
 for mushroom in all(mushrooms) do
  local distance=abs(near(mushroom.x)-witch.x)
  if (greedy or slot_in(0,mushroom.kind))
   and (not best or distance<best_distance) then
   best,best_distance=mushroom,distance
  end
 end
 return best or {x=cauldron_x,y=clearing_row*8,pot=true}
end

function bot_play(way)
 held={}
 -- stop to read any mushroom in reach that has not been read
 for mushroom in all(mushrooms) do
  if not read[mushroom] and abs(near(mushroom.x)-witch.x)<8
   and abs(mushroom.y-witch.y)<12 then
   read[mushroom]=true
   pause=way.read_frames or 0
  end
 end
 if pause>0 then
  pause-=1
  return
 end
 local goal=target(way.greedy)
 local away=near(goal.x)-witch.x
 local direction=sgn(away)
 if abs(away)>3 then
  held[direction>0 and 1 or 0]=true
  -- over a step, or up to a branch the goal is on
  if ground_at(witch.x+direction*6,witch.y-1)
   or goal.y<witch.y-8 and abs(away)<24 then
   held[4]=true
  end
  if way.broom and abs(away)>150 and witch.facing==direction then
   held[2]=true
  end
 elseif goal.y>witch.y+8 then
  -- it is below her: walk off whatever she is standing on
  held[1]=true
 elseif not goal.pot then
  held[5]=true
 end
 -- a full jump, held, gets her out of most places she can be stuck in:
 -- under a branch the goal is on, most of all
 still=witch.x==last_x and still+1 or 0
 last_x=witch.x
 if still>30 and still%60<30 then held[4]=true end
 -- where it was going, for a cart to report when a run fails
 bot_goal=goal
end
