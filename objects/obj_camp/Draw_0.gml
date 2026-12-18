/// obj_camp — Draw (noite + luz da fogueira)
var _cam = view_camera[0];
var _vx = camera_get_view_x(_cam), _vy = camera_get_view_y(_cam);

draw_set_alpha(0.5);
draw_set_color(make_color_rgb(10, 12, 40));
draw_rectangle(_vx - 2, _vy - 2, _vx + CAM_W + 2, _vy + CAM_H + 2, false);

// brilho alaranjado ao redor do fogo
var _pulso = sin(current_time / 140) * 3;
gpu_set_blendmode(bm_add);
draw_set_alpha(0.35);
draw_circle_color(fogo_x, fogo_y, 70 + _pulso, make_color_rgb(150, 80, 20), c_black, false);
draw_set_alpha(0.5);
draw_circle_color(fogo_x, fogo_y, 34 + _pulso, make_color_rgb(200, 110, 40), c_black, false);
gpu_set_blendmode(bm_normal);
draw_set_alpha(1);
draw_set_color(c_white);
