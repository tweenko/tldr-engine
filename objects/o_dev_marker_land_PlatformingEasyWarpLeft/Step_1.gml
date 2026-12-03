x = global.platforming_perspective > 0 ? 0 : 20
w.x = x - 40
t.x = global.platforming_perspective > 0 ? x - 80 : -900
p.x = -80

w.plat_yretain_enabled = true
if use_marker_y_while_not_platforming and !(global.platforming_perspective > 0)
	w.plat_yretain_enabled = false