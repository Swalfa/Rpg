/// obj_debug — Draw GUI  (painel)
if (!global.debug) exit;

var _sim = function(_v) { return _v ? "SIM" : "não"; };
var _estados = ["EXPLORAR", "DIALOGO", "COMBATE", "MENU"];    // mesma ordem do enum ESTADO
var _l = [
    "DEBUG   (F1 ou Ctrl+D fecha)",
    "FPS " + string(fps) + "   " + room_get_name(room) + "   " + _estados[global.estado]
];
if (instance_exists(obj_player)) {
    array_push(_l, "Tile " + string(obj_player.x div TILE) + ", " + string(obj_player.y div TILE)
                 + "   Ouro " + string(global.ouro) + "   Reputação " + string(global.reputacao));
}
array_push(_l,
    "Capítulo " + string(global.capitulo + 1) + "   Dia " + string(global.dia) + "  " + ciclo_hora_texto(),
    "",
    "F2 cura   F3 ouro   F4 nível   F5 +3 horas",
    "F6 ver colisão: "      + _sim(global.debug_colisao),
    "F7 atravessar: "       + _sim(global.debug_atravessar),
    "F8 sem lutas no mato: " + _sim(global.debug_paz),
    "F9 luta (no combate: vence)",
    "F10 muda de sala   F11 itens",
    "Ctrl+clique teleporta",
    "Ctrl+K recruta a Kimi"
);

usar_fonte();
draw_set_halign(fa_left);
draw_set_valign(fa_top);
var _larg = 0;
for (var i = 0; i < array_length(_l); i++) _larg = max(_larg, string_width(_l[i]));
draw_set_alpha(0.75);
draw_set_color(c_black);
var _x = GUI_W - 14 - _larg, _y = 36;     // à direita, embaixo do relógio (os avisos ficam à esquerda)
draw_rectangle(_x - 6, _y - 4, _x + _larg + 6, _y + 4 + array_length(_l) * 16, false);
draw_set_alpha(1);
for (var i = 0; i < array_length(_l); i++) {
    draw_set_color(i == 0 ? make_color_rgb(120, 220, 255) : c_white);
    draw_text(_x, _y + i * 16, _l[i]);
}
draw_set_color(c_white);
