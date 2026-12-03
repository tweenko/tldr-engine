function string_to_color(color_string){
	switch color_string {
		case "c_red":
        case "red":
		case "r":
			return c_red
		case "c_blue":
		case "blue":
		case "b":
			return c_blue
		case "c_yellow":
		case "yellow":
		case "y":
			return c_yellow
		case "c_lime":
		case "lime":
		case "g":
			return c_lime
		case "c_black":
		case "black":
			return c_black
		case "c_dkgray":
		case "dkgray":
			return c_dkgray
		case "c_gray":
		case "gray":
			return c_gray
		case "c_silver":
		case "silver":
			return c_silver
        case "c_orange":
        case "orange":
            return c_orange
		default:
			return c_white
	}
}
function color_to_string(color){
	var cc = merge_color(c_aqua, c_blue, 0.3)
    
	switch color {
		case c_red:
			return "c_red"
		case c_blue:
			return "c_blue"
		case c_green:
			return "c_green"
		case c_yellow:
			return "c_yellow"
		case c_lime:
			return "c_lime"
		case c_black:
			return "c_black"
		case cc:
			return "tired_aqua"
		default:
			return "c_white"
	}
}

/// @desc converts `Enum.DIR` to `String`
/// @arg {Enum.DIR} dir the direction to convert
/// @arg {Bool} capitalize whether the result should be capitalized. off by default
/// @return {String}
function dir_to_string(dir, capitalize = false) {
    var ret = "Down"
    
    switch (dir) {
        case DIR.UP:
            ret = "Up"
            break
        case DIR.RIGHT:
            ret = "Right"
            break
        case DIR.DOWN:
            ret = "Down"
            break
        case DIR.LEFT:
            ret = "Left"
            break
    }
    
    if !capitalize
        ret = string_lower(ret)
    return ret
}

///@desc draws the deltarune dialogue box
function ui_dialoguebox_create(xx, yy, width, height, world = global.world){
	var frame = (o_world.frames/10) % 8
	if world == WORLD_TYPE.DARK {
		draw_sprite_ext(spr_pixel, 0, xx + 12, yy + 12, width - 24, height - 24, 0, c_black, 1);
        
		draw_sprite_ext(spr_ui_dkbox_top, 0, xx + 16, yy, width - 32, 2, 0, c_white, 1)
		draw_sprite_ext(spr_ui_dkbox_top, 0, xx + 16, yy + height, width - 32, -2, 0, c_white, 1)
		draw_sprite_ext(spr_ui_dkbox_left, 0, xx, yy + 16, 2, height - 32, 0, c_white, 1)
		draw_sprite_ext(spr_ui_dkbox_left, 0, xx + width, yy + 16, -2, height - 32, 0, c_white, 1)
        
		draw_sprite_ext(spr_ui_dkbox_corner, frame, xx, yy, 2, 2, 0, c_white, 1)
		draw_sprite_ext(spr_ui_dkbox_corner, frame, xx + width, yy, -2, 2, 0, c_white, 1)
		draw_sprite_ext(spr_ui_dkbox_corner, frame, xx, yy + height, 2, -2, 0, c_white, 1)
		draw_sprite_ext(spr_ui_dkbox_corner, frame, xx + width, yy + height, -2, -2, 0, c_white, 1)
	}
	else {
		draw_sprite_ext(spr_pixel, 0, xx, yy, width, height, 0, c_white, 1);
		draw_sprite_ext(spr_pixel, 0, xx + 6, yy + 6, width - 12, height - 12, 0, c_black, 1);
	}
}

