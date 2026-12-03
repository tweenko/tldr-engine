// Inherit the parent event
event_inherited();

w = instance_create(o_trigger_warp, -1000, y)
w.target_marker = target_marker
w.target_room = target_room
w.span_vertical = true
w.enter_sound = enter_sound
w.exit_sound = exit_sound
w.can_while_not_platforming = can_while_not_platforming
w.can_while_platforming = can_while_platforming
w.plat_yretain_enabled = true

p = instance_create(o_plat_wall, -1000, y + 2 + safe_landing_yoff)
p.sprite_index = spr_default
p.image_blend = c_black
p.image_xscale = 4
p.image_alpha = 0
p.solid_while_not_pf = false


t = instance_create(o_trigger, -1000, y)
t.span_vertical = true
t.image_xscale = 4
call_later(1, time_source_units_frames, function(){
	with t {
		trigger_code = function() {
			image_blend = c_red
			o_camera.target = noone
			camera_stop_animations()
			var l = get_leader()
			camera_pan(l.x, l.y, 10)
		}
		trigger_exit_code = function() {
			image_blend = c_white
			camera_stop_animations()
			camera_unpan(get_leader(), 10)
			triggered = false
		}
	}
})
//t.visible = true