/// @description Trigger Exit
event_inherited()
triggered = false

with target {
	s_override = false
	dir = DIR.DOWN
	sliding = false
}

if audio_exists(snd)
	audio_stop_sound(snd)