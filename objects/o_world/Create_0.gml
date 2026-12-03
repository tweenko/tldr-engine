frames = 0
volume_sfx = 1
volume_bgm = 1
volume_master = .6

window_scale = 1;
window_border_scale = 1;
fullscreen_scale = 1;

sound_on_frame = -1
save_settings = true

allow_incompatible_saves = false

last_room = -1;

global.temp_choice = 0
global.typer_chars = {}
global.simplify_vfx = false
global.current_light = c_white
global.console = false
global.current_cutscene = noone

global.time = 0
global.memories = {}
global.room_name = ""
global.menu_page = 0

global.player_moveable_global = true
global.border_mode = BORDER_MODE.OFF
global.console_enabled = true

global.always_allow_climbing = false
global.always_allow_platswapping = false
global.array_of_items_that_grant_climbing = [item_key_claimbclaws]
global.array_of_items_that_grant_platswapping = [item_key_petalfeather]
global.climbing_enabled = function() {
	var has_item = false
	for (var i = 0; i < array_length(global.array_of_items_that_grant_climbing); i ++) {
		if item_inventory_contains(global.array_of_items_that_grant_climbing[i])
			has_item = true;
	}
    return (has_item or global.always_allow_climbing);
}
global.platswapping_enabled = function() {
	var has_item = false
	for (var i = 0; i < array_length(global.array_of_items_that_grant_platswapping); i ++) {
		if item_inventory_contains(global.array_of_items_that_grant_platswapping[i])
			has_item = true;
	}
    return (has_item or global.always_allow_platswapping);
}
global.allow_climbing_and_sliding_while_platforming = false

global.party_limit = 3 // set to undefined for unlimited party members
global.slide_speed = 5
global.slide_speed_plat = 7
global.ow_dodge_inv = 40;

{ // emmiters
	emitter_sfx = audio_emitter_create();
	bus_sfx = audio_bus_create();
	audio_emitter_bus(emitter_sfx, bus_sfx);

	emitter_bgm = audio_emitter_create();
	bus_bgm = audio_bus_create();
	audio_emitter_bus(emitter_bgm, bus_bgm);
    
    // effects
    eff_reverb = audio_effect_create(AudioEffectType.Reverb1);
    eff_reverb.size = 0.7;
    eff_reverb.mix = 0.5
}
{ // settings
    save_settings_init()
    
    save_entry("SAVE_SLOT", 0, 
        function(_raw_data) { global.save_slot = _raw_data; }, 
        function() { return global.save_slot; }, 
        global.save_settings_recording, global.settings
    );
    
    save_entry("VOLUME_SFX", volume_sfx, 
        function(_raw) { 
            o_world.volume_sfx = _raw;
            audio_emitter_gain(o_world.emitter_sfx, _raw); 
        },
        function() { return o_world.volume_sfx; },
        global.save_settings_recording, global.settings
    );
    save_entry("VOLUME_BGM", volume_bgm, 
        function(_raw) { 
            o_world.volume_bgm = _raw;
            audio_emitter_gain(o_world.emitter_bgm, _raw); 
        },
        function() { return o_world.volume_bgm; },
        global.save_settings_recording, global.settings
    );
    save_entry("VOLUME_MASTER", volume_master, 
        function(_raw) { 
            o_world.volume_master = _raw;
            audio_master_gain(_raw); 
        },
        function() { return o_world.volume_master; },
        global.save_settings_recording, global.settings
    );
    
    save_entry("SIMPLIFY_VFX", false,,, global.save_settings_recording, global.settings)
    save_entry("AUTO_RUN", false,,, global.save_settings_recording, global.settings)
    
    save_entry("CONTROLS_KEY", undefined, 
        function(_raw) { 
            if is_struct(_raw)
                InputBindingsImport(false, _raw); 
        },
        function() { return InputBindingsExport(false); },
        global.save_settings_recording, global.settings
    )
    save_entry("CONTROLS_GP", undefined, 
        function(_raw) { 
            if is_struct(_raw)
                InputBindingsImport(true, _raw); 
        },
        function() { return InputBindingsExport(true); },
        global.save_settings_recording, global.settings
    )
    
    save_entry("LANG", "en", 
        function(_raw) { global.loc_lang = _raw; },
        function() { return global.loc_lang; },
        global.save_settings_recording, global.settings
    )
    save_entry("VERSION_SAVED", GAME_VERSION,, function() { return GAME_VERSION; }, global.save_settings_recording, global.settings)
    save_entry("BORDER_MODE", global.border_mode, 
        function(_raw) { global.border_mode = _raw; },
        function() { return global.border_mode; },
        global.save_settings_recording, global.settings
    )
    
    save_settings_load()
    if struct_exists(global.settings, "LANG")
        loc_load(global.settings.LANG)
}

// set up the inventory
global.items = [];
global.key_items = [];
global.weapons = array_create(item_get_maxcount(ITEM_TYPE.WEAPON), undefined);
global.armors = array_create(item_get_maxcount(ITEM_TYPE.WEAPON), undefined);

global.recruits = []
global.recruits_lost = []

global.storage_pages = 2;
global.storage = array_create(item_get_maxcount(ITEM_TYPE.STORAGE), undefined)

global.lw_items = []
global.lw_weapon = undefined
global.lw_armor = undefined

// chapter options
global.registered_chapters = [
	new chapter_option("chapter_1", spr_ui_chs_ch1, snd_ui_scary, 1, room_ex_dforest, o_intro_none, o_intro_none,, SAVE_SELECT_THEME.OMINOUS),
	new chapter_option("chapter_2", spr_ui_chs_ch2, snd_chs_ch2, 2, room_ex_city, o_intro_ch2_firstrun, o_intro_ch2_midgame),
	new chapter_option("chapter_3", spr_ui_chs_ch3, snd_chs_ch3, 3, room_test_main,o_intro_ch3_firstrun, o_intro_ch3_midgame,,,,,spr_ui_chs_ch3_completed),
	new chapter_option("chapter_4", spr_ui_chs_ch4, snd_chs_ch4, 4, room_ex_church, o_intro_ch4_firstrun, o_intro_ch4_midgame, o_intro_legend_neo),
	new chapter_option("chapter_5", spr_ui_chs_ch5, snd_chs_ch5, 5, room_test_main, o_intro_ch5, o_intro_ch5, o_intro_legend_neo),
	-1,
	-1,
]