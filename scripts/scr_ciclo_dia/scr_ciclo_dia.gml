// =====================================================================
//  scr_ciclo_dia  —  ciclo de amanhecer, dia, entardecer e noite
//  O tempo só passa explorando (não passa em menus, diálogos ou combate).
//  Velocidade em Configurações > Jogo > Passagem do dia.
// =====================================================================

#macro SEGUNDOS_POR_HORA 30   // na velocidade "Normal", 1 hora do jogo = 30 s (um dia = 12 min)

// Mapas ao ar livre (onde a luz muda). O acampamento tem a própria noite.
global.salas_externas = ["rm_vila", "rm_vila2"];   // <<< NOVO

// Lugares sempre escuros: o herói leva a lanterna e as tochas iluminam.   // <<< NOVO
global.salas_escuras = ["rm_masmorra", "rm_masmorra2"];
function sala_escura(_sala = room) { return array_get_index(global.salas_escuras, room_get_name(_sala)) != -1; }

// Dentro de casa: luz quente, que acompanha a hora de leve. Fogo, velas e janelas iluminam.   // <<< NOVO
global.salas_casa = ["rm_casa_vila", "rm_forja"];
function sala_casa() { return array_get_index(global.salas_casa, room_get_name(room)) != -1; }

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

// Procura a hora atual numa tabela [hora, valor, valor, ...] e mistura as duas linhas vizinhas.   // <<< NOVO
function ciclo_interpolar(_k) {
    var _h = global.hora;
    for (var i = 0; i < array_length(_k) - 1; i++) {
        var _a = _k[i], _b = _k[i + 1];
        if (_h < _a[0] || _h > _b[0]) continue;
        var _t = (_h - _a[0]) / max(0.001, _b[0] - _a[0]);
        _t = _t * _t * (3 - 2 * _t);             // começa e termina devagar
        var _r = [];
        for (var c = 1; c < array_length(_a); c++) array_push(_r, lerp(_a[c], _b[c], _t));
        return _r;
    }
    return array_filter(_k[0], function(_v, _i) { return _i > 0; });
}

// Luz do ambiente: a cor MULTIPLICA o mapa (branco = não muda nada).   // <<< NOVO
// escuro: 0 = dia, 1 = noite fechada. É o que acende os postes e as janelas aos poucos.
function ciclo_luz() {
    if (instance_exists(obj_camp)) return { cor: make_color_rgb(92, 98, 150), escuro: 1 };   // acampamento: sempre noite
    if (sala_escura())             return { cor: make_color_rgb(88, 84, 128), escuro: 1 };   // <<< NOVO: masmorra
    if (sala_casa()) {   // <<< NOVO
        var _fora = ciclo_luz_hora();
        var _cor  = merge_color(_fora.cor, make_color_rgb(255, 220, 186), 0.5);
        return { cor: merge_color(_cor, c_black, lerp(0.10, 0.16, _fora.escuro)), escuro: lerp(0.5, 1, _fora.escuro) };
    }
    if (!sala_ao_ar_livre())       return { cor: c_white, escuro: 0 };
    return ciclo_luz_hora();
}

// A mesma luz, olhando só para a hora (a batalha acontece em outra sala)
function ciclo_luz_hora() {
    var _v = ciclo_interpolar([
        // hora   R    G    B   escuro
        [ 0,     74,  86, 146, 1   ],
        [ 4.5,   78,  90, 150, 1   ],
        [ 5.5,  150, 128, 168, 0.6 ],
        [ 6.5,  255, 212, 198, 0.1 ],   // amanhecer rosado
        [ 8,    255, 246, 232, 0   ],
        [10,    255, 255, 255, 0   ],   // dia
        [15.5,  255, 255, 250, 0   ],
        [17,    255, 236, 206, 0   ],   // tarde dourada
        [18.2,  255, 194, 158, 0.35],   // pôr do sol
        [19.2,  160, 124, 166, 0.8 ],
        [20.5,   84,  92, 150, 1   ],   // noite azulada
        [24,     74,  86, 146, 1   ]
    ]);
    return { cor: make_color_rgb(_v[0], _v[1], _v[2]), escuro: _v[3] };
}

