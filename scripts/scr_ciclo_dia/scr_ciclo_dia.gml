// =====================================================================
//  scr_ciclo_dia  —  ciclo de amanhecer, dia, entardecer e noite
//  O tempo só passa explorando (não passa em menus, diálogos ou combate).
//  Velocidade em Configurações > Jogo > Passagem do dia.
// =====================================================================

#macro SEGUNDOS_POR_HORA 30   // na velocidade "Normal", 1 hora do jogo = 30 s (um dia = 12 min)

// Mapas ao ar livre (onde a luz muda). O acampamento tem a própria noite.
global.salas_externas = ["rm_vila"];

function sala_ao_ar_livre() {
    return array_get_index(global.salas_externas, room_get_name(room)) != -1;
}

function ciclo_avancar() {
    var _mult = [0, 0.5, 1, 2];
    global.hora += delta_time / 1000000 / SEGUNDOS_POR_HORA * _mult[clamp(global.config.vel_dia, 0, 3)];
    if (global.hora >= 24) { global.hora -= 24; global.dia++; }
}

function ciclo_periodo() {
    var _h = global.hora;
    if (_h >= 5   && _h < 7)    return "Amanhecer";
    if (_h >= 7   && _h < 17)   return "Dia";
    if (_h >= 17  && _h < 19.5) return "Entardecer";
    return "Noite";
}

function ciclo_hora_texto() {
    var _h = floor(global.hora), _m = floor(frac(global.hora) * 60);
    return string_replace_all(string_format(_h, 2, 0), " ", "0") + ":" + string_replace_all(string_format(_m, 2, 0), " ", "0");
}

// Cor e força da "camada de luz" por cima do mapa, interpolando entre horários-chave
function ciclo_luz() {
    // [hora, R, G, B, opacidade]
    var _k = [
        [ 0,   15,  20,  60, 0.55],
        [ 4.5, 15,  20,  60, 0.55],
        [ 6,  255, 150, 110, 0.22],   // amanhecer rosado
        [ 7.5,255, 200, 150, 0.00],   // dia
        [16.5,255, 190, 120, 0.00],
        [18,  255, 120,  50, 0.28],   // entardecer alaranjado
        [19.5, 40,  30,  90, 0.45],
        [21,   15,  20,  60, 0.55],   // noite
        [24,   15,  20,  60, 0.55]
    ];
    var _h = global.hora;
    for (var i = 0; i < array_length(_k) - 1; i++) {
        var _a = _k[i], _b = _k[i + 1];
        if (_h >= _a[0] && _h <= _b[0]) {
            var _t = (_h - _a[0]) / max(0.001, _b[0] - _a[0]);
            return {
                cor:   make_color_rgb(lerp(_a[1], _b[1], _t), lerp(_a[2], _b[2], _t), lerp(_a[3], _b[3], _t)),
                alpha: lerp(_a[4], _b[4], _t)
            };
        }
    }
    return { cor: c_black, alpha: 0 };
}

