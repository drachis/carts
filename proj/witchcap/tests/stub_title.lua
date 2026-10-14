-- stub_title.lua : stands in for title.lua in test carts that never show
-- the title, to save its tokens. _init still calls reset_title.
function reset_title()
 witch={x=cauldron_x}
 reset_hut()
end
function update_title() end
function draw_title() end
