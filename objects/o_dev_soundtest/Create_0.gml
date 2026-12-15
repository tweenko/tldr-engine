// Inherit the parent event
event_inherited();

_saved_bgm_volume = o_world.volume_bgm
if o_world.volume_bgm != 0 {
	o_world.volume_bgm = 0
	audio_emitter_gain(o_world.emitter_bgm, o_world.volume_bgm)
	o_console.log_text($"BGM's volume set to {o_world.volume_bgm} because Sound Test was opened", c_orange)
}
_current_sound = noone
_do_stop_sound_when_play_new_sound = true
_play_pitch = 1
_see_astreams = false

var all_ogg_filepaths = __get_all_ogg_filepaths()
item_list = audio_group_get_assets(audiogroup_default)
item_list = array_concat(all_ogg_filepaths, item_list)

_select = function(_item) {
	if _do_stop_sound_when_play_new_sound {
		if is_string(_current_sound)
			astream_destroy(_current_sound);
		else if audio_is_playing(_current_sound)
			audio_stop_sound(_current_sound);
		
	}
	_current_sound = _item;
	audio_play(_current_sound, undefined, undefined, _play_pitch);
}
_item_name = function(_item) {
    return is_string(_item) ? _item : audio_get_name(_item)
}

item_categories = []

var tags_ignore = [];
var unique_tags = [];
var unique_filepaths = [];
for (var i = 0; i < array_length(item_list); i ++) {
	var tags = [];
	var filepaths = [];
	if !is_string(item_list[i])
		tags = array_concat(tags, asset_get_tags(item_list[i], asset_sound));
	else if is_string(item_list[i]) and string_contains("/", item_list[i]){
		var last_slash_pos = string_last_pos("/", item_list[i]);
		var path_name = string_delete(item_list[i], last_slash_pos + 1, 999);
		array_push(filepaths, path_name);
	}
    for (var j = 0; j < array_length(filepaths); j ++) {
        if !array_contains(unique_filepaths, filepaths[j])
            array_push(unique_filepaths, filepaths[j]);
    }
    for (var j = 0; j < array_length(tags); j ++) {
        if !array_contains(unique_tags, tags[j])
		and !array_contains(tags_ignore, tags[j])
            array_push(unique_tags, tags[j]);
    }
}
var unique_filepaths_reversed = array_reverse(unique_filepaths)
var already_sorted_filepath_items = []
for (var i = 0; i < array_length(unique_filepaths_reversed); i ++) {
	var filepath_items = []
    for (var j = 0; j < array_length(all_ogg_filepaths); j ++) {
		if string_contains(unique_filepaths_reversed[i], all_ogg_filepaths[j]) and !array_contains(already_sorted_filepath_items, all_ogg_filepaths[j]){
			array_push(filepath_items, all_ogg_filepaths[j])
			array_push(already_sorted_filepath_items, all_ogg_filepaths[j])
		}
    }
    array_push(item_categories, new _item_category(unique_filepaths_reversed[i], filepath_items));
}

for (var i = 0; i < array_length(unique_tags); i ++) {
    array_push(item_categories, new _item_category(unique_tags[i], tag_get_asset_ids(unique_tags[i], asset_sound)));
}

item_blocked = []
// Playing music that's already playing in the overworld will stop that music when the sound test
// is closed, so, it's added to the item block list to prevent that.
//
// Also, we block any files that don't exists, if the item is a filename string.
for (var i = 0; i < array_length(item_list); i ++) { 
	if (!is_string(item_list[i]) and audio_is_playing(item_list[i]))
	or (is_string(item_list[i]) and !file_exists(item_list[i]))
		array_push(item_blocked, item_list[i])
}

_sort_items();

_hook_category_text_beforedraw = function(dl_name, yy) {
	if string_ends_with(dl_name, "/")
		draw_sprite_ext(spr_ui_folder_icon, 0, 25 - 3, yy - scroll + 5, 1, 1, 0, draw_get_color(), draw_get_alpha());
}
_hook_item_text_beforedraw = function(i_name, dl_name, yy) {
	if !array_contains(item_blocked, i_name) and !array_contains(item_blocked, asset_get_index(i_name))
	and astream_exists(i_name)
		draw_set_color(merge_color_squared(c_fuchsia, c_orange, .5));
}