// Desenhado no Draw GUI Begin do obj_jogo: fica por cima do mapa e embaixo das interfaces
function ciclo_desenhar() {
    if (!sala_ao_ar_livre() || !instance_exists(obj_player)) return;
    var _luz = ciclo_luz();
    if (_luz.alpha <= 0.01) return;

    draw_set_alpha(_luz.alpha);
    draw_set_color(_luz.cor);
    draw_rectangle(0, 0, GUI_W, GUI_H, false);

    // lanterna do herói quando escurece
    var _forca = clamp((_luz.alpha - 0.25) / 0.3, 0, 1);
    if (_forca > 0) {
        var _cam = view_camera[0];
        var _esc = GUI_W / CAM_W;
        var _sx  = (obj_player.x + TILE / 2 - camera_get_view_x(_cam)) * _esc;
        var _sy  = (obj_player.y + TILE / 2 - camera_get_view_y(_cam)) * _esc;
        var _pul = sin(current_time / 160) * 3;
        gpu_set_blendmode(bm_add);
        draw_set_alpha(0.55 * _forca);
        draw_circle_color(_sx, _sy, 78 + _pul, make_color_rgb(130, 90, 40), c_black, false);
        draw_set_alpha(0.4 * _forca);
        draw_circle_color(_sx, _sy, 36 + _pul, make_color_rgb(150, 110, 60), c_black, false);
        gpu_set_blendmode(bm_normal);
		// luz dos postes
        gpu_set_blendmode(bm_add);
        with (obj_poste) {
            var _lx = (x + 11 - camera_get_view_x(_cam)) * _esc;
            var _ly = (y - 6  - camera_get_view_y(_cam)) * _esc;
            draw_set_alpha(0.5 * _forca);
            draw_circle_color(_lx, _ly, 50, make_color_rgb(140, 100, 40), c_black, false);
        }
        gpu_set_blendmode(bm_normal);
		 // ---- janelas acesas das casas e fornalha da forja ----
        gpu_set_blendmode(bm_add);
        with (obj_telhado) {
            // só o canto superior esquerdo representa a casa inteira
            var _canto = instancia_no_tile(obj_telhado, x - TILE, y) == noone
                      && instancia_no_tile(obj_telhado, x, y - TILE) == noone;
            if (_canto) {
                var _forja = variable_instance_exists(id, "casa_tipo") && casa_tipo == "forja";
                // posição de cada luz dentro do sprite da casa (80x64): [x, y, raio]
                var _luzes = _forja
                    ? [[67, 41, 30], [16, 54, 50]]     // janela + fornalha
                    : [[13, 41, 30], [67, 41, 30]];    // duas janelas
                for (var i = 0; i < array_length(_luzes); i++) {
                    var _l  = _luzes[i];
                    var _lx = (x + _l[0] - camera_get_view_x(_cam)) * _esc;
                    var _ly = (y + _l[1] - camera_get_view_y(_cam)) * _esc;
                    // brilho espalhado em volta
                    draw_set_alpha(0.5 * _forca);
                    draw_circle_color(_lx, _ly, _l[2], make_color_rgb(150, 100, 40), c_black, false);
                    // o vidro da janela bem aceso
                    if (_l[2] == 30) {
                        draw_set_alpha(0.8 * _forca);
                        draw_set_color(make_color_rgb(140, 110, 40));
                        draw_rectangle(_lx - 9, _ly - 8, _lx + 8, _ly + 7, false);
                    }
                }
            }
        }
        gpu_set_blendmode(bm_normal);
        draw_set_alpha(1);
        draw_set_color(c_white);
    }
    draw_set_alpha(1);
    draw_set_color(c_white);
}

// Relógio pequeno no canto superior direito durante a exploração
function ciclo_hud() {
    if (!sala_ao_ar_livre() || !instance_exists(obj_player) || global.estado != ESTADO.EXPLORAR) return;
    usar_fonte();
    var _x2 = GUI_W - 8, _x1 = _x2 - 132, _y1 = 8, _y2 = 30;
    draw_set_alpha(0.8);
    draw_set_color(make_color_rgb(24, 20, 32));
    draw_roundrect_ext(_x1, _y1, _x2, _y2, 8, 8, false);
    draw_set_alpha(1);
    draw_set_color(make_color_rgb(214, 182, 120));
    draw_roundrect_ext(_x1, _y1, _x2, _y2, 8, 8, true);

    // ícone: sol, lua ou sol baixo
    var _ix = _x1 + 14, _iy = (_y1 + _y2) / 2;
    switch (ciclo_periodo()) {
        case "Dia":
            draw_set_color(make_color_rgb(255, 210, 80));
            draw_circle(_ix, _iy, 5, false);
            for (var a = 0; a < 360; a += 45) draw_line(_ix + lengthdir_x(7, a), _iy + lengthdir_y(7, a), _ix + lengthdir_x(9, a), _iy + lengthdir_y(9, a));
        break;
        case "Noite":
            draw_set_color(make_color_rgb(230, 230, 250));
            draw_circle(_ix, _iy, 6, false);
            draw_set_color(make_color_rgb(24, 20, 32));
            draw_circle(_ix + 3, _iy - 2, 5, false);
        break;
        default:   // amanhecer / entardecer: sol no horizonte
            draw_set_color(make_color_rgb(255, 150, 70));
            draw_circle(_ix, _iy + 2, 6, false);
            draw_set_color(make_color_rgb(24, 20, 32));
            draw_rectangle(_ix - 8, _iy + 3, _ix + 8, _iy + 9, false);
            draw_set_color(make_color_rgb(255, 150, 70));
            draw_line(_ix - 8, _iy + 3, _ix + 8, _iy + 3);
        break;
    }
    draw_set_halign(fa_left);
    draw_set_valign(fa_middle);
    draw_set_color(c_white);
    draw_text(_x1 + 28, _iy, ciclo_hora_texto() + "  " + ciclo_periodo());
    draw_set_valign(fa_top);
}

// Céu do combate combinando com a hora: [cor de cima, cor de baixo]
function ciclo_cores_ceu() {
    switch (ciclo_periodo()) {
        case "Amanhecer":  return [make_color_rgb(120, 110, 170), make_color_rgb(240, 170, 130)];
        case "Dia":        return [make_color_rgb(95, 150, 215),  make_color_rgb(170, 200, 150)];
        case "Entardecer": return [make_color_rgb(90, 60, 110),   make_color_rgb(235, 130, 80)];
    }
    return [make_color_rgb(20, 18, 48), make_color_rgb(40, 55, 50)];
}
