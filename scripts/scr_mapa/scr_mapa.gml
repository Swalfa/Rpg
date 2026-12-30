// =====================================================================
//  scr_mapa  —  o mapa ilustrado da pausa (aba Mapa)
//
//  Como funciona:
//   1) mapa_preparar() olha a sala UMA vez e pinta tudo o que não se mexe (chão, casas, árvores)
//      numa surface, que é uma "folha em branco" na memória.
//   2) mapa_desenhar() roda a cada quadro: mostra essa folha e põe por cima as pessoas, os perigos e o herói.
//  A mesa, o pergaminho e a bússola são uma imagem só (spr_mapa_mesa).
// =====================================================================

// Tipos de chão. Quem tem número maior desenha o contorno na divisa com o menor.
enum MAPA { NADA, GRAMA, MATO, AREIA, ESTRADA, HORTA, CALCADA, PISO, MADEIRA, AGUA, MURO, PAREDE }

// Ordem dos desenhos no spr_mapa_carimbos (24x24 cada, lado a lado)
enum CARIMBO { ARVORE, PINHEIRO, COQUEIRO, ROCHA, POCO, FEIRA, TENDA, FOGUEIRA, CRISTAL, PORTA, CAVEIRA, PLACA, MOITA, BARCO, FENO, TOCHA }

#macro MAPA_TINTA make_color_rgb(80, 52, 40)

global.mapa_folha = -1;      // a surface
global.mapa_p     = 10;      // tamanho de um tile no mapa, em pixels da interface

// Objeto da sala -> carimbo. Objeto novo que mereça aparecer no mapa: uma linha aqui.
function mapa_carimbo_de(_obj) {
    static _lista = [
        [obj_arvore, CARIMBO.ARVORE],   [obj_macieira, CARIMBO.ARVORE],   [obj_coqueiro, CARIMBO.COQUEIRO], [obj_rocha, CARIMBO.ROCHA],     [obj_rocha_mar, CARIMBO.ROCHA],
        [obj_poco, CARIMBO.POCO],       [obj_barraca_feira, CARIMBO.FEIRA], [obj_cristal, CARIMBO.CRISTAL], [obj_veio, CARIMBO.CRISTAL],
        [obj_arbusto, CARIMBO.MOITA],   [obj_arbusto_flor, CARIMBO.MOITA], [obj_barco, CARIMBO.BARCO],     [obj_feno, CARIMBO.FENO],
        [obj_tocha, CARIMBO.TOCHA],     [obj_fogueira, CARIMBO.FOGUEIRA], [obj_placa_trilha, CARIMBO.PLACA]
    ];
    for (var i = 0; i < array_length(_lista); i++) if (_lista[i][0] == _obj) return _lista[i][1];
    return -1;
}

// x, y = meio da base do desenho (os "pés")
function mapa_carimbar(_n, _x, _y, _esc = 1) {
    draw_sprite_part_ext(spr_mapa_carimbos, 0, _n * 24, 0, 24, 24, round(_x - 12 * _esc), round(_y - 22 * _esc), _esc, _esc, c_white, 1);
}

// Tem piso de verdade aqui? Nas casas, os tiles 13 a 20 são o jardim em volta e não contam.
function mapa_tem_piso(_x, _y) {
    var _t = tile_em("Piso", _x, _y);
    if (_t <= 0 || tile_em("Colisao", _x, _y) > 0) return false;
    return !(_t >= 13 && _t <= 20 && array_get_index(global.salas_escuras, room_get_name(room)) == -1);
}

