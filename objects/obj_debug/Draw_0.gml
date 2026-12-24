/// obj_debug — Draw  (F6: mostra o que bloqueia)
if (!global.debug || !global.debug_colisao || !instance_exists(obj_player)) exit;

draw_set_alpha(0.4);
draw_set_color(c_red);        // vermelho: paredes, árvores, casas
with (obj_parede) draw_rectangle(x, y, x + TILE - 1, y + TILE - 1, false);

draw_set_color(c_orange);     // laranja: camada de tiles "Colisao" (só a parte visível)
var _cam = view_camera[0];
var _x0 = floor(camera_get_view_x(_cam) / TILE) * TILE;
var _y0 = floor(camera_get_view_y(_cam) / TILE) * TILE;
for (var _tx = _x0; _tx <= _x0 + CAM_W; _tx += TILE) {
    for (var _ty = _y0; _ty <= _y0 + CAM_H; _ty += TILE) {
        if (tile_em("Colisao", _tx + TILE / 2, _ty + TILE / 2) > 0) draw_rectangle(_tx, _ty, _tx + TILE - 1, _ty + TILE - 1, false);
    }
}

draw_set_color(c_yellow);     // amarelo: NPCs
with (obj_npc) draw_rectangle(x, y, x + TILE - 1, y + TILE - 1, false);
draw_set_color(c_aqua);       // azul: portas
with (obj_porta) draw_rectangle(x, y, x + TILE - 1, y + TILE - 1, false);

draw_set_alpha(1);
draw_set_color(c_white);