/// @ignore
/// @desc ripped from deltarune code. don't use this.
/// @param {real} alpha - The alpha transparency of the tiles (0 to 1).
function draw_sprite_tiled_area(sprite, subimg, xx, yy, x1, y1, x2, y2, xscale, yscale, blend, alpha) {
    var sw = sprite_get_width(sprite) * xscale;
    var sh = sprite_get_height(sprite) * yscale;

    // Normalize offsets
    var start_x = x1 - ((x1 - xx) % sw);
    var start_y = y1 - ((y1 - yy) % sh);

    for (var i = start_x; i < x2; i += sw) {
        for (var j = start_y; j < y2; j += sh) {
            var left = 0;
            var top = 0;
            var width = sw;
            var height = sh;

            // Clip left edge
            if (i < x1) {
                left = (x1 - i) / xscale;
                width -= (x1 - i);
            }
            if (j < y1) {
                top = (y1 - j) / yscale;
                height -= (y1 - j);
            }

            // Clip right edge
            if (i + width > x2) {
                width -= (i + width - x2);
            }
            if (j + height > y2) {
                height -= (j + height - y2);
            }

            draw_sprite_part_ext(sprite, subimg, left, top, width / xscale, height / yscale, i + left * xscale, j + top * yscale, xscale, yscale, blend, alpha);
        }
    }
}
/// @ignore
/// @desc ripped from deltarune code. don't use this.
function draw_sprite_part_parallax(sprite, image, xoff, yoff, alpha, xx = x, yy = y){
    var _mywidth = sprite_get_width(sprite)
    var _myheight = sprite_get_height(sprite)
	
    var _xoffset = xoff%_mywidth
    var _yoffset = yoff%_myheight
	
    if _xoffset<0 _xoffset+=_mywidth
    if _yoffset<0 _yoffset+=_myheight
	
    if _xoffset==0 && _yoffset==0
        draw_sprite_ext(sprite, image, xx, yy, 1, 1, 0, image_blend, alpha)
    else{
        draw_sprite_part_ext(sprite, image, 0, 0, (_mywidth - _xoffset), (_myheight - _yoffset), (xx + _xoffset), (yy + _yoffset), 1,1, image_blend, alpha)
        draw_sprite_part_ext(sprite, image, (_mywidth - _xoffset), (_myheight - _yoffset), _xoffset, _yoffset, xx, yy, 1, 1, image_blend, alpha)
        draw_sprite_part_ext(sprite, image, 0, (_myheight - _yoffset), (_mywidth - _xoffset), _yoffset, (xx + _xoffset), yy,1,1, image_blend, alpha)
        draw_sprite_part_ext(sprite, image, (_mywidth - _xoffset), 0, _xoffset, (_myheight - _yoffset), xx, (yy + _yoffset), 1,1, image_blend, alpha)
    }
}
/// @ignore
/// @desc ripped from deltarune code. don't use this.
function draw_sprite_part_parallax_scale(sprite, image, xoff, yoff, alpha, scale, xx = x,yy = y, xmax = -1, ymax = -1){
    var _mywidth = sprite_get_width(sprite)
    var _myheight = sprite_get_height(sprite)
	
    var _xoffset = xoff%_mywidth
    var _yoffset = yoff%_myheight
	
    if _xoffset<0 _xoffset+=_mywidth
    if _yoffset<0 _yoffset+=_myheight
	
    var _xmax = (xmax==-1 ? _mywidth * scale : xmax)
    var _ymax = (ymax==-1 ? _myheight * scale : ymax)
	
    if _xoffset==0 && _yoffset==0
        draw_sprite_ext(sprite, image, xx, yy, 1, 1, 0, image_blend, alpha)
    else{
        draw_sprite_part_ext(sprite, image, 0, 0, (_xmax - _xoffset), (_ymax - _yoffset), (xx + _xoffset * scale), (yy + _yoffset * scale), scale, scale, image_blend, alpha)
        draw_sprite_part_ext(sprite, image, (_mywidth - _xoffset), (_myheight - _yoffset), min(_xmax, _xoffset), min(_ymax, _yoffset), xx, yy, scale, scale, image_blend, alpha)
        draw_sprite_part_ext(sprite, image, 0, (_ymax - _yoffset), min(_xmax, (_xmax - _xoffset)), min(_ymax, _yoffset), (xx + _xoffset * scale), yy, scale, scale, image_blend, alpha)
        draw_sprite_part_ext(sprite, image, (_xmax - _xoffset), 0, min(_xmax, _xoffset), min(_ymax, (_ymax - _yoffset)), xx, (yy + _yoffset * scale), scale, scale, image_blend, alpha)
    }
}

