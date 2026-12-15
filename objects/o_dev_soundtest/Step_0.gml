


if keyboard_check(vk_control) {
	can_do_anything = false;
	if keyboard_check_repeat(vk_up, 5) {
		_play_pitch = clamp(_play_pitch + .05, 0, 10);
		o_console.log_text($"Sound Test: _play_pitch is now {_play_pitch}", c_fuchsia);
	}
	else if keyboard_check_repeat(vk_down, 5) {
		_play_pitch = clamp(_play_pitch - .05, 0, 10);
		o_console.log_text($"Sound Test: _play_pitch is now {_play_pitch}", c_fuchsia);
	}
	if keyboard_check_pressed(vk_space) {
		_play_pitch = 1;
		o_console.log_text($"Sound Test: _play_pitch is now {_play_pitch}", c_fuchsia);
	}
	// This is commented out because it can be very loud and dangerous...
//	if keyboard_check_pressed(vk_alt) and keyboard_check_pressed(vk_period) {
//		_do_stop_sound_when_play_new_sound = !_do_stop_sound_when_play_new_sound;
//		if _do_stop_sound_when_play_new_sound
//			o_console.log_text($"Sound Test: Sounds will now stop the previous sound when playing.", c_lime);
//		else
//			o_console.log_text($"Sound Test: Sounds will no longer stop the previous sound when playing.", c_red);
//	}
}
else {
	can_do_anything = true;
	if keyboard_check_pressed(vk_space) {
		_see_astreams = !_see_astreams;
	}
	if keyboard_check_pressed(vk_alt) {
		if is_string(_current_sound)
			astream_destroy(_current_sound);
		else if audio_is_playing(_current_sound)
			audio_stop_sound(_current_sound);
		_current_sound = noone
	}
}

event_inherited();