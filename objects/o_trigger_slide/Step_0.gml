event_inherited()
if triggered {
	with target 
		y += global.platforming_perspective ? global.slide_speed_plat : global.slide_speed
	if timer % 4 == 0 && target.y < y + sprite_height && target.y > y + 20
		instance_create(o_eff_generic_animation, target.x, target.y - 30, target.depth, {sprite_index: spr_eff_slidedust})
	
	timer ++
}

if instance_exists(target) {
	for (var i = 1; i < party_length(true); ++i) {
		var o = party_get_inst(global.party_names[i])
		
		if o.sliding && !o.prevsliding && place_meeting(x, y, o) {
			o.sprite_index = o.s_slide
			o.s_override = true
			o.slideinst = id
			o.follow = false
		}
		else if !o.sliding && o.prevsliding && o.slideinst == id {
			o.s_override = false
			o.dir = DIR.DOWN
			o.follow = follow_save
			o.slideinst = noone;
			o.y -= 0.2;
			party_member_interpolate(o.name);
		}
	}
}