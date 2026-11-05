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
walk_max=0.07
walk_accel=0.002
walk_decel=0.004
breath_walk=0.4
turn_rate=0.005
breath_turn=0.0025
camera_speed_change=0.06
camera_lookahead=2.5
camera_lookahead_speed=0.03
chest_y=2.6
chest_r=1.15
belly_r=1.05
hips_gap=2.4
hips_y=2.35
hips_r=1
hips_follow=0.06
tail_nodes=8
tail_gap=0.8
tail_r=0.75
tail_shrink=0.84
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
step_frames=16
step_lift=0.7
step_lead=0.5
wing_speed=0.06
flap_speed=0.02
flap_height=1.4
wing_show=45
replay_max=7200
max_puffs=160
max_marks=70
mark_life=600
breath_sound_every=8
step_sound=5
flap_sound=6
]],nil,_ENV)

dragon_colours=parse_table[[
name,dark,main,light,belly,breath
red,2,8,14,9,fire
blue,1,12,7,13,lightning
green,5,3,11,10,poison
white,13,6,7,12,frost
black,0,5,13,2,acid
]]

breaths=parse_table[[
name,speed,spread,dip,life,gravity,drag,size,grow,rate,colour1,colour2,colour3,colour4,mark,mark_size,cloud,streak,sticks,sound
fire,0.26,0.09,0.45,32,-0.001,0.95,0.12,0.012,4,7,10,9,8,5,0.5,0,0,0,0
lightning,0.9,0.015,0.45,9,0,1,0.06,0,4,7,7,12,12,5,0.35,0,1,1,1
poison,0.11,0.09,0.05,100,-0.0006,0.97,0.25,0.017,1,11,11,3,3,0,0,1,0,0,2
frost,0.2,0.07,0.4,44,0.001,0.96,0.1,0.006,3,7,7,6,12,7,0.6,0,0,0,3
acid,0.24,0.025,0.12,60,0.01,0.995,0.12,0,2,11,10,11,3,11,0.45,0,0,1,4
]]

wing_folded=split"-0.5,0.35,1.3,-2.6,0.45,0.9,-2.3,0.4,0.4,-1.9,0.35,0.1,-1.8,0.3,0"
wing_open=split"-0.1,2.2,1.5,0.5,4.6,1.4,-1.2,4.3,0.1,-2.2,2.8,-0.4,-1.8,0.3,0"
