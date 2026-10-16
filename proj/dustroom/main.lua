spawn_x,spawn_y=16,105

hero_sprites=parse_record[[
ground=16
run=17
air=18
wall_slide=19
wall_run=19
roof_run=17
dash=20
]]

function _init()
 setup_menu()
 start_room()
end

function _update60()
 local input=next_input()
 update_hero(hero,input)
 update_attack(hero,input)
 clean_around(hero)
 update_puffs()
 update_camera(view,hero)
end

function _draw()
 cls(1)
 camera(view.x,view.y)
 map(0,0,0,0,room_w\8,room_h\8)
 draw_filth(view)
 spr(hero_sprites[hero.state],hero.x-1,hero.y-1,1,1,hero.facing<0,hero.state=="roof_run")
 draw_attack(hero)
 camera()
 rectfill(0,0,84,15,0)
 print(mode.." "..frame.."  dust "..filth_left,2,2,mode=="replay" and 8 or 6)
 print(hero.state.." "..flr(hero.vx*10)/10 .." "..flr(hero.vy*10)/10,2,9,6)
end