/// @desc draws a scrollbar like in DELTARUNE using dots
function draw_scrollbar(_entry_number, _selection, _x, _y, _height = 135) {
    for (var i = 0; i < _entry_number; i ++) {
        if _height/_entry_number > 10
            draw_sprite_ext(spr_pixel, 0, _x - 1, _y + _height/_entry_number * i, 3, 3, 0, c_white, 1);
        
        if _selection == i
            draw_sprite_ext(spr_pixel, 0, _x - 4, _y - 4 + _height/_entry_number * i, 9, 9, 0, c_white, 1);
    }
}

function convert_leader_equipment() {
    var __equipment_items = [];
    
    var __weapon = party_getdata(global.party_names[0], "weapon")
    if !is_undefined(__weapon) && !is_undefined(__weapon.lw_counterpart)
        global.lw_weapon = __weapon.lw_counterpart
    
    // armor 1 priority
    var __armor_source = undefined;
    var __armor2 = party_getdata(global.party_names[0], "armor2")
    if !is_undefined(__armor2) && !is_undefined(__armor2.lw_counterpart) {
        global.lw_armor = __armor2.lw_counterpart;
        __armor_source = "armor2";
    }
    var __armor1 = party_getdata(global.party_names[0], "armor1")
    if !is_undefined(__armor1) && !is_undefined(__armor1.lw_counterpart) {
        global.lw_armor = __armor1.lw_counterpart;
        __armor_source = "armor1";
    }
    
    var __all_equipment = array_concat(global.weapons, global.armors);
    for (var i = 0; i < array_length(__all_equipment); i ++) {
        var _item = __all_equipment[i];
        
        if !is_struct(_item)
            continue;
        if struct_exists(_item, "convert_when_not_equipped") && _item.convert_when_not_equipped && !is_undefined(_item.lw_counterpart) {
            var newitem = new _item.lw_counterpart();
            newitem.type = ITEM_TYPE.LIGHT;
            array_push(__equipment_items, newitem);
        }
    }
    
    // create the constructors
    if !is_undefined(global.lw_weapon) && is_callable(global.lw_weapon) && !is_struct(global.lw_weapon) {
        global.lw_weapon = new global.lw_weapon()
        global.lw_weapon.type = ITEM_TYPE.WEAPON;
    }
    if !is_undefined(global.lw_armor) && is_callable(global.lw_armor) && !is_struct(global.lw_armor) {
        global.lw_armor = new global.lw_armor()
        global.lw_armor.type = ITEM_TYPE.ARMOR;
    }
    
    if global.world == WORLD_TYPE.LIGHT {
        for (var i = array_length(global.items)-1; i >= 0; i --) {
            if !is_undefined(global.items[i].lw_counterpart) {
                array_insert(global.lw_items, 0, new global.items[i].lw_counterpart())
                item_delete(i, ITEM_TYPE.CONSUMABLE)
            }
        }
        for (var i = array_length(global.key_items)-1; i >= 0; i --) {
            if !is_undefined(global.key_items[i].lw_counterpart) {
                array_insert(global.lw_items, 0, new global.key_items[i].lw_counterpart())
                item_delete(i, ITEM_TYPE.KEY)
            }
        }
        global.lw_items = array_concat(global.lw_items, __equipment_items);
    }
    else {
        for (var i = array_length(global.lw_items)-1; i >= 0; i --) {
            if !is_undefined(global.lw_items[i].dw_counterpart) {
                var newitem = new global.lw_items[i].dw_counterpart()
                
                if item_get_type(newitem) == ITEM_TYPE.WEAPON {
                    party_setdata(global.party_names[0], "weapon", newitem);
                    item_delete(i, ITEM_TYPE.LIGHT);
                }
                else if item_get_type(newitem) == ITEM_TYPE.ARMOR {
                    party_setdata(global.party_names[0], global.lw_items[i]._data.armor_source, newitem);
                    item_delete(i, ITEM_TYPE.LIGHT);
                }
                else {
                    array_insert(item_get_array(item_get_type(newitem)), 0, newitem)
                    item_delete(i, ITEM_TYPE.LIGHT)
                }
            }
        }
    }
}

