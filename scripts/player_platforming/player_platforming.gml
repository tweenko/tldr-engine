global.platforming_perspective = 0
global.plataction_fade = 0
global.allow_open_plataction = true

global.HITSTOP_OBJECTS = [o_actor, o_plat_decor]
// You can add to this array with:
//			if !array_contains(global.HITSTOP_OBJECTS, self)
//				array_push(global.HITSTOP_OBJECTS, object_index);
// -in your object's create event.

function player_platforming_init(){
	pf_enabled = global.platforming_perspective ? 1 : 0
	pf_caterrecordtime = 0
	
	player_array_collisions = []
	
	pf_hmove = 0
	pf_air_accel = 2/2
	pf_air_decel = 0.5
	pf_ground_accel = 2/2
	pf_ground_decel = 0.65
	pf_hmovemax = 4.5
	pf_keyLeft = 0
	pf_keyRight = 0

	pf_dir = DIR.RIGHT
    
    pf_xscale_prev = image_xscale;
    pf_turn_timer = 0;
	
	pf__gravity = 1.25/2;
	pf__canjump = true;
	pf__allow_airborn_jumps = false;
	pf__allow_bhopping = false;
	pf__airborn_jump_max = 99;
	pf__airborn_jump_ylimit = 100;
	pf__jumpheight = 7;
	pf__fallmax = 10
	pf__airmintime = 4;
	pf__coyotetimemax = 4;
	pf__squattimemax = 2;
	pf_currentgravity = pf__gravity;
	pf_vspeed = 0;
	pf_jump_key_held_time = 0;
	pf_jumpstage = "grounded";
	pf_airtime = 0;
	pf_coyotetime = 0;
	pf_squattime = 0;
	pf_jumpbuffer = 0;
	pf_final_xchange = 0;
	pf_final_ychange = 0;
    pf_land = 0;
    pf_land_visual = 0;
    pf_grounded = true;
	pf_airborn_jumps = 0;
	pf_grounded_time = -1;
	pf_ceil_clearance = 38;
	pf_auto_jump_next_land = false;
	
	pf_savedsafeposition = [x, y];
	
	pf__attackaddtime = 0.5
	pf__attack_airslash_buffer_max = 15;
	pf_attacking = false;
	pf_attacktime = 0;
	pf_attacktype = 1;
	pf_attacktypeprev = 0;
	pf_attackkeyheldtime = 0;
	pf_attackanimtime = 0;
	pf_attack_key_hold_buffer = 0;
	pf_attack_airslash_buffer = 0;
	
	pf_slashed_objects = -1;
    pf_slashable_objects = [o_plat_slashable];
	
	pf_impact_sfx = snd_punchmed;
	
	pf_pitfallrescuing = false
	
	
	plf_SensorA_dist = 0
	plf_SensorB_dist = 0
	plf_WinningSensor = undefined
	
	pf_AllowJumping = true
	pf_AllowWalking = true
	pf_DoPitfallRescue = true
	
	spacing_plat = 6
	
	pf_forceX = 0
	pf_forceY = 0
	
	pf_ExampleDoCheapSlopePartyTilting = false
	
	pf_invulnframe = 0;
	
	pf_hurt = 0;
	pf_noslashingtime = 0;
	
	pf_downcrouch_cooldown = 0;
}

