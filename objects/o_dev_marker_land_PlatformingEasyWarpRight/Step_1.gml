x = global.platforming_perspective > 0 ? room_width : room_width - 20
w.x = x + 20
t.x = global.platforming_perspective > 0 ? room_width : room_width + 900
p.x = room_width

w.plat_yretain_enabled = true
if use_marker_y_while_not_platforming and !(global.platforming_perspective > 0)
	w.plat_yretain_enabled = false