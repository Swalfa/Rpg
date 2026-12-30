/// obj_mar — Draw
var _vx = camera_get_view_x(view_camera[0]), _vy = camera_get_view_y(view_camera[0]);
var _seg = current_time / 1000;

for (var _tx = max(0, _vx div TILE); _tx <= min(room_width div TILE - 1, (_vx + CAM_W) div TILE); _tx++)
for (var _ty = max(0, _vy div TILE); _ty <= min(room_height div TILE - 1, (_vy + CAM_H) div TILE); _ty++) {
    var _tile = tilemap_get(mapa, _tx, _ty), _x = _tx * TILE, _y = _ty * TILE;
    if (_tile < MAR_BORDA) continue;

    // beira: o mesmo tile, meio transparente, vai e volta 2 pixels sobre a areia
    if (_tile < MAR_CHEIO) {
        draw_set_alpha(0.5);
        draw_tile(ts_praia, _tile, 0, _x, _y - 1 + sin(_seg * 1.3 + _tx * 0.35) * 1.5);
        continue;
    }

    // água: cada tile tem um número "sorteado" fixo, para as ondas não andarem todas juntas
    var _n = frac(abs(sin(_tx * 12.9898 + _ty * 78.233) * 437.585));
    var _t = frac(_seg / 5 + _n * 9);              // 0 a 1: a onda nasce, sobe em direção à praia e some
    if (_n < 0.4) {
        draw_set_color(make_color_rgb(190, 236, 240));
        draw_set_alpha(0.55 * sin(pi * _t));
        var _ox = _x + _n * 20, _oy = _y + 13 - _t * 11;
        draw_rectangle(_ox, _oy, _ox + 5 + _n * 12, _oy, false);
    }

    // reflexo da lua: riscos claros, mais largos quanto mais longe da praia
    var _larg = 12 + (_y - 17 * TILE) * 0.28;
    if (abs(_x + 8 - lua_x) < _larg + 8) {
        draw_set_color(make_color_rgb(255, 250, 220));
        for (var i = 0; i < 3; i++) {
            var _b = 0.5 + 0.5 * sin(_seg * 2.2 + _n * 40 + i * 2.1);
            var _rx = lua_x + sin(_n * 50 + i * 4 + _seg * 0.6) * _larg * 0.7;
            draw_set_alpha(_b * 0.8);
            draw_rectangle(_rx - 2 - _b * 4, _y + 2 + i * 5, _rx + 2 + _b * 4, _y + 2 + i * 5, false);
        }
    }
}
draw_set_alpha(1);
draw_set_color(c_white);