function world_switch(world) {
    var wprevious = global.world
    global.world = world
    
    if wprevious != global.world
        convert_leader_equipment()
}

enum BUBBLE_RELATIVE {
    TO_ACTOR_BASE,
    TO_DEFAULT_POS,
}

/// @desc a function that creates a text typer and returns its instance
/// @arg {string|array<string>} text the text that the instance will print out. can be both an array that will be split by {p}{c} and a simple string
/// @arg {real} x the x position of the to be created text typer instance
/// @arg {real} y the y position of the to be created text typer instance
/// @arg {real} [depth] the depth of the to be created text typer instance
/// @arg {string} [prefix] the string that will be added to the beginning of text
/// @arg {string} [postfix] the string that will be added to the tail of text (before {stop})
/// @arg {struct} [var_struct] the variable struct of the text typer. is a post variable struct
/// @arg {bool} [end_with_stop] true by default. whether the function should add "{stop}" after the string. highly recommended, since the abscence of stop can lead to softlocks
function text_typer_create(text, _xx, _yy, _depth = 0, prefix = "", postfix = "", var_struct = {}, end_with_stop = true) {
    var inst = instance_create(
        o_text_typer, 
        _xx, _yy, _depth, 
        var_struct
    )
    inst.text = prefix + dialogue_array_to_string(text) + postfix + (end_with_stop ? "{stop}" : "")
    
    return inst
}

/// @desc spawns an actor dialogue instance
/// @arg {string|array<string>} text the text that the instance will print out. can be both an array that will be split by {p}{c} and a simple string
/// @arg {Id.Instance} _actor_inst the actor you want the dialogue to be coming from
/// @arg {string} [prefix] the string that will be added to the beginning of text
/// @arg {string} [postfix] the string that will be added to the tail of text (before {stop})
/// @arg {struct} [var_struct] the variable struct of the text typer. is a post variable struct
/// @arg {real} [bubble_off_x] the x offset of the bubble from actor origin, overrides the default centering
/// @arg {real} [bubble_off_y] the y offset of the bubble from actor origin, overrides the default centering
/// @arg {enum.BUBBLE_RELATIVE} [bubble_off_type] the offset type
/// @arg {enum.ACTORDIALOGUE_SIDE} [coming_from] the direction the speech is coming from. example: enemies usually have it coming from the right, while the party usually has it come from the left
/// @return {Id.Instance}
function actor_dialogue_create(_text, _actor_inst, prefix = "", postfix = "{p}{e}", var_struct = {}, bubble_off_x = 0, bubble_off_y = 0, bubble_off_type = BUBBLE_RELATIVE.TO_DEFAULT_POS, coming_from = ACTORDIALOGUE_SIDE.FROM_RIGHT) {
    var xx = 0
    var yy = 0
    
    if instance_exists(_actor_inst) {
        xx = _actor_inst.x - guipos_x()
        yy = _actor_inst.y - guipos_y()
    }
    else {
        show_debug_message($"actor \"{_actor_inst}\" not found. aborting actor dialogue box creation.")
        return noone
    }
    
    xx += bubble_off_x
    yy += bubble_off_y
    if bubble_off_type == BUBBLE_RELATIVE.TO_DEFAULT_POS {
        xx -= _actor_inst.sprite_xoffset
        yy += _actor_inst.s_get_middle_y(true)
    }
    
    var inst = instance_create(
        o_ui_actordialogue, 
        xx*2, yy*2, DEPTH_ENCOUNTER.UI, 
        var_struct
    )
    inst.text = prefix + dialogue_array_to_string(_text) + postfix
    inst.side = coming_from
    
    return inst
}

