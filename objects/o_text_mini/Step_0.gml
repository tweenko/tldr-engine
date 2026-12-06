if x_offset > 0
    x_offset -= 10

x = xstart + x_offset
image_alpha += .2

if !instance_exists(face_inst) and !(is_undefined(face_creator) || !is_callable(face_creator)) {
    face_inst = face_creator(xstart + x_offset - 68 * xscale, y - 6, depth-100)
    
    face_inst.f_index = face_expression
    face_inst.visible = true
	
	face_inst.image_alpha = image_alpha
	face_inst.x = xstart + x_offset - 68 * xscale
}