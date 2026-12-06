/// @description Trigger Entered
event_inherited()
target = get_leader()

if instance_exists(target) 
	follow_save = target.follow
if instance_exists(target) 
	target.slideinst = id

with target {
	sprite_index = s_slide
	s_override = true
	sliding = true
}

if audio_exists(snd) and !audio_is_playing(snd) {
	audio_play(snd,1)
	if audio_exists(snd_enter) and (get_leader().y >= bbox_top + 5)
		audio_play(snd_enter)
}