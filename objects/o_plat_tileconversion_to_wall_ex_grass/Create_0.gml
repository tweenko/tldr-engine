event_inherited();

tc__saved_sprite_index = sprite_index
tc__saved_x            = x
tc__saved_y            = y
tc__saved_image_xscale = image_xscale
tc__saved_image_yscale = image_yscale

tc__reset_params_from_saved = function(){
	sprite_index = tc__saved_sprite_index
	x            = tc__saved_x	
	y            = tc__saved_y	
	image_xscale = tc__saved_image_xscale	
	image_yscale = tc__saved_image_yscale
}

var sw = sprite_get_width(tc__saved_sprite_index)  // the tileconversion sprite width should always be the same as the tile size.
var sh = sprite_get_height(tc__saved_sprite_index)

var failure = false
if image_xscale == 0
or string_ends_with(string(sprite_index), "_bt0") and image_yscale == 0
{
	failure = true
	instance_destroy()
}
if failure exit

tc_floor_params = 0
if !string_ends_with(string(sprite_index), "_bt0") {
	sprite_index    = spr_default_alt_1
	y			    = y - (sh * image_yscale)
	image_yscale    = ((sh - sw) / sw)
	tc_floor_params = __generate_sprite_from_layers(TC_convert_layers)
}
tc__reset_params_from_saved()

tc_wall_params = 0
if tc__saved_image_yscale >= 1 {
	sprite_index   = spr_default_alt_1
	y			   = y - (sh * image_yscale) + (sh - sw)
	image_yscale   = (((sh * image_yscale) - (sh - sw)) / sw)
	tc_wall_params = __generate_sprite_from_layers(TC_convert_layers)
}
tc__reset_params_from_saved()

if !failure and (tc_floor_params != 0 or tc_wall_params != 0) {
	
	
	if tc_wall_params != 0
		sprite_index = tc_wall_params[0]
	else {
		sprite_index = tc_floor_params != 0 ? tc_floor_params[0] : spr_default_alt_1
		do_draw_wall = false
	}
	
	if tc_floor_params != 0
		floor_sprite = tc_floor_params[0]
	else
		floor_drawer = "dont"
		
	if string_ends_with(string_delete(string(sprite_index), -1, 1), "_bt")
	or string_ends_with(string_delete(string(sprite_index), -1, 2), "_bt")
		floor_backlength_in_tiles = real(string_copy(string(sprite_index), string_length(string(sprite_index)), 1))
	
	x = tc_wall_params != 0 ? tc_wall_params[2] : tc_floor_params[2]
	y = tc_wall_params != 0 ? tc_wall_params[3] : tc_floor_params[3] + tc_floor_params[7]
	image_xscale = 1
	image_yscale = 1
	xstart = x
	ystart = y
	xprevious = x
	yprevious = y
}
else {
	instance_destroy()
	show_debug_message("Warning: o_plat_wall_from_tiles conversion failure! Room: " + room_get_name(room) + " Instance: " + string(self))
}