function draw_text_scale(_string = "", _x = 0, _y = 0, _scale = 2, _col = c_white, _alp = 1) {
	draw_text_transformed_color(_x, _y, _string, _scale, _scale, 0, _col, _col, _col, _col, _alp)
}

///@desc	text_transformed but with a shadow
///@arg	{real}		x
///@arg	{real}		y
///@arg	{string}	str
///@arg	{real}		xscale
///@arg	{real}		yscale
///@arg	{real}		angle
///@arg	{real}		shd_space
///@arg	{real}		shd_colour
function draw_text_transformed_shadow(xx,yy,str,xscale,yscale,angle,shd_space,shd_col){
	var svd = draw_get_color()
	
	draw_set_color(shd_col)
	draw_text_transformed(xx+shd_space,yy+shd_space,str,xscale,yscale,angle)
	draw_set_color(svd)
	
	draw_text_transformed(xx,yy,str,xscale,yscale,angle)
}

function draw_pixel(x, y, w, h, col = draw_get_color(), alp = draw_get_alpha(), rot = 0) {
	draw_sprite_ext(spr_pixel, 0, x, y, w, h, rot, col, alp);
}
function draw_pixel_center(x, y, w, h, col = draw_get_color(), alp = draw_get_alpha(), rot = 0){
	draw_sprite_ext(spr_pixelfour, 0, x, y, w/4, h/4, rot, col, alp);
}

/// @desc returns the name of an input verb and localizes it
/// @arg {enum.INPUT_VERB} _verb
function input_verb_get_name(_verb) {
    return loc("menu_controls_" + string_lower(InputVerbGetExportName(_verb)))
}

/// @desc   Returns the id of the nth nearest instance of an object to a given point or noone if none is found.
/// @param  {real}      _x           test point x-coordinate
/// @param  {real}      _y           test point y-coordinate
/// @param  {object}    object      object index (or all)
/// @param  {real}      n           proximity
/// @return {instance}  object instance id
/// GMLscripts.com/license
function instance_nth_nearest(_x, _y, objects_array, n)
{
	if objects_array == [] return noone
    n = clamp(array_length(objects_array) - 1, 1, n);
    var list = ds_priority_create();
    var nearest = noone;
	for (var i = 0; i < array_length(objects_array); ++i) {
		with objects_array[i] ds_priority_add(list, id, distance_to_point(_x, _y));
	}
    repeat (n) nearest = ds_priority_delete_min(list);
    ds_priority_destroy(list);
    return nearest;
}

