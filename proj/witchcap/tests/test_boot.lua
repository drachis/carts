-- test_boot.lua : the real cart, with nothing stubbed but the buttons,
-- the sound, the save and the title (looked at in test_title): a press,
-- some seconds of running and jumping (poisoned for part of it), then
-- both endings, all drawn.

local held={}
function btn(i) return held[i] or false end
btnp=btn
function sfx() end
dset=sfx
-- the music each screen starts: the forest's tune in play, the fanfare
-- on a brew and the dirge when the pot goes cold
function music(pattern) playing=pattern end

local n=0
local game_update,game_draw=_update60,_draw

local function expect_mode(wanted)
 if mode!=wanted then
  printh("error: frame "..n.." is in mode "..mode..", wanted "..wanted)
 end
end

function _draw() end

boot_shots=split("45,play,boot_start|110,play,boot_broom|190,play,boot_play|440,brewed,boot_boiling|560,brewed,boot_brewed|630,cold,boot_cold","|")

function _update60()
 run_frame(boot_frame)
end

function boot_frame()
 n+=1
 -- the saved progress on this machine is the player's: play level 3 of 3
 if n==2 then level,unlocked=3,3 end
 held={}
 if n==40 or n==570 then held[5]=true end
 if n>40 and n<400 then
  held[1],held[4],held[5]=true,n%60<30,n%45==0
  -- the broom once, and a cackle
  held[2],held[3]=n==100,n==150
 end
 if n==200 then witch.poison=poison_frames end
 -- and the trip's music: stage one on her first dose, stage three at six,
 -- the sit at nine, and wearing off once the trip is past
 if n==300 then witch.dose=6 end
 if n==320 then witch.dose,witch.poison=9,poison_frames end
 if n==340 then witch.poison=100 end
 for check in all(split("201,9|301,13|321,15|341,16","|")) do
  local frame,pattern=unpack(split(check))
  if n==frame and playing!=pattern then
   printh("error: frame "..n.." plays music "..tostr(playing)..", wanted "..pattern)
  end
 end
 if n==400 then end_run(true) end
 if n==620 then frames_left=1 end
 game_update()
 game_draw()
 -- the screens, each on its frame and in the mode it must be in: play,
 -- the broom, the pot boiling over, the potion shown, and the pot gone
 -- cold. (the title is stood in for here, and looked at in test_title,
 -- whose title screen is also the cart's label, export.py.)
 for shot in all(boot_shots) do
  local frame,wanted,name=unpack(split(shot))
  if n==frame then
   expect_mode(wanted)
   if (wanted!="play" or witch.poison<1) and playing!=({play=0,brewed=6,cold=8})[wanted] then
    printh("error: frame "..n.." in "..wanted.." plays music "..tostr(playing))
   end
   dump_screen(name)
  end
 end
 if n==580 then expect_mode("play") end
 if n==640 then
  printh("ok boot")
  extcmd("shutdown")
 end
end
