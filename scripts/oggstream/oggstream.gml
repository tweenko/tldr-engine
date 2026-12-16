global.oggstreams = ds_map_create()

///@desc Initializes the given ogg filepath as an actual sound. If the filepath is already initialized, this returns the existing sound instead.
///@arg {string} _filepath ogg filepath
/// @return {asset.gmaudio}
function oggstream_init(_filepath) {
	if !ds_map_exists(global.oggstreams, _filepath)
		ds_map_set(global.oggstreams, _filepath, audio_create_stream(_filepath))
	return oggstream_get(_filepath)
}

///@desc Get the existing sound from the given ogg filepath.
///@arg {string} _filepath ogg filepath
/// @return {asset.gmaudio}
function oggstream_get(_filepath) {
	return ds_map_find_value(global.oggstreams, _filepath)
}

///@desc Destroy the oggstream using the given ogg filepath, if it exists.
///@arg {string} _filepath ogg filepath
function oggstream_clear(_filepath) {
	if ds_map_exists(global.oggstreams, _filepath) {
		audio_destroy_stream(oggstream_get(_filepath))
		ds_map_delete(global.oggstreams, _filepath)
	}
}

///@desc Function that o_world uses to clean up any oggstreams that have finished playing.
function oggstream_clean() {
	var fs = ds_map_keys_to_array(global.oggstreams)
	for(var i = 0; i < array_length(fs); i++) {
		if !audio_playing(fs[i])
			oggstream_clear(fs[i])
	}
}

/// @desc Get all ogg filepaths, based on o_world astream config, and put them into an array. Used by o_dev_soundtest.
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
	
	for(var i = 0; i < array_length(global.ogg_folder_paths); i++) {
		var dir = global.ogg_folder_root + global.ogg_folder_paths[i]
		for(var j = 0; j < array_length(global.ogg_valid_filetypes); j++) {
			var a = __crawl_for_files(dir, "*" + global.ogg_valid_filetypes[j])
			_files = array_concat(_files, a[3])
		}
	}
	
	return _files
}