interaction_code = function() {
    cutscene_create()
    
    cutscene_player_canmove(false)
    cutscene_dialogue([
		"{mini(`global.allow_climbing_and_sliding_while_platforming`, spr_plat_targetmode_arrow)}  Wanna to toggle this var?\n\n{choice(`Sure`, `No`)}"
	], "{e}")
    cutscene_func(function() {
		if global.temp_choice == 0 {
			audio_play(snd_spell_cure_slight_smaller)
			global.allow_climbing_and_sliding_while_platforming = !global.allow_climbing_and_sliding_while_platforming
		}
	})
    cutscene_player_canmove(true)
    cutscene_play()
}