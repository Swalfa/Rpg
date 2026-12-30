/// obj_jogo — Room Start
view_enabled    = true;
view_visible[0] = true;
view_camera[0]  = camera;
view_wport[0]   = CAM_W;
view_hport[0]   = CAM_H;
surface_resize(application_surface, CAM_W, CAM_H);

if (instance_exists(obj_player) && !instance_exists(obj_sombras)) instance_create_depth(0, 0, 45, obj_sombras);   // <<< NOVO
jogador_desprender();     // <<< NOVO: save antigo em cima de algo que agora bloqueia?
rotina_sala_comecar();    // <<< NOVO: moradores vão para o lugar da hora (scr_rotina)
seguidores_atualizar();   // <<< NOVO: cria quem anda atrás do herói nesta sala

if (instance_exists(obj_player)) {
    camera_set_view_target(camera, noone);   // nós mesmos vamos mover a câmera
if (instance_exists(obj_player)) {
    camera_set_view_pos(camera,
        clamp(obj_player.x + TILE / 2 - CAM_W / 2, 0, max(0, room_width - CAM_W)),
        clamp(obj_player.y + TILE / 2 - CAM_H / 2, 0, max(0, room_height - CAM_H)));
}
} else {
    camera_set_view_target(camera, noone);
    camera_set_view_pos(camera, 0, 0);
}

// Sala de combate: cria o controlador da luta
if (room_get_name(room) == "rm_combate" && !instance_exists(obj_combate)) {
    instance_create_depth(0, 0, -100, obj_combate);
}
