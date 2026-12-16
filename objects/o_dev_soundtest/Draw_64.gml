event_inherited()

var _bx = 320-70
var _by = 10

var txt = ""
draw_set_font(loc_font("main"))
draw_set_color(c_white)

if _see_oggstreams {
	txt = ("global.oggstreams:\n" + string(ds_map_keys_to_array(global.oggstreams)))
	draw_set_colour(merge_color(c_white, c_blue, .5))
	draw_text_ext_transformed(_bx, _by, txt, 20, 280*2, .5, .5, 0)
	_by += string_height_ext(txt, 10, 280*2) + 5
}

txt = "[SPACEBAR] to toggle viewing active oggstreams."
+"\n[CTRL+UP] to pitch up played sounds."
+"\n[CTRL+DOWN] to pitch down played sounds."
+"\n[CTRL+SPACEBAR] to reset the pitch."
+"\n[ALT] to stop the currently playing sound."
//+"\n[CTRL+ALT+PERIOD] to toggle stopping the last sound. (WARNING: LOUD)"
draw_set_colour(merge_color(c_aqua, c_blue, .5))
draw_text_transformed(_bx, _by, txt, 1, 1, 0)
_by += string_height_ext(txt, 10, 280) + 26

if (category < 0 or selection < 0 or category > array_length(display_list) - 1 or selection > array_length(display_list[category].items) - 1) exit
var hovered_item = display_list[category].items[selection]
if !is_undefined(hovered_item) {
	txt = _item_name(hovered_item)
	if string_contains("/", txt)
		txt = string_insert("\n", txt, string_last_pos("/", txt) + 1)
	draw_set_colour(c_white)
	draw_text_ext_transformed_colour(_bx, _by, txt, 20, 280, 1, 1, 0, c_white, c_white, c_lime, c_lime, 1)
	_by += string_height_ext(txt, 10, 280) + 16
}
draw_set_colour(c_white)
draw_set_alpha(1)