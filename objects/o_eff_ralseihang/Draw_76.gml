if !instance_exists(target) or target.sprite_index != spr_plat_ralsei_hanging_back
	instance_destroy();
if !instance_exists(target)
	exit;
	
x = target.x
y = target.y + 21 + 13
depth = target.depth - 1

var l = get_leader();

var ontop = l.y <= y+3 and place_meeting(x, y - 4, l) 

if ontop {
	depth = l.depth - 20
	stepon = clamp(stepon + 0.2, 0, 3)
}else{
	stepon = clamp(stepon - 0.2, 0, 3);
}
image_index = floor(clamp(stepon, 0, 2))

if stepon > stepon_previous
	stepon_actual_time++
else
	stepon_actual_time = 0
	
if stepon_actual_time == 1 { //This fixes an issue when jumping up to Ralsei while he's at a certain height from the ground
	l.pf_forceY = -2
}

stepon_previous = stepon

if instance_exists(head) {
	head.x = x;
	head.y = y - (image_index == 0 ? 4 : (image_index == 1 ? 2 : 0));
	head.image_blend = image_blend;
	head.image_alpha = image_alpha;
	if sprite_index != spr_plat_ralsei_hanging_torso
		head.image_alpha = 0;
	head.depth = depth - 1;
	if l.x > x
		head.image_index = 0;
	else
		head.image_index = 1;
}

if ontop {
	if x != xprevious
		l.x += x - xprevious;
	if y != yprevious
		l.y += y - yprevious;
		
	l.y = y
	if instance_exists(head)
		head.image_index = 2;
}