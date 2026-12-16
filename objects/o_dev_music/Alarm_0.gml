if is_string(mus) or audio_exists(mus) 
	music_play(mus, slot, loop, gain, pitch)
else
	music_stop(slot)