// Todas as luzes acesas agora, em posições do mapa.   // <<< NOVO
//   x, y = de onde sai o brilho | chao_x, chao_y = o pé da luz (usado pelas sombras)
//   halo = força do brilho em volta da lâmpada | sombra = faz as coisas terem sombra?
function luzes_lista() {
    var _r = [];
    var _escuro = ciclo_luz().escuro;
    if (_escuro <= 0.01) return _r;

    with (obj_poste) array_push(_r, { x: x + 8, y: y - 14, chao_x: x + 8, chao_y: y + 15,
        raio: 58, cor: make_color_rgb(255, 205, 130), forca: _escuro, halo: 0.35, sombra: true });

    with (obj_fogueira) array_push(_r, { x: x + 8, y: y + 6, chao_x: x + 8, chao_y: y + 12,
        raio: 92 + sin(current_time / 140) * 2 + sin(current_time / 53), cor: make_color_rgb(255, 176, 96), forca: _escuro, halo: 0.3, sombra: true });

    with (obj_telhado) {
        // só o canto superior esquerdo representa a casa inteira
        if (instancia_no_tile(obj_telhado, x - TILE, y) != noone || instancia_no_tile(obj_telhado, x, y - TILE) != noone) continue;
        var _janela = make_color_rgb(255, 200, 110);
        array_push(_r, { x: x + 67, y: y + 41, chao_x: x + 67, chao_y: y + 64, raio: 30, cor: _janela, forca: _escuro, halo: 0.25, sombra: false });
        if (variable_instance_exists(id, "casa_tipo") && casa_tipo == "forja") {
            array_push(_r, { x: x + 16, y: y + 54, chao_x: x + 16, chao_y: y + 60, raio: 52 + sin(current_time / 120) * 2,
                cor: make_color_rgb(255, 150, 70), forca: _escuro, halo: 0.35, sombra: true });
        } else {
            array_push(_r, { x: x + 13, y: y + 41, chao_x: x + 13, chao_y: y + 64, raio: 30, cor: _janela, forca: _escuro, halo: 0.25, sombra: false });
        }
    }

    // lanterna do herói: clareia, mas não faz sombra
    // <<< NOVO: tochas e o brilho azul do minério
    with (obj_tocha) array_push(_r, { x: x + 8, y: y + 6, chao_x: x + 8, chao_y: y + 18,
        raio: 66 + sin(current_time / 130 + fase) * 2, cor: make_color_rgb(255, 170, 90), forca: _escuro, halo: 0.3, sombra: true });
    // <<< NOVO: dentro de casa
    var _treme = sin(current_time / 130) * 2 + sin(current_time / 57);
    with (obj_lareira)  array_push(_r, { x: x + 16, y: y + 8, chao_x: x + 16, chao_y: y + 14,
        raio: 84 + _treme, cor: make_color_rgb(255, 170, 90), forca: _escuro, halo: 0.3, sombra: true });
    with (obj_fornalha) array_push(_r, { x: x + 24, y: y + 4, chao_x: x + 24, chao_y: y + 14,
        raio: 104 + _treme, cor: make_color_rgb(255, 150, 70), forca: _escuro, halo: 0.35, sombra: true });
    with (obj_mesa)   array_push(_r, { x: x + 16, y: y - 8, chao_x: x + 16, chao_y: y + 12,
        raio: 46 + _treme * 0.5, cor: make_color_rgb(255, 205, 130), forca: _escuro * 0.8, halo: 0.3, sombra: false });
    with (obj_comoda) array_push(_r, { x: x + 11, y: y - 9, chao_x: x + 11, chao_y: y + 14,
        raio: 38 + _treme * 0.5, cor: make_color_rgb(255, 205, 130), forca: _escuro * 0.8, halo: 0.25, sombra: false });
    var _dia = 1 - ciclo_luz_hora().escuro;
    if (_dia > 0.02) with (obj_janela) array_push(_r, { x: x + 14, y: y + 22, chao_x: x + 14, chao_y: y + 30,
        raio: 62, cor: make_color_rgb(230, 226, 200), forca: _dia * 0.7, halo: 0, sombra: false });

    // <<< NOVO: lampiões da entrada da mina e cristal do portão da masmorra
    with (obj_porta) {
        if (tipo == "mina") {
            for (var i = -1; i <= 1; i += 2) array_push(_r, { x: x + 8 + i * 14, y: y + 1, chao_x: x + 8 + i * 14, chao_y: y + 16,
                raio: 34 + sin(current_time / 140 + i), cor: make_color_rgb(255, 180, 90), forca: _escuro, halo: 0.3, sombra: false });
        } else if (tipo == "masmorra") {
            array_push(_r, { x: x + 8, y: y - 10, chao_x: x + 8, chao_y: y + 16,
                raio: 44 + sin(current_time / 400) * 2, cor: make_color_rgb(90, 170, 230), forca: _escuro, halo: 0.25, sombra: false });
        }
    }
    with (obj_veio) if (cheio()) array_push(_r, { x: x + 8, y: y + 8, chao_x: x + 8, chao_y: y + 15,
        raio: 24 + sin(current_time / 400) * 2, cor: make_color_rgb(70, 160, 220), forca: _escuro * 0.8, halo: 0.15, sombra: false });

    if (sala_ao_ar_livre() || sala_escura()) with (obj_player) array_push(_r, { x: x + 8, y: y + 8, chao_x: x + 8, chao_y: y + 15,
        raio: 46 + sin(current_time / 160), cor: make_color_rgb(200, 165, 120), forca: _escuro * 0.75, halo: 0, sombra: false });
    return _r;
}

