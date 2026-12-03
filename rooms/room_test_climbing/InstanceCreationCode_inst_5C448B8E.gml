i = inst_5F4B14E8
acl = -4
trigger_code = function(){
	if !instance_exists(i)
		exit
	
	i.depth_override = -99999
	i.image_speed = 2
	
	audio_play(snd_punchmed)
}
step_code = function(){
	if !instance_exists(i)
		exit
		
	if i.image_speed != 2
		exit
	
	i.collide = false
	i.y = i.y - acl
	acl += .2
	i.x += 1
	
	if !onscreen(i, 100)
		instance_destroy(i)
}