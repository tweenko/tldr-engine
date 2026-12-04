interaction_code = function() {
    cutscene_create()
    cutscene_player_canmove(false)
	
	var has_some = false
	var kia = item_get_array(ITEM_TYPE.KEY)
	for (var i = 0; i < array_length(kia); i ++) {
		if array_contains(global.array_of_items_that_grant_platswapping, kia[i])
			//item_delete(j, ITEM_TYPE.KEY)
			has_some = true
	}
	
	if has_some {
	    cutscene_dialogue([
			"* (It's a magic trash can for 'platswap' items.)",
			"* (Toss any you have?)\n\n{choice(`Yes`, `No`)}"
		], "{e}")
	    cutscene_func(function() {
			if global.temp_choice == 0 {
				audio_play(snd_bump)
				var kia = item_get_array(ITEM_TYPE.KEY)
				for (var i = 0; i < array_length(kia); i ++) {
					//if array_contains(global.array_of_items_that_grant_platswapping, kia[j])
						item_delete(i, ITEM_TYPE.KEY)
				} //item_get_name
			}
		})
	}else{
	    cutscene_dialogue([
			"* (It's a magic trash can for 'platswap' items.)",
			"* (You don't have any.)"
		])
	}

    cutscene_player_canmove(true)
    cutscene_play()
}