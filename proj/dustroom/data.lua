function parse_record(text,separator,into)
 local record=into or {}
 for line in all(split(text,separator or "\n")) do
  local pair=split(line,"=")
  if pair[2] then record[pair[1]]=pair[2] end
 end
 return record
end

parse_record([[
run_max=1.6
run_start=0.5
run_accel=0.12
idle_fric=0.22
skid_fric=0.34
air_accel=0.09
fall_accel=0.24
hover_accel=0.12
fall_max=3.6
heavy_fall_accel=0.5
heavy_fall_max=5.5
jump_a=3.3
jump_buffer=5
coyote_frames=4
dash_speed=3.4
dash_frames=9
dash_max=1
wall_slide_speed=0.9
wall_run_speed=1.7
wall_run_length=22
wall_jump_x=1.9
roof_run_length=45
light_frames=12
light_reach=12
light_height=10
heavy_hold=14
heavy_frames=22
heavy_reach=22
heavy_height=18
hero_w=6
hero_h=7
room_w=256
room_h=128
camera_speed_change=0.12
camera_lookahead=28
camera_lookahead_speed=0.04
replay_max=7200
snd_jump=0
snd_wall_jump=1
snd_dash=2
snd_land=3
snd_light=4
snd_heavy=5
snd_dust=6
snd_leaves=7
]],nil,_ENV)
