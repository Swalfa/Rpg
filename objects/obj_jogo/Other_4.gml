/// obj_jogo — Room Start
view_enabled    = true;
view_visible[0] = true;
view_camera[0]  = camera;
view_wport[0]   = CAM_W;
view_hport[0]   = CAM_H;
surface_resize(application_surface, CAM_W, CAM_H);

if (instance_exists(obj_player)) {
    camera_set_view_target(camera, obj_player);
} else {
    camera_set_view_target(camera, noone);
    camera_set_view_pos(camera, 0, 0);
}

// Sala de combate: cria o controlador da luta
if (room_get_name(room) == "rm_combate" && !instance_exists(obj_combate)) {
    instance_create_depth(0, 0, -100, obj_combate);
}