// Que chão existe neste tile?
function mapa_chao(_tx, _ty) {
    if (_tx < 0 || _ty < 0 || _tx >= room_width div TILE || _ty >= room_height div TILE) return MAPA.NADA;
    var _x = _tx * TILE + TILE / 2, _y = _ty * TILE + TILE / 2;
    var _col = tile_em("Colisao", _x, _y);

    if (layer_get_id("Piso") != -1) {                       // casas e mina
        if (_col == 0) return mapa_tem_piso(_x, _y) ? MAPA.PISO : MAPA.NADA;
        // parede só na beira do piso; o resto é rocha (ou nada)
        for (var i = -1; i <= 1; i++) for (var j = -1; j <= 2; j++) {
            if (mapa_tem_piso(_x + i * TILE, _y + j * TILE)) return MAPA.PAREDE;
        }
        return MAPA.NADA;
    }
    if (tile_em("Pier", _x, _y) > 0) return MAPA.MADEIRA;
    if (_col > 0) return (no_acampamento() || (_col >= 80 && _col <= 95)) ? MAPA.AGUA : MAPA.MURO;
    if (tile_em("Calcada", _x, _y) > 0) return MAPA.CALCADA;
    var _est = tile_em("Estrada", _x, _y);
    if (_est >= 96 && _est <= 112) return MAPA.HORTA;      // <<< NOVO: tiles de terra arada do ts_vila
    if (_est > 0) return MAPA.ESTRADA;
    if (tile_em("Areia", _x, _y) > 0)   return MAPA.AREIA;
    if (instancia_no_tile(obj_mato, _tx * TILE, _ty * TILE) != noone) return MAPA.MATO;
    return MAPA.GRAMA;
}