///@desc	Generate sprite from given tile and asset layers. Note: Sprite won't generate if empty!
function __generate_sprite_from_layers(given_layers, remove_original_tile = true, layer_make_invisible = false, match_layer_depth = true, sprite_elements_make_invisible = true){
    draw_set_colour(c_white);
    var _cell_x = floor(x / 20);
    var _cell_y = floor(y / 20);
	
	if !is_array(given_layers)
		given_layers = [given_layers]
	
	for (var t = 0; t < array_length(given_layers); t++) {
		if !layer_exists(given_layers[t])
			array_delete(given_layers, t, 1);
	}
	
	if array_length(given_layers) == 0 {
        show_debug_message($"[{object_get_name(object_index)}]: {given_layers} does not contain a valid tile or asset layer.");
		return 0
	}
    else if (sprite_width > 0) and (sprite_height > 0) {
		
        var _tempsurf = surface_create(sprite_width, sprite_height);
        
        surface_set_target(_tempsurf);
        draw_clear_alpha(0, 0);
        
		for (var t = 0; t < array_length(given_layers); t++) {
			if !layer_exists(given_layers[t])
				continue
			
			var _layer = layer_get_id(given_layers[t])
			var _elements = layer_get_all_elements(_layer)
			
			if array_length(_elements) > 0 {
				
				if layer_get_element_type(_elements[0]) == layerelementtype_tilemap {
			        var _tilemap = layer_tilemap_get_id(given_layers[t])
			        var _tileset = tilemap_get_tileset(layer_tilemap_get_id(given_layers[t]))
			        for (var i = 0; i < image_xscale; i++) {
			            for (var j = 0; j < image_yscale; j++) {
			                var _tile_data = tilemap_get(_tilemap, _cell_x + i, _cell_y + j);
			                draw_tile(_tileset, _tile_data, 0, (i) * 20, (j) * 20);
			                if (remove_original_tile)
			                    tilemap_set(_tilemap, 0, _cell_x + i, _cell_y + j);
			            }
			        }
				}
				
				else if layer_get_element_type(_elements[0]) == layerelementtype_sprite {
					var a = layer_get_all_elements(_layer);
					for (var i = 0; i < array_length(a); i++) {
						if (layer_get_element_type(a[i]) == layerelementtype_sprite) {
							var dspr = layer_sprite_get_sprite(a[i]);
							var dind = layer_sprite_get_index(a[i]);
							var dx = layer_sprite_get_x(a[i]) - x;
							var dy = layer_sprite_get_y(a[i]) - y;
							var dxscale = layer_sprite_get_xscale(a[i]);
							var dyscale = layer_sprite_get_yscale(a[i]);
							var dang = layer_sprite_get_angle(a[i]);
							var db = layer_sprite_get_blend(a[i]);
							var da = abs(layer_sprite_get_alpha(a[i]));
							draw_sprite_ext(dspr, dind, dx, dy, dxscale, dyscale, dang, db, da)
							if sprite_elements_make_invisible
								layer_sprite_alpha(a[i], -da);
						}
					}
				}
			}
			
			if (layer_make_invisible)
			    layer_set_visible(given_layers[t], false);
				
			if (match_layer_depth)
			    depth = layer_get_depth(layer_get_id(given_layers[t])); // Yes, it'll end up as the last one in the array.
		
		}

        
        surface_reset_target();
        
		var _get_origin_xoffset = sprite_get_xoffset(sprite_index)
		var _get_origin_yoffset = sprite_get_yoffset(sprite_index)
        sprite_index = sprite_create_from_surface(_tempsurf, 0, 0, sprite_width, sprite_height, false, false, _get_origin_xoffset, _get_origin_yoffset);
        
        surface_free(_tempsurf);
        
        image_xscale = 1;
        image_yscale = 1;
		
		return [sprite_index, depth, x, y, image_xscale, image_yscale, sprite_width, sprite_height]
    }
}

///@desc	Annex a given minimum time to the hitstop timer of all hitstop object instances.
function ___hitstop_timer_annex(_min) {
	for (var h = 0; h < array_length(global.HITSTOP_OBJECTS); h ++) {
		if instance_exists(global.HITSTOP_OBJECTS[h]) and variable_instance_exists(global.HITSTOP_OBJECTS[h], "hitstop_timer")
			global.HITSTOP_OBJECTS[h].hitstop_timer = max(global.HITSTOP_OBJECTS[h].hitstop_timer, _min);
	}	
}


///@desc string_replace(), but, many
///	string    -     String to be copied
///	array     -     [substring, newstring]
///	array     -     [substring, newstring]
///	...
function string_replace_many() {
	var str = argument[0]
	if argument_count > 1 for (var i = 1; i < argument_count; i ++) {
		str = string_replace(str, argument[i][0], argument[i][1]);
	}
	return str
}

///@desc lerp() but it snaps to the second value if under a certain range
///@param {real} a The first value.
///@param {real} b The second value.
///@param {real} amt The amount to interpolate.
///@param {real} r The range that the return should snap to the second value at.
function lerp_snap(a, b, amt, r=0.1){
	if a == b return b;
	else if (a >= b-r && a <= b+r) return b;
	else return lerp(a, b, amt);
}