/// @description update song
if music_target[slot] != -1 {
	if is_string(music_target[slot])
		music_target[slot] = oggstream_init(music_target[slot]);
	
	//show_debug_message("ACTUALMUSICASSET: " + string(__get_actual_music_asset(slot)) + " MUSICTARGET: " + string(music_target[slot]))
	if __get_actual_music_asset(slot) != music_target[slot] 
	{ // only restart the song if the song is actually different
		audio_stop(music_actual[slot])
		music_actual[slot] = audio_play(music_target[slot], loop[slot], gain[slot], pitch[slot],, AUDIO.MUSIC)
	}
	else {
		if pitch[slot] != audio_sound_get_pitch(music_actual[slot])
		{ // but change the pitch if it's different
			audio_sound_pitch(music_actual[slot], pitch[slot])
		}
		if pitch[slot] != audio_sound_get_gain(music_actual[slot])
		{ // and change the gain if it's different
			audio_sound_gain(music_actual[slot], gain[slot])
		}
	}
}