/// @desc oggstream configuration
// This event controls the settings for external .ogg audio streaming.

// List all filetypes that are all actually just .ogg files.
// In case you don't want players to just be able to open your .ogg files and accidentally
// spoil themselves (a common temptation), just change the file extension from .ogg to .audio
// Or, you can add a custom filetype name here, if you'd like, and use that.
//
// This is only relevant to the sound test object.
global.ogg_valid_filetypes = [
	".ogg",
	".audio",
]

// Root audio folder.
//
// This is only relevant to the sound test object and your own shorthand struct(s).
global.ogg_folder_root = "aud/";

// List of category paths.
//
// This is only relevant to the sound test object and your own shorthand struct(s).
// Each folder path gets its own category.
global.ogg_folder_paths = [
	"", // <-- root folder
	"tldr_example/",
	"tldr_example/sfx/",
	// Insert your custom category paths below. Remember to start from the audio root folder.
]

//////////////////////////////////////////////////////////////
// You can store shorthands for your ogg filepaths here, if you want.
//
// This is useful because your strings aren't going to update if your filepath changes, which means
// having to go into all your rooms and change the o_dev_music mus var path.
// You won't have to do that, if you put all your oggs into a struct.
var tldr_ex = global.ogg_folder_root + global.ogg_folder_paths[1]
global.oggs = {
	st1 : tldr_ex+"/mus_st_happytown.ogg",
	st2 : tldr_ex+"/mus_st_meatfactory.ogg",
	st3 : tldr_ex+"/mus_st_troubledingle.ogg",
	st4 : tldr_ex+"/mus_st_him.ogg",
}