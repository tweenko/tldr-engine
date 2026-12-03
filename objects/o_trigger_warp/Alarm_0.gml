enter_x = get_leader().x
enter_y = get_leader().y
/*if !is_numeric(plat_yretain_ylevel_next) and instance_exists(plat_yretain_ylevel_now)
	plat_yretain_ylevel_now = plat_yretain_ylevel_now.y;
else if plat_yretain_ylevel_now == 0
	plat_yretain_ylevel_now = ystart*/

room_goto(target_room);
warped = true;
if audio_exists(exit_sound)
    audio_play(exit_sound);

call_later(2, time_source_units_frames, function() {
	var x_override = -1, y_override = -1, m = marker_get(MARKER_LAND, target_marker);
	if plat_yretain_enabled and m {
		y_override = m.ystart - (ystart - enter_y)
		if global.platforming_perspective > 0
			get_leader().pf_airtime = 10;
			y_override = max(-40, y_override)
	}
	
	party_leader_warp(MARKER_LAND, target_marker, exit_direction ?? savedir, x_override, y_override);
    
    if was_climbing {
        o_dev_climb_controller.__climb_start();
        if o_camera.target == get_leader() {
            o_camera.x = camera_confine_x(get_leader().x);
            o_camera.y = camera_confine_y(get_leader().y);
            o_camera.x_real = get_leader().x;
            o_camera.y_real = get_leader().y; 
        }
    }
    
    call_later(1, time_source_units_frames, function() {
        fader_fade(1, 0, 10);
    });
});