function parse_record(text,separator,into)
 local record=into or {}
 for line in all(split(text,separator or "\n")) do
  local pair=split(line,"=")
  if pair[2] then record[pair[1]]=pair[2] end
 end
 return record
end

parse_record([[
run_speed=1.25
run_accel=0.15
jump_speed=3
gravity=0.15
coyote_frames=6
poison_frames=660
sit_frames=300
dance_pace=0.0333
dance_poisoned=0.1
level_wanted=1,2,3,4,5,5,5,5,5
level_imposters=0,2,4,7,10,13,17,17,17
level_seconds=60
level_par=20,35,45,55,60,60,55,50,45
broom_speed=3.2
broom_frames=40
broom_rest=240
broom_height=2
flight_frames=30
cauldron_x=500
view_drop=8
clearing_row=12
highest_row=11
lowest_row=13
hut_speed=0.9
hut_run=3.8
hut_keenness=20
hut_offset=0
hut_lazy=28
title_pace=0.6
title_view=64
title_ground=106
hut_floor=62
hut_clearance=22
lantern_reach=24
lantern_chain=5
lantern_trail=3
hut_hips=6
hut_step_frames=40
hut_bone=25
hut_thigh=11
smoke_frames=300
]],nil,_ENV)

level_wanted,level_imposters,level_par=split(level_wanted),split(level_imposters),split(level_par)
