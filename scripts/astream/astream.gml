global.astreams = {}
global.astream_id_counter = 0
function astream_create(_filepath){
	if !file_exists(_filepath) return 0;
	global.astream_id_counter++;
	if !struct_exists(global.astreams, string(global.astream_id_counter)) {
		struct_set(global.astreams, string(global.astream_id_counter), [audio_create_stream(_filepath), _filepath])
		var inst = instance_create_depth(0, 0, 0, o_astream)
		inst.___mystream = struct_get(global.astreams, string(global.astream_id_counter))[0];
		inst.___myid = global.astream_id_counter;
		array_push(struct_get(global.astreams, string(global.astream_id_counter)), inst);
		return inst.___mystream;
	}
	return 0;
}

/// @desc Gets all astream instances using the sound at the filepath, and returns them in an array.
/// @arg {string} _filepath Filepath to the sound
/// @returns {array}
function astream_get_instances(_filepath) {
	var struct = global.astreams;
	var struct_names = variable_struct_get_names(struct);
	var struct_count = variable_struct_names_count(struct);
	var instances = []
	for (var i = 0; i < struct_count; i++) {
		var val = variable_struct_get(struct, struct_names[i]);
		if val[1] == _filepath
			array_push(instances, val[2])
	}
	return instances;
}

/// @desc Get an array of astream audio streams (Asset.GMAudio) using a given sound filepath or from a astream instance. Returns an empty array if none found.
/// @arg {string, id.instance} _filepath_or_inst The astream instance, or the filepath to the sound.
/// @returns {array}
function astream_get_audio_streams(_filepath_or_inst) {
	if is_string(_filepath_or_inst)
		return astream_get_instances(_filepath_or_inst).___mystream
	else if (!is_string(_filepath_or_inst) and instance_exists(_filepath_or_inst))
		return [_filepath_or_inst.___mystream]
	else
		return []
}

/// @desc Check if an astream exists that is playing the sound at the filepath.
/// @arg {string, asset.gmsound} _filepath Filepath to the sound
/// @returns {bool}
function astream_exists(_filepath_or_gmsound) {
	if (!is_string(_filepath_or_gmsound) and audio_exists(_filepath_or_gmsound))
	or astream_get_instances(_filepath_or_gmsound) != noone
		return true;
	return false;
}

/// @desc Destroy an astream instance, or any astream instance using a filepath.
/// @arg {string, id.instance} _filepath_or_inst The astream instance, or the filepath to the sound.
/// @returns {none}
function astream_destroy(_filepath_or_inst) {
	if is_string(_filepath_or_inst) {
		var insts = astream_get_instances(_filepath_or_inst);
		for(var i = 0; i < array_length(insts); i++) {
			instance_destroy(insts[i]);
		}
	}
	else if instance_exists(_filepath_or_inst)
		instance_destroy(_filepath_or_inst);
}

/// @desc Get all ogg filepaths, based on o_world astream config, and put them into an array. For sound test.
/// @returns {array}
function __get_all_ogg_filepaths() {
	var _files = [];
	
	var __crawl_for_files = function(_mask, _filetype){
		var directories = []
		var actualfiles = []
		var directories_fullpath = []
		var actualfiles_fullpath = []
	
		var currentfile = file_find_first(working_directory + _mask + _filetype, fa_none);
	
		while(currentfile != "") {
			if file_attributes(currentfile, fa_directory) {
				array_push(directories, currentfile);
				array_push(directories_fullpath, _mask + currentfile)
			}
			else {
				array_push(actualfiles, currentfile);
				array_push(actualfiles_fullpath, _mask + currentfile)
			}
			currentfile = file_find_next();
		}
		file_find_close();
	
		return [directories, actualfiles, directories_fullpath, actualfiles_fullpath]
	}
	
	for(var i = 0; i < array_length(global.audio_astream_category_paths); i++) {
		var dir = global.audio_astream_root_folder + global.audio_astream_category_paths[i]
		for(var j = 0; j < array_length(global.audio_astream_valid_sound_filetypes); j++) {
			var a = __crawl_for_files(dir, "*" + global.audio_astream_valid_sound_filetypes[j])
			_files = array_concat(_files, a[3])
		}
	}
	
	return _files
}