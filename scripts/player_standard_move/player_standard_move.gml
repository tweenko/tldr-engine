function player_standard_move(){
	mask_index = playermask
	
	// Party caterpillar spacing
	spacing = spacing_default
	for (var i = 0; i < party_length(true); ++i) {
		var pinst = party_get_inst(global.party_names[i]);
		var targpos = get_leader().spacing * party_get_index(global.party_names[i]);
		pinst.pos = increment_towards(pinst.pos, targpos, 2);
	}
	
    // re-appraise the collision array
    player_array_collisions = [];
	for (var i = 0; i < instance_number(o_block); ++i) {
		var inst = instance_find(o_block, i);
		if variable_instance_exists(inst, "collide") and inst.collide == true
            array_push(player_array_collisions, inst);
	}
	
	// set speed for running and not running
	auto_run = global.settings.AUTO_RUN
	if ((!auto_run and InputCheck(INPUT_VERB.CANCEL)) or (auto_run and !InputCheck(INPUT_VERB.CANCEL))) and moving {
		running = true;
		runtimer ++;
		
		spd = basespd
		if global.world == WORLD_TYPE.LIGHT {
			spd = basespd + 1
			if runtimer > 10 
                spd = basespd+2;
			if runtimer > 60 
                spd = basespd+3;
		}
        else{
			spd = basespd + 1
			if runtimer > 10 
                spd = basespd+2;
			if runtimer > 60 
                spd = basespd+2.5;
		}
	}
    else {
		running = false;
		runtimer = 0;
		spd = basespd;
	}
    
	// locomote
	player_locomote_and_collide_except(
		pm_override__colo						 != pointer_null ? pm_override__colo					  : (noclip ? noone : player_array_collisions),
		pm_override__xcep						 != pointer_null ? pm_override__xcep					  : player_array_exceptions, 
		pm_override_StepSpeed					 != pointer_null ? pm_override_StepSpeed				  : spd,
		pm_override_SpeedMultipliers			 != pointer_null ? pm_override_SpeedMultipliers			  : undefined,
		pm_override_DoCalculateActorDirection  	 != pointer_null ? pm_override_DoCalculateActorDirection  : undefined,
		pm_override_Yaw						  	 != pointer_null ? pm_override_Yaw						  : undefined,
		pm_override_OverrideAttemptX			 != pointer_null ? pm_override_OverrideAttemptX			  : undefined,
		pm_override_OverrideAttemptY			 != pointer_null ? pm_override_OverrideAttemptY			  : undefined,
		pm_override_AddAttemptX				  	 != pointer_null ? pm_override_AddAttemptX				  : undefined,
		pm_override_AddAttemptY				  	 != pointer_null ? pm_override_AddAttemptY				  : undefined,
		pm_override_SlopeIterationsX			 != pointer_null ? pm_override_SlopeIterationsX			  : undefined,
		pm_override_SlopeIterationsY			 != pointer_null ? pm_override_SlopeIterationsY			  : undefined,
		pm_override_StickIterations			  	 != pointer_null ? pm_override_StickIterations			  : undefined,
		pm_override_DoCircularize			  	 != pointer_null ? pm_override_DoCircularize			  : undefined,
		pm_override_SlowIntoWalls			  	 != pointer_null ? pm_override_SlowIntoWalls			  : undefined,
		pm_override_PositionRounding			 != pointer_null ? pm_override_PositionRounding			  : undefined,
		pm_override_SuppressHorizontalInput	  	 != pointer_null ? pm_override_SuppressHorizontalInput	  : undefined,
		pm_override_SuppressVerticalInput	  	 != pointer_null ? pm_override_SuppressVerticalInput	  : undefined,
		pm_override_RestrictXBasedOnPreviousY  	 != pointer_null ? pm_override_RestrictXBasedOnPreviousY  : undefined,
		pm_override_RestrictYBasedOnPreviousX  	 != pointer_null ? pm_override_RestrictYBasedOnPreviousX  : undefined,
		pm_override_Verbs					  	 != pointer_null ? pm_override_Verbs					  : undefined,
		pm_override_ForcedKeys				  	 != pointer_null ? pm_override_ForcedKeys				  : undefined
	);
	
	// set moving
	moving = am_locomoting;
	
	// set direction
	if locomote_calculated_direction != undefined
		dir = locomote_calculated_direction;
		
	// make steps and call the `__step` method
	if !sliding && (track_footsteps || is_player) {
		if floor((image_index % image_number)*2) % 2 != 0 {
	        if !made_step {
	            __step(floor(image_index % image_number));
	            made_step = true;
	        }
		}
		else 
	        made_step = false;
	}
}