function mapa_preparar(_larg, _alt) {
    var _cols = room_width div TILE, _lins = room_height div TILE;
    var _p = clamp(floor(min(_larg / _cols, _alt / _lins)), 4, 16);
    global.mapa_p = _p;
    if (surface_exists(global.mapa_folha)) surface_free(global.mapa_folha);
    global.mapa_folha = surface_create(_cols * _p, _lins * _p);

    var _dentro = (layer_get_id("Piso") != -1);
    var _mina   = _dentro && (array_get_index(global.salas_escuras, room_get_name(room)) != -1);

    // cor do chão e do contorno, na ordem do enum MAPA
    var _cor = [make_color_rgb(176, 150, 112), make_color_rgb(202, 208, 146), make_color_rgb(158, 182, 104), make_color_rgb(244, 224, 172),
                make_color_rgb(220, 180, 122), make_color_rgb(178, 128, 84), make_color_rgb(196, 188, 184), make_color_rgb(232, 208, 164), make_color_rgb(176, 124, 76),
                make_color_rgb(118, 178, 196), make_color_rgb(150, 142, 150), make_color_rgb(136, 116, 112)];
    var _fio = [];
    for (var i = 0; i < array_length(_cor); i++) _fio[i] = merge_color(_cor[i], MAPA_TINTA, (i >= MAPA.PISO) ? 0.85 : 0.42);

    // guarda o chão numa grade, com uma borda extra em volta
    var _g = [];
    for (var i = 0; i < _cols + 2; i++) for (var j = 0; j < _lins + 2; j++) _g[i][j] = mapa_chao(i - 1, j - 1);
    if (!_dentro) {   // ao ar livre o chão continua para fora: sem contorno na beira da folha
        for (var i = 0; i < _cols + 2; i++) { _g[i][0] = _g[i][1]; _g[i][_lins + 1] = _g[i][_lins]; }
        for (var j = 0; j < _lins + 2; j++) { _g[0][j] = _g[1][j]; _g[_cols + 1][j] = _g[_cols][j]; }
    }

    surface_set_target(global.mapa_folha);
    draw_clear_alpha(c_black, 0);
    draw_set_alpha(1);

    // ---------- 1) as cores ----------
    for (var i = 1; i <= _cols; i++) for (var j = 1; j <= _lins; j++) {
        var _c = _g[i][j];
        if (_c == MAPA.NADA && !_mina) continue;             // fora da casa: fica o papel
        draw_set_color(_cor[_c]);
        draw_rectangle((i - 1) * _p, (j - 1) * _p, i * _p - 1, j * _p - 1, false);
    }

    // ---------- 2) detalhes a tinta (o "sorteio" usa a posição, então sai sempre igual) ----------
    for (var i = 1; i <= _cols; i++) for (var j = 1; j <= _lins; j++) {
        var _c = _g[i][j], _x = (i - 1) * _p, _y = (j - 1) * _p;
        var _r = (i * 73 + j * 151 + i * j * 7) mod 16;
        var _dx = _r mod max(1, _p - 5), _dy = (_r * 5) mod max(1, _p - 3);
        draw_set_color(merge_color(_cor[_c], MAPA_TINTA, 0.34));
        switch (_c) {
            case MAPA.NADA:                                   // rocha da mina: riscos
                if (_mina && _r < 6) { draw_rectangle(_x + _dx, _y + _dy, _x + _dx + 3, _y + _dy, false); draw_rectangle(_x + _dx + 3, _y + _dy + 1, _x + _dx + 4, _y + _dy + 1, false); }
            break;
            case MAPA.GRAMA: if (_r < 2) mapa_tufo(_x + _dx, _y + _dy); break;
            case MAPA.MATO:  mapa_tufo(_x + 1 + (j mod 2) * 3, _y + 3); break;
            case MAPA.AREIA: if (_r < 5) draw_rectangle(_x + _dx, _y + _dy, _x + _dx + 1, _y + _dy, false); break;
            case MAPA.ESTRADA: if (_r < 4) draw_rectangle(_x + _dx, _y + _dy, _x + _dx + 2, _y + _dy, false); break;
            case MAPA.HORTA:                                  // sulcos e folhinhas   // <<< NOVO
                draw_rectangle(_x, _y + _p - 2, _x + _p - 1, _y + _p - 2, false);
                draw_set_color(make_color_rgb(98, 146, 66));
                draw_rectangle(_x + 1 + (_r mod 2), _y + 1, _x + 2 + (_r mod 2), _y + 3, false);
                draw_rectangle(_x + _p - 3, _y + 2, _x + _p - 2, _y + 3, false);
            break;
            case MAPA.CALCADA:                                // pedras em fileiras desencontradas
            case MAPA.MURO:
                draw_set_color(merge_color(_cor[_c], MAPA_TINTA, 0.22));
                draw_rectangle(_x, _y + _p - 1, _x + _p - 1, _y + _p - 1, false);
                draw_rectangle(_x + ((j mod 2) ? 2 : _p div 2 + 1), _y, _x + ((j mod 2) ? 2 : _p div 2 + 1), _y + _p - 1, false);
            break;
            case MAPA.PISO:
                draw_set_color(merge_color(_cor[_c], MAPA_TINTA, 0.13));
                draw_rectangle(_x, _y + _p - 1, _x + _p - 1, _y + _p - 1, false);
                if (_r < 5) draw_rectangle(_x + _dx, _y, _x + _dx, _y + _p - 1, false);
            break;
            case MAPA.MADEIRA: draw_rectangle(_x, _y + _p div 2, _x + _p - 1, _y + _p div 2, false); break;
            case MAPA.AGUA:                                   // ondinhas
                if ((i + j * 2) mod 5 == 0) {
                    draw_set_color(make_color_rgb(214, 240, 240));
                    draw_rectangle(_x + 1, _y + _p div 2, _x + 2, _y + _p div 2, false);
                    draw_rectangle(_x + 3, _y + _p div 2 - 1, _x + 4, _y + _p div 2 - 1, false);
                    draw_rectangle(_x + 5, _y + _p div 2, _x + 6, _y + _p div 2, false);
                }
            break;
        }
    }

    // ---------- 3) contornos, com os cantos arredondados ----------
    for (var i = 1; i <= _cols; i++) for (var j = 1; j <= _lins; j++) {
        var _c = _g[i][j], _x = (i - 1) * _p, _y = (j - 1) * _p, _f = _p - 1;
        if (_c == MAPA.NADA) continue;
        var _e = _g[i - 1][j], _d = _g[i + 1][j], _s = _g[i][j - 1], _b = _g[i][j + 1];
        draw_set_color(_fio[_c]);
        if (_e < _c) draw_rectangle(_x, _y, _x, _y + _f, false);
        if (_d < _c) draw_rectangle(_x + _f, _y, _x + _f, _y + _f, false);
        if (_s < _c) draw_rectangle(_x, _y, _x + _f, _y, false);
        if (_b < _c) draw_rectangle(_x, _y + _f, _x + _f, _y + _f, false);
        if (_c == MAPA.PAREDE || _c == MAPA.MURO) continue;   // o que foi construído tem canto reto
        // canto de fora: os dois vizinhos são outro chão. Corta 3 pixels e refaz a linha na diagonal.
        for (var k = 0; k < 4; k++) {
            var _vh = (k mod 2) ? _d : _e, _vv = (k div 2) ? _b : _s;
            if (_vh >= _c || _vv >= _c) continue;
            var _cx = (k mod 2) ? _x + _f : _x, _cy = (k div 2) ? _y + _f : _y;
            var _sx = (k mod 2) ? -1 : 1, _sy = (k div 2) ? -1 : 1;
            draw_set_color(_cor[_vh]);
            for (var a = 0; a < 3; a++) for (var b = 0; b < 3 - a; b++) mapa_ponto(_cx + a * _sx, _cy + b * _sy);
            draw_set_color(_fio[_c]);
            mapa_ponto(_cx + 2 * _sx, _cy + _sy);  mapa_ponto(_cx + _sx, _cy + 2 * _sy);
        }
    }

    // ---------- 4) carimbos: de cima para baixo, para o da frente cobrir o de trás ----------
    var _lista = [];
    with (all) {
        var _par = object_is_ancestor(object_index, obj_parede), _obj = object_index;
        var _fx = x + TILE / 2, _fy = y + TILE;
        if (_obj == obj_telhado) {
            if (instancia_no_tile(obj_telhado, x - TILE, y) != noone || instancia_no_tile(obj_telhado, x, y - TILE) != noone) continue;
            var _q = max(0, array_get_index(["casa", "verde", "azul", "palha", "forja", "celeiro", "farmacia"], variable_instance_exists(id, "casa_tipo") ? casa_tipo : "casa"));
            array_push(_lista, { t: "casa", n: _q, x: x + TILE * 2.5, y: y + TILE * 4 });
        } else if (_obj == obj_tenda) {
            if (instancia_no_tile(obj_tenda, x - TILE, y) != noone || instancia_no_tile(obj_tenda, x, y - TILE) != noone) continue;
            array_push(_lista, { t: "carimbo", n: CARIMBO.TENDA, x: x + TILE * 1.5, y: y + TILE * 2 });
        } else if (_dentro && !_mina && (_par || object_is_ancestor(_obj, obj_enfeite)) && _obj != obj_bloqueio && sprite_exists(sprite_index)) {
            // dentro de casa há espaço: usa o próprio desenho do móvel
            var _w = sprite_get_width(sprite_index), _h = sprite_get_height(sprite_index);
            var _l = max(1, round(_w / TILE)) * TILE, _enf = object_is_ancestor(_obj, obj_enfeite);
            array_push(_lista, { t: "movel", n: sprite_index, x: x + (_l - _w) / 2, y: y + TILE - _h - ((_enf && _obj != obj_tapete_grande) ? sobe : 0), ordem: _enf ? -1000 + y : y + TILE });
        } else {
            var _n = mapa_carimbo_de(_obj);
            if (_n == CARIMBO.ARVORE && ((x div TILE) * 7 + (y div TILE) * 3) mod 5 < 2) _n = CARIMBO.PINHEIRO;
            if (_n >= 0) array_push(_lista, { t: "carimbo", n: _n, x: _fx, y: _fy });
        }
    }
    array_sort(_lista, function(_a, _b) { return (_a[$ "ordem"] ?? _a.y) - (_b[$ "ordem"] ?? _b.y); });
    var _e2 = _p / TILE;
    for (var i = 0; i < array_length(_lista); i++) {
        var _o = _lista[i];
        switch (_o.t) {
            case "carimbo": mapa_carimbar(_o.n, _o.x * _e2, _o.y * _e2 + 1); break;
            case "casa":    draw_sprite_part(spr_mapa_casas, 0, _o.n * 48, 0, 48, 40, round(_o.x * _e2 - 24), round(_o.y * _e2 - 39)); break;
            case "movel":   desenhar_canto(_o.n, 0, _o.x * _e2, _o.y * _e2, _e2); break;
        }
    }
    draw_set_color(c_white);
    surface_reset_target();
}

