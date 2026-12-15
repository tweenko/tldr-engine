/// @desc astream configuration
// This event controls the settings for external .ogg audio streaming.

// Root audio folder.
global.audio_astream_root_folder = "aud/";

// List of category paths.
global.audio_astream_category_paths = [
	"", // <-- root
	"tldr_example/",
	"tldr_example/sfx/",
	// Insert your custom category paths below. Remember to start from the audio root folder.
]

// List all filetypes that are all actually just .ogg files.
// In case you don't want players to just be able to open your .ogg files and accidentally
// spoil themselves (a common temptation), just change the file extension from .ogg to .audio
// Or, you can add a custom filetype name here, if you'd like, and use that.
global.audio_astream_valid_sound_filetypes = [
	".ogg",
	".audio",
]

// You don't have to store shorthands for your music here, but, you can
var shortcut_tldr_example = global.audio_astream_root_folder + global.audio_astream_category_paths[1]
global.astreammusic = {
	st1 : shortcut_tldr_example + "mus_st_happytown.ogg",
	st2 : shortcut_tldr_example + "mus_st_meatfactory.ogg",
	st3 : shortcut_tldr_example + "mus_st_troubledingle.ogg",
	st4 : shortcut_tldr_example + "mus_st_him.ogg",
}