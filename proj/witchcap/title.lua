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

function draw_title()
 local camera_x=witch.x-title_view
 cls(1)
 draw_backdrop(camera_x,1)
 draw_title_hut(camera_x)
 draw_title_ground()
 print_centred("witchcap",9,10)
 print_centred("o jump  x pick  up broom",108,6)
 print_level(115)
 print_centred("press x",122,7)
end