function mapa_ponto(_x, _y) { draw_rectangle(_x, _y, _x, _y, false); }

function mapa_tufo(_x, _y) {   // três folhinhas de capim
    draw_rectangle(_x, _y + 1, _x, _y + 2, false);
    draw_rectangle(_x + 2, _y, _x + 2, _y + 2, false);
    draw_rectangle(_x + 4, _y + 1, _x + 4, _y + 2, false);
}

// Uma pessoa no mapa: a miniatura dela em cima de uma base colorida
function mapa_miniatura(_pers, _x, _y, _dir, _cor) {
    draw_set_color(MAPA_TINTA);
    draw_ellipse(_x - 9, _y - 4, _x + 9, _y + 4, false);
    draw_set_color(_cor);
    draw_ellipse(_x - 8, _y - 3, _x + 8, _y + 3, false);
    desenhar_personagem(_pers, round(_x) - 8, round(_y) - 15, _dir, 0, 1);
}

// _x, _y = canto da mesa (592x256)
function mapa_desenhar(_x, _y, _tempo, _refazer) {
    draw_sprite_part(spr_mapa_mesa, 0, 0, 0, 592, 256, _x, _y);

    // área livre do pergaminho, à direita da linha tracejada
    var _ax1 = _x + 150, _ax2 = _x + 550, _ay1 = _y + 34, _ay2 = _y + 228;
    if (_refazer || !surface_exists(global.mapa_folha)) mapa_preparar(_ax2 - _ax1, _ay2 - _ay1);
    var _w = surface_get_width(global.mapa_folha), _h = surface_get_height(global.mapa_folha);
    var _ox = floor((_ax1 + _ax2 - _w) / 2), _oy = floor((_ay1 + _ay2 - _h) / 2), _e = global.mapa_p / TILE;
    var _dentro = (layer_get_id("Piso") != -1) && (array_get_index(global.salas_escuras, room_get_name(room)) == -1);

    if (!_dentro) {   // moldura a tinta em volta
        draw_set_color(MAPA_TINTA);
        draw_rectangle(_ox - 4, _oy - 4, _ox + _w + 3, _oy + _h + 3, false);
        draw_set_color(make_color_rgb(236, 216, 172));
        draw_rectangle(_ox - 3, _oy - 3, _ox + _w + 2, _oy + _h + 2, false);
        draw_set_color(MAPA_TINTA);
        draw_rectangle(_ox - 1, _oy - 1, _ox + _w, _oy + _h, false);
    }
    draw_surface(global.mapa_folha, _ox, _oy);

    // ---------- o que se mexe ----------
    var _mx = mouse_gui_x(), _my = mouse_gui_y(), _dica = "";
    with (obj_porta) {
        var _px = _ox + (x + TILE / 2) * _e, _py = _oy + (y + TILE) * _e;
        if (tipo != "madeira") mapa_carimbar(CARIMBO.PORTA, clamp(_px, _ox + 9, _ox + _w - 9), max(_py, _oy + 20));   // a da casa já está no desenho dela
        if (point_distance(_mx, _my, _px, _py - 8) < 10) _dica = "Vai para: " + (global.nomes_salas[$ destino] ?? "?");
    }
    with (obj_npc) {
        if (!visible) continue;      // <<< NOVO: está dormindo em casa
        if (variable_instance_exists(id, "sem_retrato") && sem_retrato) continue;   // placas e fogueira já foram carimbadas
        var _px = _ox + (x + TILE / 2) * _e, _py = _oy + (y + TILE) * _e;
        mapa_miniatura(pers, _px, _py, DIR.BAIXO, make_color_rgb(240, 196, 72));
        if (point_distance(_mx, _my, _px, _py - 7) < 10) _dica = nome;
    }
    with (obj_inimigo_mapa) {
        var _px = _ox + (x + TILE / 2) * _e, _py = _oy + (y + TILE) * _e;
        mapa_carimbar(CARIMBO.CAVEIRA, _px, _py + 2 + sin(_tempo / 14 + x) * 1.5);
        if (point_distance(_mx, _my, _px, _py - 8) < 10) _dica = "Perigo: " + visual.nome;
    }
    if (instance_exists(obj_player)) {
        var _px = _ox + (obj_player.x + TILE / 2) * _e, _py = _oy + (obj_player.y + TILE) * _e;
        // onda azul saindo da base, para achar o herói num instante
        var _on = (_tempo mod 60) / 60;
        draw_set_alpha(1 - _on);
        draw_set_color(make_color_rgb(52, 116, 220));
        draw_ellipse(_px - 9 - _on * 10, _py - 4 - _on * 5, _px + 9 + _on * 10, _py + 4 + _on * 5, true);
        draw_set_alpha(1);
        mapa_miniatura(global.grupo[0], _px, _py, obj_player.dir, make_color_rgb(84, 156, 255));
        var _sy = round(_py - 25 + sin(_tempo / 9) * 2);
        draw_set_color(MAPA_TINTA);
        draw_triangle(_px - 6, _sy, _px + 6, _sy, _px, _sy + 8, false);
        draw_set_color(make_color_rgb(84, 156, 255));
        draw_triangle(_px - 4, _sy + 1, _px + 4, _sy + 1, _px, _sy + 6, false);
        if (point_distance(_mx, _my, _px, _py - 7) < 10) _dica = "Você está aqui";
    }

    // ---------- nome do lugar, na fita ----------
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    var _nome = nome_sala(room);
    ui_fita(floor((_ax1 + _ax2) / 2 - string_width(_nome) / 2 - 26), _y - 4, _nome, make_color_rgb(172, 58, 58));

    // ---------- agulha da bússola (balança de leve) ----------
    var _bx = _x + 85, _by = _y + 69, _an = 90 + sin(_tempo / 25) * 7;
    var _lx = lengthdir_x(4, _an + 90), _ly = lengthdir_y(4, _an + 90);
    draw_set_color(make_color_rgb(206, 48, 48));
    draw_triangle(_bx + lengthdir_x(20, _an), _by + lengthdir_y(20, _an), _bx + _lx, _by + _ly, _bx - _lx, _by - _ly, false);
    draw_set_color(make_color_rgb(68, 62, 84));
    draw_triangle(_bx - lengthdir_x(20, _an), _by - lengthdir_y(20, _an), _bx + _lx, _by + _ly, _bx - _lx, _by - _ly, false);
    draw_set_color(make_color_rgb(240, 196, 72));
    draw_circle(_bx, _by, 2.5, false);

    // ---------- legenda ----------
    var _leg = ["Você", "Pessoas", "Perigo", "Saída"];
    if (sala_ao_ar_livre()) array_push(_leg, "Mato");
    draw_set_valign(fa_middle);
    for (var i = 0; i < array_length(_leg); i++) {
        var _ly2 = _y + 126 + i * 23, _lx2 = _x + 48;
        switch (_leg[i]) {
            case "Você":    mapa_miniatura(global.grupo[0], _lx2, _ly2 + 7, DIR.BAIXO, make_color_rgb(84, 156, 255)); break;
            case "Pessoas":
                draw_set_color(MAPA_TINTA);                  draw_circle(_lx2, _ly2, 6, false);
                draw_set_color(make_color_rgb(240, 196, 72)); draw_circle(_lx2, _ly2, 5, false);
            break;
            case "Perigo":  mapa_carimbar(CARIMBO.CAVEIRA, _lx2, _ly2 + 11); break;
            case "Saída":   mapa_carimbar(CARIMBO.PORTA, _lx2, _ly2 + 11); break;
            case "Mato":
                draw_set_color(MAPA_TINTA);                    draw_rectangle(_lx2 - 8, _ly2 - 7, _lx2 + 8, _ly2 + 7, false);
                draw_set_color(make_color_rgb(158, 182, 104)); draw_rectangle(_lx2 - 7, _ly2 - 6, _lx2 + 7, _ly2 + 6, false);
                draw_set_color(make_color_rgb(120, 136, 84));
                mapa_tufo(_lx2 - 5, _ly2 - 3);  mapa_tufo(_lx2 + 1, _ly2 + 1);
            break;
        }
        draw_set_color(BALAO_TINTA);
        texto_ajustado(_lx2 + 16, _ly2, _leg[i], 74);
    }

    // ---------- dica ao passar o mouse ----------
    if (_dica != "") {
        var _tw = string_width(_dica) + 20, _tx = clamp(_mx + 10, _x, _x + 592 - _tw), _ty = max(_my - 28, _y);
        ui_moldura(UI.PLACA, _tx, _ty, _tx + _tw, _ty + 22);
        draw_set_color(c_white);
        draw_text(_tx + 10, _ty + 11, _dica);
    }
    draw_set_color(c_white);
}