function player_platforming_execute(){
	// Run hit event in slashable objects if any were hit last frame. Also, knockedback.
	pf_hurt = hurt or pf_noslashingtime or (instance_exists(o_dodge_soul) and o_dodge_soul.i_frames > 30);
	if ds_exists(pf_slashed_objects, ds_type_list) {
        for (var i = 0; i < ds_list_size(pf_slashed_objects); i ++) {
            with pf_slashed_objects[|i] {
				if slash_event_cooldown_timer <= 0 {
					event_user(1);
					slash_event_cooldown_timer = slash_event_cooldown;
				}
				if slashed_playerNoslashingforframes {
					other.pf_noslashingtime = max(other.pf_noslashingtime, slashed_playerNoslashingforframes)
				}
			}
        }
		ds_list_destroy(pf_slashed_objects);
	}
	pf_slashed_objects = -1;
	
	// Mask
	mask_index = playermask;
	
	// Party caterpillar spacing and depth
	spacing = spacing_plat
	pf_caterrecordtime = max(pf_caterrecordtime - 1, 0);
	for (var i = 0; i < party_length(true); ++i) {
		var pinst = party_get_inst(global.party_names[i]);
		var targpos = get_leader().spacing_plat * party_get_index(global.party_names[i]);
		pinst.pos = increment_towards(pinst.pos, targpos, 2);
		pinst.depth = depth + party_get_index(global.party_names[i]);
	}
	
	// Distance sensing
	var bbl = bbox_left + 1
	var bbt = bbox_top
	var bbr = bbox_right - 1
	var bbb = bbox_bottom
	var s
	s = collision_line_point(bbl, bbb, bbl, bbb + 1000, player_array_collisions, true, true)
	plf_SensorA_dist = abs(bbb-s[2])
	s = collision_line_point(bbr, bbb, bbr, bbb + 1000, player_array_collisions, true, true)
	plf_SensorB_dist = abs(bbb-s[2])
	if plf_SensorA_dist == plf_SensorB_dist {plf_WinningSensor = "both"}
	else if plf_SensorA_dist < plf_SensorB_dist {plf_WinningSensor = "A"}
	else {plf_WinningSensor = "B"}
	
	// Collision array, ceilded check, grounded check.
	player_array_collisions = [];
	for (var i = 0; i < instance_number(o_plat_wall); ++i) {
		var inst = instance_find(o_plat_wall, i);
		if variable_instance_exists(inst, "collide") and inst.collide and !inst.use_pulpit_collision
            array_push(player_array_collisions, inst);
	} 
	var ceilded = collision_rectangle(bbox_left + 1, y-pf_ceil_clearance, bbox_right - 1, bbox_bottom - 2, player_array_collisions, true, true)
	for (var i = 0; i < instance_number(o_plat_wall); ++i) {
		var inst = instance_find(o_plat_wall, i);
		if variable_instance_exists(inst, "collide") and inst.collide and !array_contains(player_array_collisions, inst)
            array_push(player_array_collisions, inst);
	}
	var grounded = place_meeting(x, bbox_bottom + 2, player_array_collisions)
	if !grounded
	and place_meeting(x, bbox_bottom + 2 + 2, player_array_collisions)
	and ((place_meeting(x - 4, bbox_bottom + 2, player_array_collisions) and !place_meeting(x + 4, bbox_bottom + 2, player_array_collisions))
		or (place_meeting(x + 4, bbox_bottom + 2, player_array_collisions) and !place_meeting(x - 4, bbox_bottom + 2, player_array_collisions)))
		grounded = place_meeting(x, bbox_bottom + 2 + 2, player_array_collisions);
	
	if grounded repeat(3) {
		if !place_meeting(x, bbox_bottom + 1, player_array_collisions)
			y++
	}
	
	// Pitfall rescue
	if pf_DoPitfallRescue {
		if grounded
		and !place_meeting(x, y, o_dev_plat_zone_nosafespotsaving)
		and place_meeting(x, bbox_bottom+1, player_array_collisions)
		and place_meeting(x+14, bbox_bottom+4, player_array_collisions)
		and place_meeting(x-14, bbox_bottom+4, player_array_collisions)
		and !place_meeting(x, y, player_array_collisions)
		and plf_WinningSensor == "both"
			pf_savedsafeposition = [x, y];
		
		if y > room_height + 100
		and !collision_rectangle(bbox_left-10, y-pf_ceil_clearance, bbox_right+10, bbox_bottom+100, o_trigger_warp, true, true)
		{
			var pfyrise = instance_exists(o_dev_plat_controller) ? o_dev_plat_controller.camera_y_rise : 18
			pfyrise = lerp(0, pfyrise, global.platforming_perspective);
			
			cutscene_create();
			cutscene_player_canmove(false);
			cutscene_sleep(10);
			cutscene_set_variable(o_camera, "target", noone);
			cutscene_set_variable(get_leader(), "pf_pitfallrescuing", true)
		
			if party_length(true) > 1 { for (var i = 1; i < party_length(true); i ++) {
				var inst = party_get_inst(global.party_names[i])
				cutscene_animate(inst.image_alpha, 0, 10, "linear", inst, "image_alpha")
			}}
		
			cutscene_camera_pan(pf_savedsafeposition[0], pf_savedsafeposition[1]-pfyrise, 16, true, "cubic_in_out");
		
			cutscene_func(function(){
				get_leader().x = pf_savedsafeposition[0];
				get_leader().y = o_camera.y + o_camera.height + 60;
			})
			cutscene_party_follow(true);
			cutscene_party_interpolate();
			cutscene_sleep(1);
		
			if party_length(true) > 1 { for (var i = 1; i < party_length(true); i ++) {
				var inst = party_get_inst(global.party_names[i])
				cutscene_animate(-2, 1, 20, "linear", inst, "image_alpha")
			}}
			cutscene_func(function(){
				get_leader().vspeed = -10
			})
			cutscene_audio_play(snd_wing_pitfall)
			cutscene_wait_until(function() {
				return (get_leader().y <= get_leader().pf_savedsafeposition[1])
			});
		
			cutscene_animate(-10, 10, 20, "linear", get_leader(), "vspeed")
			cutscene_wait_until(function() {
				var l = get_leader()
				return (((l.y >= l.pf_savedsafeposition[1] - abs(l.vspeed)) or (l.y >= l.pf_savedsafeposition[1])) and l.vspeed > 0)
			});
		
			cutscene_func(function(){
				get_leader().vspeed = 0
				get_leader().y = get_leader().pf_savedsafeposition[1]
			})
			cutscene_set_variable(o_camera, "target", get_leader())
			cutscene_set_variable(get_leader(), "pf_pitfallrescuing", false)
			cutscene_player_canmove(true);
			cutscene_play();
			return
		}
	}
	
	// Horizontal walking
	var Verbs = {U : INPUT_VERB.UP, D : INPUT_VERB.DOWN, L : INPUT_VERB.LEFT, R : INPUT_VERB.RIGHT}
	var inpcL = InputCheck(Verbs.L)
	var inpcR = InputCheck(Verbs.R)
	if inpcL and inpcR {
		if InputLast([Verbs.L, Verbs.R]) == Verbs.R
			inpcR = 0;
		else
			inpcL = 0;
	}
	//if (inpcL or inpcR) and !pf_grounded and x == xprevious and y == yprevious and pf_airtime > pf__airmintime and pf_jumpstage == "falling" {
	//	inpcL = false;
	//	inpcR = false;
	//}
	if pf_AllowWalking {
		var hacl = grounded ? pf_ground_accel : pf_air_accel
	
		var dacc = false;
		if (grounded and pf_attacking)
		or pf_hurt
			dacc = true;
	
		var hdcl = grounded ? pf_ground_decel : pf_air_decel
		if !grounded and (abs(pf_final_xchange) > (pf_hmovemax + (2.1/2)))
			hdcl = 0.5;
	
		var fdcl = pf_hurt or (grounded and pf_attacking)
	
		if !dacc {
			if inpcL {
				if grounded and InputPressed(Verbs.L)
					instance_create(o_eff_generic_animation, x + 16, y, depth, {sprite_index: spr_eff_plat_land_dust, image_xscale: -1});
				pf_hmove -= hacl;
				if pf_final_xchange <= -pf_hmovemax
					pf_hmove = clamp(pf_hmove * hdcl, pf_final_xchange, -pf_hmovemax);
			}
			else if inpcR {
				if grounded and InputPressed(Verbs.R)
					instance_create(o_eff_generic_animation, x - 16, y, depth, {sprite_index: spr_eff_plat_land_dust, image_xscale: 1});
				pf_hmove += hacl;
				if pf_final_xchange >= pf_hmovemax
					pf_hmove = clamp(pf_hmove * hdcl, pf_hmovemax, pf_final_xchange);
			}
		}
	
		if fdcl or (!inpcL and !inpcR) or (inpcL and inpcR)
			pf_hmove *= hdcl;
		
		if pf_hmove != 0 // slope stuck-while-holding-direction fix
		and !grounded
		and x == xprevious
		and y == yprevious
		and place_meeting(x + pf_hmove, y + pf_final_ychange, player_array_collisions)
		and !place_meeting(x + pf_hmove, y - pf_final_ychange, player_array_collisions)
		and !place_meeting(x - pf_hmove, y + pf_final_ychange, player_array_collisions)
			pf_hmove *= hdcl;
	}
	else
		pf_hmove = 0;
	
	// Vertical jumping
	var keyIsInvertJumpAndAttack = false
	var verb_jump = keyIsInvertJumpAndAttack ? INPUT_VERB.SELECT : INPUT_VERB.CANCEL
	var verb_attack = keyIsInvertJumpAndAttack ? INPUT_VERB.CANCEL : INPUT_VERB.SELECT
	var keyJump = InputCheck(verb_jump)
	var keyJumpPressed = InputPressed(verb_jump)
	var keyAttack = InputCheck(verb_attack)
	var keyAttackPressed = InputPressed(verb_attack)
	if pf_AllowJumping {
		if grounded
			pf_airborn_jumps = 0;
		
		if pf__allow_airborn_jumps and keyJumpPressed and y > pf__airborn_jump_ylimit {
			grounded = true;
			pf_airborn_jumps ++;
		}
	
		if pf_final_ychange > 0 and (pf_jump_key_held_time < 5 or pf__allow_bhopping) and keyJump and collision_rectangle(bbox_left, bbox_top, bbox_right, bbox_bottom+15, player_array_collisions, true, true) {
			pf_auto_jump_next_land = true;
		}
		
		if pf_jumpstage == "grounded" and pf_auto_jump_next_land {
			pf_jump_key_held_time = 0;
			keyJumpPressed = true;
			pf_auto_jump_next_land = false;
		}
	
		if !pf__canjump {
	        keyJump = 0; 
	        keyJumpPressed = 0;
	    }
	
		if keyJumpPressed
	        pf_jumpbuffer = 4;
	    else 
	        pf_jumpbuffer = max(pf_jumpbuffer - 1, 0);
	
		if grounded {
			if pf_airtime > pf__airmintime and o_fader.image_alpha == 0 && pf_jumpstage == "falling" {
	            instance_create(o_eff_generic_animation, x - 16, y, depth, {sprite_index: spr_eff_plat_land_dust, image_xscale: 1});
	            instance_create(o_eff_generic_animation, x + 16, y, depth, {sprite_index: spr_eff_plat_land_dust, image_xscale: -1});
	            if (pf_hmove <= 0.1 and pf_hmove >= -0.1) and pf_attacktime == 0 and pf_airborn_jumps == 0 {
	                audio_play(snd_noise, , , 1.2);
		            pf_land = 8;
				}
			}
			pf_jumpstage = "grounded";
			pf_vspeed = 0;
			pf_airtime = 0;
			pf_coyotetime = pf__coyotetimemax;
		}
		else {
			pf_airtime ++;
			if pf_jumpstage == "grounded"
				pf_jumpstage = "falling";
		}
	
		var release_jump = false;
		
		if (!keyJump and pf_airtime >= pf__coyotetimemax)
		or ceilded
		{
	        release_jump = true; 
	        pf_airtime = max(pf_airtime, pf__coyotetimemax);
	    }
	
		if !pf_jumpbuffer
		and pf_squattime <= 0
		and (!grounded and pf_coyotetime > 0) 
	        pf_coyotetime --;
		
		if keyJump
		{
			pf_jump_key_held_time ++;
		
			if pf_attacktime > 0
				pf_jump_key_held_time = 0;
        
			if pf_jump_key_held_time < 4
			and (grounded or (pf_coyotetime > 0 and pf_vspeed > -1))
			and !pf_attacktime > 0
			and !pf_hurt
			{
			    pf_squattime = max(pf_squattime + 1, 1);
			    pf_jumpbuffer = 0;
				if pf_squattime > pf__squattimemax
				{
					pf_squattime = 0;
					pf_coyotetime = 0;
					if !ceilded
					{
		                y -= 1; 
		                pf_vspeed = -pf__jumpheight; 
		                pf_jumpstage = "jumping";
						pf_auto_jump_next_land = false;
		                audio_play(snd_ui_cancel_small, , , 1.5);
						if place_meeting(x, y, o_dev_plat_zone_slopejumppush)
						if plf_WinningSensor == "A" {
							pf_forceX += pf__jumpheight
						}
						else if plf_WinningSensor == "B" {
							pf_forceX -= pf__jumpheight
						}
		            }
				}
			}
			else
				pf_squattime = 0;
		}
		else
		{
			pf_jump_key_held_time = 0;
			if (pf_jumpstage == "jumping" and pf_airtime > pf__airmintime) {
				release_jump = true;
				pf_jumpstage = "falling";
			}
		}
    
		if (pf_vspeed < 0 or hitstop_timer > 0)
		and release_jump
		and !pf_hurt
			pf_vspeed *= 0.5;
	
		if array_contains(["jumping", "falling"], pf_jumpstage)
		and !grounded
		and pf_airtime > pf__airmintime {
			pf_vspeed += pf_currentgravity;
		}
	
		pf_vspeed = clamp(pf_vspeed, -pf__jumpheight, pf__fallmax);
	}
	else
		pf_vspeed = 0
	
	// Locomote
	pf_final_xchange = pf_hmove
	pf_final_ychange = pf_vspeed
	if pf_final_ychange > min(plf_SensorA_dist, plf_SensorB_dist)
		pf_final_ychange = min(plf_SensorA_dist, plf_SensorB_dist);
	var can_slopeandstick = grounded and place_meeting(xprevious, y+4, player_array_collisions)
	var highstep = place_meeting(x, y, o_dev_plat_zone_highstep)
	player_locomote_and_collide_except(
		pm_override__colo						 != pointer_null ? pm_override__colo					  :    player_array_collisions,
		pm_override__xcep						 != pointer_null ? pm_override__xcep					  :    player_array_exceptions,
		pm_override_StepSpeed					 != pointer_null ? pm_override_StepSpeed				  :    4,
		pm_override_SpeedMultipliers			 != pointer_null ? pm_override_SpeedMultipliers			  :    undefined,
		pm_override_DoCalculateActorDirection  	 != pointer_null ? pm_override_DoCalculateActorDirection  :    false,
		pm_override_Yaw						  	 != pointer_null ? pm_override_Yaw						  :    270 + 0,
		pm_override_OverrideAttemptX			 != pointer_null ? pm_override_OverrideAttemptX			  :    (pf_hurt ? 0 : pf_final_xchange),
		pm_override_OverrideAttemptY			 != pointer_null ? pm_override_OverrideAttemptY			  :    pf_final_ychange,
		pm_override_AddAttemptX				  	 != pointer_null ? pm_override_AddAttemptX				  :    [pf_forceX],
		pm_override_AddAttemptY				  	 != pointer_null ? pm_override_AddAttemptY				  :    [pf_forceY],
		pm_override_SlopeIterationsX			 != pointer_null ? pm_override_SlopeIterationsX			  :    (can_slopeandstick ? (highstep ? 64 : 18) : 0),
		pm_override_SlopeIterationsY			 != pointer_null ? pm_override_SlopeIterationsY			  :    undefined,
		pm_override_StickIterations			  	 != pointer_null ? pm_override_StickIterations			  :    {U : 0, D : can_slopeandstick ? (highstep ? 64 : 18) : 0, L : 0, R : 0},
		pm_override_DoCircularize			  	 != pointer_null ? pm_override_DoCircularize			  :    false,
		pm_override_SlowIntoWalls			  	 != pointer_null ? pm_override_SlowIntoWalls			  :    false,
		pm_override_PositionRounding			 != pointer_null ? pm_override_PositionRounding			  :    (place_meeting(x, y + 4, o_eff_ralseihang) ? -1 : undefined),
		pm_override_SuppressHorizontalInput	  	 != pointer_null ? pm_override_SuppressHorizontalInput	  :    true,
		pm_override_SuppressVerticalInput	  	 != pointer_null ? pm_override_SuppressVerticalInput	  :    true,
		pm_override_RestrictXBasedOnPreviousY  	 != pointer_null ? pm_override_RestrictXBasedOnPreviousY  :    true,
		pm_override_RestrictYBasedOnPreviousX  	 != pointer_null ? pm_override_RestrictYBasedOnPreviousX  :    false,
		pm_override_Verbs					  	 != pointer_null ? pm_override_Verbs					  :	   undefined,
		pm_override_ForcedKeys				  	 != pointer_null ? pm_override_ForcedKeys				  :    undefined
	);
	
	// downcrouch-activating
	if pf_downcrouch_cooldown == 0
	and global.allow_climbing_and_sliding_while_platforming
	and grounded
	and InputCheck(INPUT_VERB.DOWN) {
		var checkarray = [o_trigger_slide];
		if climb_get_enabled()
			array_push(checkarray, o_dev_climb_auto);
		var reach = 6
		var check = instance_place(x, y + reach, checkarray)
		if check
		{
			y += reach;
			pf_downcrouch_cooldown = 8;
			if bbox_left < check.bbox_left
				animate(x, x - bbox_left + check.bbox_left, 4, "linear", self, "x");
			else if bbox_right > check.bbox_right
				animate(x, check.bbox_right - (bbox_right - x), 4, "linear", self, "x");
		}
	}
	pf_downcrouch_cooldown = max(pf_downcrouch_cooldown-1, 0);
	
	// Force-momentum slowing
	pf_forceX = increment_towards(pf_forceX, 0, pf_currentgravity);
	pf_forceY = increment_towards(pf_forceY, 0, pf_currentgravity);
	
	// Direction
	if pf_final_xchange == 0 {
		if InputCheck(INPUT_VERB.UP) 
            dir = DIR.UP;
		if InputCheck(INPUT_VERB.DOWN) 
            dir = DIR.DOWN;
	}
	if pf_final_xchange < 0 {
        pf_dir = DIR.LEFT; 
        dir = pf_dir;
    }
	if pf_final_xchange > 0 {
        pf_dir = DIR.RIGHT; 
        dir = pf_dir;
    }
    
    if pf_land > 0
        pf_land --;
	
	// Set moving
	moving = false;
	var _dv = 1.902
	if /*inpcL or inpcR or*/ !(pf_final_xchange < _dv and pf_final_xchange > -_dv) or pf_final_ychange != 0 or !grounded {
        moving = true;
    }
	
	// Animate
    pf_grounded = grounded;
    actor_platforming_animate(pf_final_xchange, pf_final_ychange, pf_dir);
	
	// Combat
	if pf_attack_airslash_buffer > 0
	or pf_hurt
	or pf_noslashingtime
		keyAttackPressed = false;
	
	if pf_grounded == false {
		keyAttack = keyAttackPressed;
		if keyAttackPressed
			pf_attack_airslash_buffer = pf__attack_airslash_buffer_max;
	}
	
	if pf_hurt
	or pf_noslashingtime
		keyAttack = false;
	
	if keyAttack
		pf_attack_key_hold_buffer = 4;
	else
		pf_attack_key_hold_buffer = max(pf_attack_key_hold_buffer - 1, 0);
	
	if pf_attack_key_hold_buffer
		pf_attackkeyheldtime++;
	else
		pf_attackkeyheldtime = 0;
	
	if (pf_attackkeyheldtime > 0 and pf_attackkeyheldtime < 4) or pf_attacktime > 0
		pf_attacktime += pf__attackaddtime;
	
	if pf_attacktime > 0 or pf_attacking {
		var store_landingslash = false
		if grounded and (pf_attacking and pf_attacktype == 2) {
			pf_attacktime = 0;
			pf_attacking = false;
			InputVerbConsume(keyIsInvertJumpAndAttack ? INPUT_VERB.CANCEL : INPUT_VERB.SELECT);
			pf_jump_key_held_time = 0;
			pf_attack_key_hold_buffer = 0;
		}
		else if grounded {
			actor_platforming_combat_npointex(s_plat_slash_ground, s_plat_slash_ground_hbx, s_plat_slash_ground_fg, s_plat_slash_npoints_ground, pf_attack_key_hold_buffer, keyAttackPressed, keyJumpPressed);
			pf_attacktype = 1;
		}
		else {
			actor_platforming_combat_npointex(s_plat_slash_air, s_plat_slash_air_hbx, s_plat_slash_air_fg, s_plat_slash_npoints_air, pf_attack_key_hold_buffer, keyAttackPressed, keyJumpPressed);
			pf_attacktype = 2;
		}
		
		if pf_attacktime == 0
			pf_attacking = false;
	}
	
	pf_attacktypeprev = pf_attacktype;
	pf_attack_airslash_buffer = max(pf_attack_airslash_buffer-1, 0);
	pf_noslashingtime = max(pf_noslashingtime-1, 0);
	if pf_grounded
		pf_grounded_time ++;
	else
		pf_grounded_time = -1;
		
	// Plataction
	if !sliding
	and !variable_instance_exists(self, "___warping")
	and global.allow_open_plataction
	and InputPressed(INPUT_VERB.SPECIAL)
	{
		audio_play(snd_spearrise);
		instance_create(o_ui_plat_action);
	}
}

