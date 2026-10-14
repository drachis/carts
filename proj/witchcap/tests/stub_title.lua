-- stub_title.lua : stands in for title.lua in test carts that never show
-- the title, to save its tokens. _init still calls reset_title.
function reset_title()
 witch,cabinet_door={x=cauldron_x},1
 count_stars()
 reset_hut()
end
function update_title() end
function draw_title() end
