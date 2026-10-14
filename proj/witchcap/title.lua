-- title.lua : the title screen. it is made of pieces, each with a function
-- of its own that draw_title calls in turn, back to front. take a piece
-- out, or put one in, and the rest still stand.
--
-- the scene is the game's own hut, walking for ever after a place that
-- moves steadily to the right, with the view following; so the swamp
-- scrolls past as it walks. `witch` on the title is only that place.

function reset_title()
 witch={x=cauldron_x}
 reset_hut()
 -- where it would be if it had been walking all along
 local start=witch.x-hut_offset-title_pace*hut_keenness
 for foot in all(hut.feet) do foot.x+=start-hut.x end
 hut.x,hut.body_x=start,start
 -- the family of mushrooms shown along the bottom this time
 title_family=flr(rnd(4))
 -- two seconds of walking before it is ever seen, so that it opens in
 -- its stride and not shuffling into it
 for frame=1,120 do update_title() end
end

function update_title()
 witch.x+=title_pace
 update_hut()
end

-- the hut as a black shape against the night, with only what glows let
-- through: the yellow and orange of its windows and lantern, and what is
-- bone white. the game never shows its roof; here it has one, and a
-- chimney with smoke.
function draw_title_hut(camera_x)
 for colour=1,15 do pal(colour,0) end
 pal(7,7)
 pal(9,9)
 pal(10,10)
 local x,floor_y=draw_hut(camera_x,title_ground+1,title_floor)
 local eave_y=floor_y-52
 for row=0,13 do
  local half=4+row*3.4
  rectfill(x-half,eave_y-13+row,x+half,eave_y-13+row,0)
 end
 rectfill(x-24,eave_y-16,x-18,eave_y,0)
 pal()
 for puff=0,2 do
  local age=(t()/3+puff/3)%1
  circfill(x-21-age*14,eave_y-18-age*12,1+age*3,5)
 end
end

-- the ground it walks on, which is also what the words below are on
function draw_title_ground()
 rectfill(0,title_ground,127,127,0)
end

-- a taste of the game along the bottom: mushrooms as they are in the
-- forest, in clusters of three that the walk scrolls past, under a
-- warning. each is a black shape with only its markings let through,
-- which is where the forms of a family differ. three clusters in four
-- are of the one family picked for this visit to the title, running
-- through its four forms; the fourth is of another.
title_dark=split"8,12,10,7"

function draw_title_mushrooms(camera_x)
 for cluster=camera_x\44,camera_x\44+3 do
  local family=title_family
  if cluster%4==3 then family=(family+1+cluster%3)%4 end
  -- the colour most of this family is made of
  local dark=title_dark[family+1]
  pal(dark,0)
  for place=0,2 do
   -- they dance as they do in the forest
   local beat=t()*2+cluster+place/3
   spr(96+family*4+(cluster*3+place)%4+beat%2\1*16,
    cluster*44+place*10-camera_x,title_ground-8-abs(sin(beat/2))*2)
  end
  pal(dark,dark)
 end
 -- the warning, in red with a black edge so that it reads over the
 -- hut's legs and over the sky alike
 for edge=1,0,-1 do
  print("look out for imposters",20+edge,88+edge,edge*-8+8)
 end
end

function draw_title()
 local camera_x=witch.x-title_view
 cls(1)
 draw_backdrop(camera_x,1)
 draw_title_hut(camera_x)
 draw_title_ground()
 draw_title_mushrooms(camera_x)
 draw_title_logo()
 draw_title_controls()
end

-- the name, in letters twice the size with a purple shadow; a witch's
-- hat on its first letter and a mushroom growing from its second, for
-- the two things it is named after; and under it what there is to do
function draw_title_logo()
 print("\^w\^twitchcap",33,10,2)
 print("\^w\^twitchcap",32,9,7)
 sspr(0,16,16,8,24,1,16,8)
 spr(96,40,2)
 print_centred("pick carefully and brew",22,6)
end

-- what the buttons do, with the buttons as pico-8 draws them (139 and
-- 145 are left and right, 142 is o, 151 is x, 148 is up) and a broom for
-- the word; then the level, and the invitation to play
function draw_title_controls()
 print("\139\145run \142jump \151pick \148",9,108,6)
 spr(21,105,107)
 -- the level, chosen with up and down, and beside it the time to beat
 -- or, turn about, her own best
 print(level_text(),9,115,10)
 local best=dget(10+level)
 print(best>0 and t()%4<2 and "best "..seconds_text(best)
  or "par "..level_par[level].."s",80,115,11)
 -- flashing, like "insert coin"
 if t()%1<0.6 then print("\151 to play",44,122,7) end
end
