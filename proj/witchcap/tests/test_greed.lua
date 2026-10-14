-- test_greed.lua : whole runs played by the bot in bot.lua, against the
-- real 60 second clock, to check one thing about the design: a player
-- who eats every mushroom there is must not be able to brew the potion.
-- poison has to cost enough that greed fails.
--
-- three greedy runs, on the first, the middle and the last level, each
-- of which must run out of time; and for comparison one careful run,
-- which must brew. sixteen frames of the game are played for each frame
-- pico-8 shows, and nothing is drawn.

local runs={
 {level=1,seed=1,greedy=true},
 {level=5,seed=2,greedy=true},
 {level=9,seed=3,greedy=true},
 {level=5,seed=2},
}
local run_number,begun=1
-- the deepest she was poisoned in a run, how long she sat, and how many
-- mushrooms she ate
local deepest,sat_frames,eaten

local function begin()
 local run=runs[run_number]
 bot_begin(run.level,run.seed)
 deepest,sat_frames,eaten=0,0,#mushrooms
end

function _update60()
 run_frame(greed_frame)
end

function greed_frame()
 -- not before the game's own _init, which would put it back at the title
 if not begun then
  begun=true
  begin()
 end
 for frame=1,16 do
  local run=runs[run_number]
  if not run then return end
  if mode=="play" then
   bot_play(run)
   game_update()
   if witch.poison>0 then deepest=max(deepest,witch.dose) end
   if witch.sat then sat_frames+=1 end
  else
   local in_pot=0
   for slot in all(recipe) do
    if slot.state==2 then in_pot+=1 end
   end
   local who=run.greedy and "a player who eats every mushroom" or "a careful player"
   local what=who.." on level "..run.level
    ..(mode=="brewed" and " brews in "..flr(run_frames/6)/10 .." seconds"
    or " runs out of time with "..in_pot.." of "..#recipe.." in the pot")
    .." ("..eaten-#mushrooms.." mushrooms picked, "..deepest
    .." doses at the deepest, sat down for "..flr(sat_frames/6)/10 .." seconds)"
   -- greed must fail and care must not
   printh(((mode=="brewed")==(not run.greedy) and "pass: " or "error: ")..what)
   run_number+=1
   if runs[run_number] then
    begin()
   else
    printh("ok greed")
    extcmd("shutdown")
   end
  end
 end
end