function actor_platforming_animate(_dx, _dy, _dir) {
	if s_override exit
	
    var turn_anim_len = 6;
    
    image_xscale = (_dir == DIR.RIGHT ? 1 : -1);
    image_speed = 1;
    
    if pf_xscale_prev != image_xscale && pf_turn_timer == 0
        pf_turn_timer = turn_anim_len;
    
	if is_player and pf_hurt {
		sprite_index = pf_grounded ? s_plat_hurt_ground : s_plat_hurt_air;
	}
	else if pf_airtime <= 1 and pf_jumpstage == "jumping" {
        sprite_index = s_plat_land;
        image_index = 0;
	}
    else if !pf_grounded {
        if _dy < 0
            sprite_index = s_plat_jump_up;
        else if _dy >= 0 
            sprite_index = s_plat_jump_down;
    }
    else if pf_land > 0 || pf_land_visual > 0 {
        sprite_index = s_plat_land;
        image_index = ((image_number - 1) * pf_land/4) - 1;
    }
    else if !(_dx < 1 and _dx > -1) {
        if pf_turn_timer > 0 {
            sprite_index = s_plat_turn;
            image_index = (1 - pf_turn_timer/turn_anim_len) * (sprite_get_number(s_plat_turn) - 1);
            image_speed = 0;
        }
        else
            sprite_index = s_plat_run;
    }
    else if (sprite_index == s_plat_run || sprite_index == s_plat_turn) {
        sprite_index = s_plat_run_stop;
        image_index = 0;
        queued_sprite = s_plat_idle;
    }
    else if sprite_index != s_plat_run_stop
        sprite_index = s_plat_idle;
    
    pf_xscale_prev = image_xscale;
    if pf_turn_timer > 0
        pf_turn_timer --;
	
	// ExampleDoCheapSlopePartyTilting
	if pf_ExampleDoCheapSlopePartyTilting and pf_grounded /*and instance_place(x, y, o_dev_plat_zone_highstep)*/ {
		var pd = round_p(point_direction(bbox_left, plf_SensorA_dist, bbox_right, plf_SensorB_dist), 2)
		var ainc = 10
		var pinc = 5
		if point_distance(0, plf_SensorA_dist, 0, plf_SensorB_dist) < 1 {
			angleoff = angle_step_towards(angleoff, 0, ainc)
			yoff = increment_towards(yoff, 0, pinc)
			xoff = increment_towards(xoff, 0, pinc)
		}
		else {
			
			var _r = angle_is_between(angleoff, 90, -90, -1)
			var amt = angle_difference(angleoff, _r ? 0 : 180)/90
			angleoff = angle_step_towards(angleoff, pd, ainc)
			yoff = increment_towards(yoff, 14 * abs(amt), pinc)
			xoff = increment_towards(xoff, 0, pinc)
			//yoff = increment_towards(yoff, lerp(0, 10, abs(amt)), pspd)
			//xoff = increment_towards(xoff, lerp(0, _r ? 14 : -14, abs(amt)), pspd)
			//var tw = point_distance(bbox_left, 0, bbox_right, 0) / 2
			//var tl = point_distance(x, 0, lengthdir_x(tw, 180), 0)
			//var tr = point_distance(x, 0, lengthdir_x(tw, 0), 0)
			//yoff = increment_towards(yoff, _r ? tr : tl, pspd)
		}
	

	} else {//
		angleoff = angle_step_towards(angleoff, 0, 4)
		yoff = increment_towards(yoff, 0, 1)
		xoff = increment_towards(xoff, 0, 1)
	}
	
	if sprite_index == s_plat_idle and InputCheck(INPUT_VERB.DOWN)
		sprite_index = s_plat_crouch;
}

