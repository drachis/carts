function parse_table(text)
 local rows,fields={}
 for line in all(split(text,"\n")) do
  local values=split(line)
  if not fields then
   fields=values
  elseif line!="" then
   local row={}
   for i,field in ipairs(fields) do
    if values[i]!="" then row[field]=values[i] end
   end
   add(rows,row)
   rows[row.name]=row
  end
 end
 return rows
end

function parse_record(text,separator,into)
 local record=into or {}
 for line in all(split(text,separator or "\n")) do
  local pair=split(line,"=")
  if pair[2] then record[pair[1]]=pair[2] end
 end
 return record
end

parse_record([[
plane_size=25
plane_margin=1.5
pixels_per_metre=8
depth_squash=0.6
height_squash=0.8
view_y=84
walk_max=0.14
walk_accel=0.008
walk_decel=0.016
breath_walk=0.4
turn_rate=0.01
breath_turn=0.005
camera_speed_change=0.12
camera_lookahead=2.5
camera_lookahead_speed=0.06
chest_y=2.6
chest_r=1.15
belly_r=1.05
hips_gap=2.4
hips_y=2.35
hips_r=1
hips_follow=0.12
tail_nodes=8
tail_gap=0.8
tail_r=0.75
tail_shrink=0.84
tail_stiffness=0.45
tail_loosen=0.7
neck_nodes=4
head_forward=2.3
head_y=4.5
head_r=0.5
leg_bone=1.45
leg_spread=0.85
foot_spread=0.25
leg_drop=0.55
step_dist=0.9
settle_dist=0.25
step_frames=8
step_lift=0.7
step_lead=0.5
wing_speed=0.12
flap_speed=0.04
flap_height=1.4
wing_show=23
replay_max=3600
max_puffs=160
max_marks=70
mark_life=300
breath_sound_every=4
step_sound=5
flap_sound=6
collapse_sound=7
scream_sound=8
impact_stop=2
impact_max=4
impact_shake=1.5
shake_decay=0.8
hit_sound=9
dragon_hp=100
fall_banner=60
building_pad=1.2
dash_hold=6
lunge_frames=8
lunge_speed=0.35
lunge_reach=1.2
dash_max=0.3
dash_accel=0.02
dash_turn=0.006
dash_brake=0.2
dash_wings=0.6
crouch_drop=0.7
head_drop=2
lunge_sound=10
]],nil,_ENV)

dragon_colours=parse_table[[
name,dark,main,light,belly,breath,foe
red,2,8,14,9,fire,12
blue,1,12,7,13,lightning,8
green,5,3,11,10,poison,8
white,13,6,7,12,frost,8
black,0,5,13,2,acid,12
]]

breaths=parse_table[[
name,speed,spread,dip,life,gravity,drag,size,grow,rate,colour1,colour2,colour3,colour4,mark,mark_size,cloud,streak,sticks,sound,harms,ignites,douses,above,wounds,chill
fire,0.52,0.09,0.45,16,-0.004,0.9,0.12,0.024,8,7,10,9,8,5,0.5,0,0,0,0,0.08,1,0,0,0.05,0
lightning,1.8,0.015,0.45,5,0,1,0.06,0,8,7,7,12,12,5,0.35,0,1,1,1,0.08,1,0,0,0.1,0
poison,0.22,0.09,0.2,50,0.004,0.94,0.25,0.034,2,11,11,3,3,0,0,1,0,0,2,0,0,0,0,0.05,0
frost,0.4,0.07,0.4,22,0.004,0.92,0.1,0.012,6,7,7,6,12,7,0.6,0,0,0,3,0.02,0,1,0,0.03,30
acid,0.48,0.025,0.12,30,0.04,0.99,0.12,0,4,11,10,11,3,11,0.45,0,0,1,4,0.15,0,0,0,0.08,0
flame,0.1,0.3,-2,16,-0.006,0.9,0.35,0.03,1,10,9,8,5,0,0,0,0,0,0,0,0,0,1,0,0
smoke,0.06,0.5,-1,40,-0.003,0.9,0.25,0.03,1,5,5,13,6,0,0,1,0,0,0,0,0,0,1,0,0
]]

building=parse_record[[
x=17
z=7
turn=0.07
width=5
depth=4
wall=3
ridge=5.5
max_hp=150
burn_rate=0.3
fall_frames=30
ruin_wall=0.8
]]


swarm=parse_record[[
count=36
hp=3
speed=0.06
ring=3.4
strike_every=45
damage=0.5
throw=1.4
air_drag=0.95
scatter=0.15
lift=0.15
gravity=0.02
knock_speed=0.18
reach=0.4
bump=0.7
burn_frames=45
corpse_frames=120
crush=0.8
drag=0.03
impact=1
]]

wing_folded=split"-0.5,0.35,1.3,-2.6,0.45,0.9,-2.3,0.4,0.4,-1.9,0.35,0.1,-1.8,0.3,0"
wing_open=split"-0.1,2.2,1.5,0.5,4.6,1.4,-1.2,4.3,0.1,-2.2,2.8,-0.4,-1.8,0.3,0"
