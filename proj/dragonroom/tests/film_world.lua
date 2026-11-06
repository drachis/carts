function cell_of() return 0 end
function nop() end
reset_blocks,update_blocks,add_blocks,reset_swarm,update_swarm,add_soldiers,update_shock,crush_swarm,slam=nop,nop,nop,nop,nop,nop,nop,nop,nop
blocks,soldiers,block_at={},{},{}
function turn_point(x,z,turn,u,v)
 return x+u*cos(turn)-v*sin(turn),z+u*sin(turn)+v*cos(turn)
end
