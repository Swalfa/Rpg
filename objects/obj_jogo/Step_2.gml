/// Câmera que segue o herói com suavidade
if (instance_exists(obj_player)) {
    var _cx = camera_get_view_x(camera), _cy = camera_get_view_y(camera);
    var _tx = obj_player.x + TILE / 2 - CAM_W / 2;
    var _ty = obj_player.y + TILE / 2 - CAM_H / 2;
    _cx = lerp(_cx, _tx, 0.12);      // 0.12 = suavidade (menor = mais "preguiçosa")
    _cy = lerp(_cy, _ty, 0.12);
    _cx = clamp(_cx, 0, max(0, room_width  - CAM_W));
    _cy = clamp(_cy, 0, max(0, room_height - CAM_H));
    camera_set_view_pos(camera, round(_cx), round(_cy));   // round = sem tremer os pixels
}