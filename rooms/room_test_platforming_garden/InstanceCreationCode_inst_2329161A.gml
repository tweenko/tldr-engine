image_alpha = 0
depth = -9999
visible = true
step_code = function(){
	if global.allow_climbing_and_sliding_while_platforming
	and !variable_callable_to_value(global.climbing_enabled)
	and global.platforming_perspective > 0
	and place_meeting(x, y, get_leader())
		image_alpha = lerp_snap(image_alpha, .8, .1, .01)
	else
		image_alpha = lerp_snap(image_alpha, 0, .3, .01)
}