global.sup_luz = -1;

// Desenhado no Draw GUI Begin do obj_jogo: fica por cima do mapa e embaixo das interfaces   // <<< NOVO
function ciclo_desenhar() {
    if (!instance_exists(obj_player)) return;
    var _luz = ciclo_luz();
    if (_luz.cor == c_white) return;             // meio-dia: nada para mudar

    var _cam = view_camera[0];
    var _vx = camera_get_view_x(_cam), _vy = camera_get_view_y(_cam);
    var _luzes = luzes_lista();
    if (!surface_exists(global.sup_luz)) global.sup_luz = surface_create(CAM_W, CAM_H);

    // 1) "mapa de luz": começa todo na cor do ambiente e cada lâmpada soma a sua luz
    surface_set_target(global.sup_luz);
    draw_clear(_luz.cor);
    gpu_set_blendmode(bm_add);
    for (var i = 0; i < array_length(_luzes); i++) {
        var _l = _luzes[i];
        draw_set_alpha(_l.forca * 0.55);         // dois círculos: a borda fica macia e o centro, forte
        draw_circle_color(_l.x - _vx, _l.y - _vy, _l.raio, _l.cor, c_black, false);
        draw_circle_color(_l.x - _vx, _l.y - _vy, _l.raio * 0.6, _l.cor, c_black, false);
    }
    surface_reset_target();

    // 2) multiplica o mapa por ele: onde há luz as cores voltam ao normal
    draw_set_alpha(1);
    gpu_set_blendmode_ext(bm_dest_colour, bm_zero);
    gpu_set_texfilter(true);
    draw_surface_stretched(global.sup_luz, 0, 0, GUI_W, GUI_H);
    gpu_set_texfilter(false);

    // 3) um brilho leve em volta de cada lâmpada
    gpu_set_blendmode(bm_add);
    var _esc = GUI_W / CAM_W;
    for (var i = 0; i < array_length(_luzes); i++) {
        var _l = _luzes[i];
        if (_l.halo <= 0) continue;
        draw_set_alpha(_l.forca * _l.halo);
        draw_circle_color((_l.x - _vx) * _esc, (_l.y - _vy) * _esc, _l.raio * 0.45 * _esc, _l.cor, c_black, false);
    }
    gpu_set_blendmode(bm_normal);
    draw_set_alpha(1);
    draw_set_color(c_white);
}

// Relógio pequeno no canto superior direito durante a exploração
function ciclo_hud() {
    if (!sala_ao_ar_livre() || !instance_exists(obj_player) || global.estado != ESTADO.EXPLORAR) return;
    usar_fonte();
    var _x2 = GUI_W - 8, _x1 = _x2 - 160, _y1 = 8, _y2 = 30;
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

// Céu do combate combinando com a hora: [cor de cima, cor de baixo]. Muda aos poucos.   // <<< NOVO
function ciclo_cores_ceu() {
    var _v = ciclo_interpolar([
        [ 0,    20,  18,  48,   40,  55,  50],
        [ 4.5,  20,  18,  48,   40,  55,  50],
        [ 6,   120, 110, 170,  240, 170, 130],
        [ 8,    95, 150, 215,  170, 200, 150],
        [16.5,  95, 150, 215,  170, 200, 150],
        [18.2,  90,  60, 110,  235, 130,  80],
        [20,    20,  18,  48,   40,  55,  50],
        [24,    20,  18,  48,   40,  55,  50]
    ]);
    return [make_color_rgb(_v[0], _v[1], _v[2]), make_color_rgb(_v[3], _v[4], _v[5])];
}

// Uma cor vista na luz de agora (o chão da batalha usa).   // <<< NOVO
function ciclo_tingir(_cor) {
    var _l = merge_color(ciclo_luz_hora().cor, c_white, 0.35);   // um pouco mais clara, para a luta ficar legível
    return make_color_rgb(color_get_red(_cor) * color_get_red(_l) / 255, color_get_green(_cor) * color_get_green(_l) / 255, color_get_blue(_cor) * color_get_blue(_l) / 255);
}
