event_inherited();

shinealpha = 0
shinetimer = 0
pal_sprite = spr_plat_swapstatue_palette
pal_index = 0

ypredict = ystart

interaction_code = function() {
	if variable_callable_to_value(global.platswapping_enabled) {event_user(1)}
	else {dialogue_start(loc("txt_platswapstatue_nofeather"))}
}

slashaction_code = function() {
	var weee = 10

	audio_stop_sound(snd_grab); 
	audio_play_sound(snd_grab, 0, false, 1, 0, 1.25)

	if global.platforming_perspective == 0 {
		cutscene_create();
    
	    cutscene_player_canmove(false);
	    cutscene_party_follow(false);
    
	    cutscene_func(function() {
			with get_leader() {
				pf_init()
				pf_grounded = false;
			}
	        for (var i = 0; i < party_length(true); i ++) {
	            with party_get_inst(global.party_names[i]) {
	                s_override = true;
	                sprite_index = s_plat_jump_down;
	            }
	        }
	    });
    
		cutscene_sleep(1);
    
		cutscene_audio_play(snd_platswap_2);
		cutscene_animate(0, 1, 14, "sine_in_out", global, "platforming_perspective");
    
		for (var i = 0; i < party_length(true); ++i) {
			var inst = party_get_inst(global.party_names[i]);
	        var offset_x = ((i + 1) div 2) * cos(i * pi) * 20;
	        var offset_y = (i > 0 ? -16 : -8);
        
			cutscene_animate(inst.x, x + offset_x, 14, "sine_in_out", inst, "x");
        
			if instance_exists(wall_parent) {
				cutscene_animate(inst.y, 1 + (enter_land_yoverride != 0 ? enter_land_yoverride : __calc_y_and_do_darken(false, 1) + enter_land_yoffset), 14, "sine_in_out", inst, "y");
			}
		
			cutscene_animate(0, offset_y, 6, "sine_out", inst, "yoff")
		}
		cutscene_sleep(6)
    
		for (var i = 0; i < party_length(true); ++i) {
	        var offset_y = (i > 0 ? -16 : -8);
        
			cutscene_sleep(4 - i);
			var inst = party_get_inst(global.party_names[i]);
			cutscene_animate(offset_y, 0, 6, "sine_in", inst, "yoff");
		}
		cutscene_sleep(5)
		cutscene_audio_play(snd_dtrans_flip,,, 1.3)
    
		cutscene_func(function(){
			with get_leader() 
	            event_user(1)
		})
    
	    cutscene_func(function() {
	        get_leader().spacing = get_leader().spacing_plat;
	        for (var i = 0; i < party_length(true); i ++) {
	            with party_get_inst(global.party_names[i]) {
	                s_override = false;
	                pos = get_leader().spacing * i;
	            }
	        }
			show_debug_message("Final o_plat_swapstatue enter y: " + string(y) + "! You can set enter_land_yoverride to this number, if the party is landing in the wrong spot.")
	    })
    
		cutscene_player_canmove(true)
	    cutscene_party_interpolate();
	    cutscene_party_follow(true);
    
		cutscene_play()
	}
	else if global.platforming_perspective == 1 {
		cutscene_create();
    
	    cutscene_player_canmove(false);
	    cutscene_party_follow(false);
    
	    cutscene_func(function() {
	        for (var i = 1; i < party_length(true); i ++) {
	            with party_get_inst(global.party_names[i]) {
	                s_override = true;
	                sprite_index = s_plat_jump_down;
					//pf_grounded = false;
					//pf_final_ychange = 1;
					//yprevious = y - 10;
	            }
	        }
	    });
    
		cutscene_audio_play(snd_platswap_1);
		cutscene_animate(1, 0, weee, "sine_in_out", global, "platforming_perspective");
    
		for (var i = 0; i < party_length(true); ++i) {
			var inst = party_get_inst(global.party_names[i]);
	        var offset_x = ((i + 1) div 2) * cos(i * pi) * 20;
        
			cutscene_animate(inst.x, x + offset_x, weee, "sine_in_out", inst, "x");
			cutscene_animate(inst.y, ystart + 15, weee, "sine_in_out", inst, "y");
			cutscene_animate(inst.yoff, 0, weee, "linear", inst, "yoff");
		}
		cutscene_sleep(weee/8);
		cutscene_func(function() {get_leader().image_index++})
		cutscene_sleep(weee/8);
		cutscene_func(function() {get_leader().image_index++})
		cutscene_sleep(weee/8);
		cutscene_func(function() {get_leader().image_index++})
		cutscene_sleep((weee/8) + (weee/4));
    
	    cutscene_audio_play(snd_impact);
		cutscene_set_variable(get_leader(), "player_movecode", exit_to_movecode);
		cutscene_set_variable(get_leader(), "image_xscale", 1);
		cutscene_player_canmove(true);
    
	    cutscene_func(function() {
	        get_leader().spacing = get_leader().spacing_default;
	        for (var i = 0; i < party_length(true); i ++) {
	            with party_get_inst(global.party_names[i]) {
	                s_override = false;
                
	                dir = DIR.DOWN;
	                image_xscale = 1;
	                pos = get_leader().spacing * i;
	            }
	        }
	    })
	    cutscene_party_interpolate();
	    cutscene_party_follow(true);
    
		cutscene_play();
	}
}