function start_attack(hero,input,heavy)
 sfx(heavy and snd_heavy or snd_light)
 hero.attack={
  frames=heavy and heavy_frames or light_frames,
  reach=heavy and heavy_reach or light_reach,
  height=heavy and heavy_height or light_height,
  aim=input&4>0 and "up" or input&8>0 and hero.state!="ground" and hero.state!="run" and "down" or "side",
  heavy=heavy
 }
end

function attack_box(hero)
 local swing,cx,cy=hero.attack,hero.x+hero_w/2,hero.y+hero_h/2
 local reach,half=swing.reach,swing.height/2
 if swing.aim=="up" then return cx-half,hero.y-reach,cx+half,hero.y-1 end
 if swing.aim=="down" then return cx-half,hero.y+hero_h,cx+half,hero.y+hero_h+reach-1 end
 local left=hero.facing>0 and hero.x+hero_w or hero.x-reach
 return left,cy-half,left+reach-1,cy+half
end

function update_attack(hero,input)
 local pressed=input&32>0 and not hero.attack_held
 hero.attack_held=input&32>0
 if hero.attack then
  clean_box(attack_box(hero))
  hero.attack.frames-=1
  if hero.attack.frames<=0 then hero.attack=nil end
 end
 if pressed and not hero.attack then
  start_attack(hero,input,false)
  hero.charge=0
 elseif hero.attack_held then
  hero.charge+=1
 else
  if hero.charge>=heavy_hold and not hero.attack then start_attack(hero,input,true) end
  hero.charge=0
 end
end

function draw_attack(hero)
 local swing=hero.attack
 if not swing or swing.frames<(swing.heavy and heavy_frames or light_frames)/2 then return end
 local x0,y0,x1,y1=attack_box(hero)
 local size=swing.heavy and 16 or 8
 local side=swing.aim=="side"
 spr((swing.heavy and 32 or 21)+(side and 0 or swing.heavy and 2 or 1),(x0+x1+1-size)/2,(y0+y1+1-size)/2,size/8,size/8,side and hero.facing<0,swing.aim=="down")
end