function actor_platforming_combat_npointex(_sprite, _hbxsprite, _fgsprite, _npoints_array, _keyAttackBuffer, _keyAttackPressed, _keyJumpPressed) { // 
	var tempsprite = sprite_index;
	var tempimage = image_index;
	sprite_index = _sprite;
    
	pf_attacking = true;
    
	for (var i = 0; i < array_length(_npoints_array); i ++) {
		if _npoints_array[i][0] == snd_ultraswing and pf_attacktime < _npoints_array[i][1] and ((!pf_grounded) or (pf_attacktype == 1 and pf_grounded_time < 4 and _keyAttackPressed)) {
			pf_attacktime = _npoints_array[i][1]
			pf_attackkeyheldtime = 0;
		}
		image_index = clamp(pf_attacktime, 0, sprite_get_number(sprite_index) - 1);
        
		for (var j = 1; j < array_length(_npoints_array[i]); j ++) {
			if (array_contains([floor(image_index)], _npoints_array[i][j])
				and !_keyAttackBuffer
				or (pf_attacktype != pf_attacktypeprev)
			)
			or (pf_attacktime >= sprite_get_number(sprite_index) - 1) 
            {
				pf_attacktime = 0;
				sprite_index = tempsprite;
				image_index = tempimage;
			}
			else if floor(image_index) == _npoints_array[i][j] and _keyAttackBuffer and image_index < floor(image_index) + pf__attackaddtime {
				if _npoints_array[i][0] != "nul"
					audio_play(_npoints_array[i][0], , , array_contains([snd_heavyswing, snd_ultraswing], _npoints_array[i][0]) ? 1.1 : 1);
				
				var potential_slashables = ds_list_create();
                collision_rectangle_list(x - (pf_dir == DIR.LEFT ? 30 : 10), y+10, x + (pf_dir == DIR.RIGHT ? 30 : 10), y-50, pf_slashable_objects, true, true, potential_slashables, false);
                
				if ds_list_size(potential_slashables) > 0 {
					pf_slashed_objects = potential_slashables;
					var do_slash_sound = false
					var try_hit_stop = 0
					for (var l = 0; l < ds_list_size(potential_slashables); l++) {
						var m = potential_slashables[|l]
						if variable_instance_exists(m, "play_slash_sound")
						and m.play_slash_sound {
							do_slash_sound = true;
							l = 99999
						}
						if variable_instance_exists(m, "hit_stop_frames") {
						if m.hit_stop_frames {
						if m.hit_stop_frames > 0 {
							try_hit_stop = max(try_hit_stop, m.hit_stop_frames)
						}}}
					}
					if do_slash_sound {
						audio_stop_sound(pf_impact_sfx);
						audio_play(pf_impact_sfx);
					}
					if try_hit_stop > 0 {
						___hitstop_timer_annex(try_hit_stop);
					}
				}
				
				var inst_linger = instance_create(o_eff_plat_slash_linger, -999, -999, -4000);
                inst_linger.target = id;
                inst_linger.sprite_index = _fgsprite;
                inst_linger.image_xscale = image_xscale;
                inst_linger.image_yscale = image_yscale;
                inst_linger.image_index = image_index;
                inst_linger.image_speed = 0;
			}
		}
	}
}