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
plane_size=50
plane_margin=1.5
pixels_per_metre=8
depth_squash=0.6
height_squash=0.8
view_y=84
walk_max=0.14
run_max=0.22
throttle_rate=0.03
throttle_reverse=0.3
gallop_at=0.6
gallop_hold=0.3
gallop_length=6.5
gallop_duty=0.3
gallop_reach=0.18
gallop_push=0.12
gallop_rise=0.5
gallop_arm=0.4
gallop_lift=0.8
gallop_rock=0.15
walk_accel=0.008
walk_decel=0.016
breath_walk=0.4
turn_rate=0.01
twist_rate=0.008
dash_heat=0.005
slam_heat=0.25
cool_rate=0.004
wing_vent=0.004
vent_at=0.6
overheat_frames=60
overheat_rest=0.5
hiss_sound=11
twist_max=0.17
twist_return=0.9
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
max_puffs=160
max_marks=70
mark_life=300
breath_sound_every=4
step_sound=5
flap_sound=6
collapse_sound=7
scream_sound=8
crush_corpse=106
impact_stop=2
impact_max=4
impact_shake=1.5
shake_decay=0.8
hit_sound=9
dragon_hp=100
fall_banner=60
max_blocks=110
block_throw=1.5
block_drag=0.15
knock_damage=25
block_wake=4
block_awake=30
dash_hold=6
pounce_windup=4
pounce_lift=0.35
pounce_speed=0.35
pounce_gravity=0.027
pounce_reach=1.5
slam_radius=5
shock_speed=0.45
slam_throw=0.45
slam_impact=3
slam_stop=0.3
slam_dust=0.25
dash_max=0.3
dash_accel=0.02
dash_turn=0.006
dash_brake=0.2
dash_wings=0.6
crouch_drop=0.7
head_drop=2
lunge_sound=10
swarm_count=36
swarm_room=2
sheep_count=8
sheep_x=17
sheep_z=31
sheep_fear=6
sheep_run=0.12
sheep_graze=0.01
sheep_bite=1.3
sheep_heal=15
swarm_hp=3
swarm_speed=0.06
swarm_ring=3.4
swarm_strike_every=45
swarm_damage=0.5
swarm_throw=1.4
swarm_air_drag=0.95
swarm_scatter=0.15
swarm_lift=0.15
swarm_gravity=0.02
swarm_knock_speed=0.18
swarm_reach=0.4
swarm_bump=0.7
swarm_burn_frames=45
swarm_corpse_frames=240
swarm_crush=0.8
swarm_drag=0.03
swarm_impact=1
swarm_think=4
]],nil,_ENV)


breaths=parse_table[[
name,speed,spread,dip,life,gravity,drag,size,grow,rate,colour1,colour2,colour3,colour4,mark,mark_size,cloud,streak,sticks,sound,harms,ignites,douses,above,wounds,chill,melts,corpse,heat
fire,0.52,0.09,0.45,16,-0.004,0.9,0.12,0.024,8,7,10,9,8,5,0.5,0,0,0,0,0.08,1,0,0,0.05,0,0,96,0.015
flame,0.1,0.3,-2,16,-0.006,0.9,0.35,0.03,1,10,9,8,5,0,0,0,0,0,0,0,0,0,1,0,0,0,70,0
smoke,0.06,0.5,-1,40,-0.003,0.9,0.25,0.03,1,5,5,13,6,0,0,1,0,0,0,0,0,0,1,0,0,0,70,0
dust,0.06,0.5,-1,20,-0.002,0.85,0.3,0.035,1,7,7,6,15,0,0,1,0,0,0,0,0,0,1,0,0,0,70,0
]]



materials=parse_table[[
name,lit,shade,top,mass,hp,burns,burn_rate,spread,break_speed,pieces,piece_size
wood,4,5,9,1,4,1,0.06,0.02,0.25,3,0.3
stone,6,13,7,3,12,0,0,0,0.35,4,0.5
]]

buildings=parse_table[[
name,material,x,z,turn,layout,spawns
cottage,wood,33,17,0.07,0:2:0:5:0.4:3/0:-2:0:5:0.4:3/-2.3:0:0:0.4:3.6:3/2.3:0:0:0.4:3.6:3/0:0:3:5.4:4.6:0.5/-1:0:3.5:3:2.4:0.6,0
tower,stone,15,16,0.02,-0.6:-0.6:0:1.2:1.2:1.2/0.6:-0.6:0:1.2:1.2:1.2/-0.6:0.6:0:1.2:1.2:1.2/0.6:0.6:0:1.2:1.2:1.2/-0.6:-0.6:1.2:1.2:1.2:1.2/0.6:-0.6:1.2:1.2:1.2:1.2/-0.6:0.6:1.2:1.2:1.2:1.2/0.6:0.6:1.2:1.2:1.2:1.2/-0.6:-0.6:2.4:1.2:1.2:1.2/0.6:-0.6:2.4:1.2:1.2:1.2/-0.6:0.6:2.4:1.2:1.2:1.2/0.6:0.6:2.4:1.2:1.2:1.2/0:0:3.6:1.4:1.4:1,0
wall,stone,33,34,-0.03,-3:0:0:1.5:0.8:1.4/-1.5:0:0:1.5:0.8:1.4/0:0:0:1.5:0.8:1.4/1.5:0:0:1.5:0.8:1.4/3:0:0:1.5:0.8:1.4/-2.25:0:1.4:1.5:0.8:1/0.75:0:1.4:1.5:0.8:1,0
cottage2,wood,42,25,0.2,0:2:0:5:0.4:3/0:-2:0:5:0.4:3/-2.3:0:0:0.4:3.6:3/2.3:0:0:0.4:3.6:3/0:0:3:5.4:4.6:0.5/-1:0:3.5:3:2.4:0.6,0
cottage3,wood,37,41,-0.1,0:2:0:5:0.4:3/0:-2:0:5:0.4:3/-2.3:0:0:0.4:3.6:3/2.3:0:0:0.4:3.6:3/0:0:3:5.4:4.6:0.5/-1:0:3.5:3:2.4:0.6,0
cottage4,wood,11,36,0.15,0:2:0:5:0.4:3/0:-2:0:5:0.4:3/-2.3:0:0:0.4:3.6:3/2.3:0:0:0.4:3.6:3/0:0:3:5.4:4.6:0.5/-1:0:3.5:3:2.4:0.6,0
keep,stone,8,9,0.05,-1:-1:0:2:2:2/-1:1:0:2:2:2/1:-1:0:2:2:2/1:1:0:2:2:2/-1:-1:2:2:2:2/-1:1:2:2:2:2/1:-1:2:2:2:2/1:1:2:2:2:2/-1.6:-1.6:4:0.8:0.8:0.8/-1.6:1.6:4:0.8:0.8:0.8/1.6:-1.6:4:0.8:0.8:0.8/1.6:1.6:4:0.8:0.8:0.8,0
hall,wood,25,8,0.01,0:2:0:9:0.4:2.6/0:-2:0:9:0.4:2.6/-4.3:0:0:0.4:3.6:2.6/4.3:0:0:0.4:3.6:2.6/0:0:2.6:9.4:4.6:0.5,1
]]


gallop_offsets=split"0.5,0.3,0,0.8"
wing_folded=split"-0.5,0.35,1.3,-2.6,0.45,0.9,-2.3,0.4,0.4,-1.9,0.35,0.1,-1.8,0.3,0"
wing_open=split"-0.1,2.2,1.5,0.5,4.6,1.4,-1.2,4.3,0.1,-2.2,2.8,-0.4,-1.8,0.3,0"
