call_later(4, time_source_units_frames, function() {
	if triggered and !get_leader().sliding
		event_user(1)
})