// =====================================================================
//  scr_desenho  —  desenha personagens, inimigos e retratos
//
//  Personagens: sprites 16x24, origem no CENTRO, 16 quadros:
//     0-3 = baixo | 4-7 = esquerda | 8-11 = direita | 12-15 = cima
//  Companheiro ou NPC: spr_corpo_<comp> (ou spr_corpo_<raca>, se não existir).
//  Herói: montado em peças pelo scr_aparencia. Equipar não muda o desenho.
// =====================================================================

// Desenha um sprite com o canto superior esquerdo em (_x, _y).   // <<< NOVO
// Os sprites têm a origem no centro, mas a grade do jogo usa o canto do tile.
// Aqui somamos a distância do canto até a origem, então qualquer origem funciona.
function desenhar_canto(_spr, _img, _x, _y, _esc = 1) {
    draw_sprite_ext(_spr, _img,
        _x + sprite_get_xoffset(_spr) * _esc,
        _y + sprite_get_yoffset(_spr) * _esc,
        _esc, _esc, 0, c_white, draw_get_alpha());
}

// Uma camada do personagem.   // <<< NOVO
// _x, _y é o canto do quadrado 16x16 onde ele pisa. O sprite é mais alto (24), então sobra
// para CIMA: os pés continuam no mesmo lugar, e colisão, portas e saves não mudam.
// _cor pinta a camada: ela é desenhada em cinza, e o GameMaker multiplica o cinza pela cor.
// _linhas > 0 desenha só as primeiras linhas (o busto, usado nos retratos), a partir de _y.
function desenhar_camada(_spr, _img, _x, _y, _esc, _cor = c_white, _linhas = 0) {
    if (_spr == -1) return;
    var _w = sprite_get_width(_spr), _h = sprite_get_height(_spr);
    if (_linhas > 0) {
        draw_sprite_part_ext(_spr, _img, 0, 0, _w, min(_linhas, _h), _x, _y, _esc, _esc, _cor, draw_get_alpha());
    } else {
        draw_sprite_ext(_spr, _img, _x + sprite_get_xoffset(_spr) * _esc,
            _y + (TILE - _h + sprite_get_yoffset(_spr)) * _esc, _esc, _esc, 0, _cor, draw_get_alpha());
    }
}

// Retângulo na "grade de pixels" 16x16 do boneco (x2/y2 exclusivos)
function px_ret(_x, _y, _x1, _y1, _x2, _y2, _cor, _esc) {
    draw_set_color(_cor);
    draw_rectangle(_x + _x1 * _esc, _y + _y1 * _esc, _x + _x2 * _esc - 1, _y + _y2 * _esc - 1, false);
}

// Qual frame usar: funciona com sprites de 8 frames (2 por direção) ou 16 (4 por direção)   <<< NOVO
function quadro_dir(_spr, _dir, _anim) {
    var _por_dir = max(1, sprite_get_number(_spr) div 4);
    return _dir * _por_dir + (floor(_anim) mod _por_dir);
}

// _x, _y = canto do quadrado 16x16 dos pés. _linhas = 16 desenha só o busto nesse quadrado.   // <<< NOVO
function desenhar_personagem(_p, _x, _y, _dir, _anim, _esc, _linhas = 0) {
    if (_p.comp == "") {
        desenhar_heroi(_p, _x, _y, _dir, _anim, _esc, _linhas);      // montado peça por peça (scr_aparencia)
    } else {
        // companheiro ou NPC: um desenho só. Sem sprite próprio, usa o da raça   // <<< NOVO
        var _spr = asset_get_index("spr_corpo_" + _p.comp);
        if (_spr == -1) _spr = asset_get_index("spr_corpo_" + _p.raca);
        desenhar_camada(_spr, quadro_dir(_spr, _dir, _anim), _x, _y, _esc, c_white, _linhas);
    }
    draw_set_color(c_white);
}

function desenhar_inimigo(_dados, _x, _y, _esc) {
    var _spr = asset_get_index(_dados.sprite);
    if (_spr != -1) {
        var _img = floor(current_time / 250) mod max(1, sprite_get_number(_spr));
        desenhar_canto(_spr, _img, _x, _y, _esc);
        return;
    }
    var _c = _dados.cor;
    px_ret(_x, _y, 2, 6, 14, 15, _c, _esc);       // corpo
    px_ret(_x, _y, 3, 3, 5, 6, _c, _esc);         // orelhas
    px_ret(_x, _y, 11, 3, 13, 6, _c, _esc);
    px_ret(_x, _y, 5, 8, 7, 10, c_red, _esc);     // olhos
    px_ret(_x, _y, 9, 8, 11, 10, c_red, _esc);
    px_ret(_x, _y, 6, 12, 10, 13, c_black, _esc); // boca
    draw_set_color(c_white);
}

// Inimigo com "_tam" pixels de altura, centrado em _x e com os pés em _y.   // <<< NOVO
// Funciona com sprite de qualquer tamanho (16x16, 64x64...) e qualquer origem.
function desenhar_inimigo_grande(_dados, _x, _y, _tam) {
    var _spr = asset_get_index(_dados.sprite);
    if (_spr == -1) { desenhar_inimigo(_dados, _x - _tam / 2, _y - _tam, _tam / 16); return; }
    var _esc = _tam / sprite_get_height(_spr);
    desenhar_inimigo(_dados, _x - sprite_get_width(_spr) / 2 * _esc, _y - sprite_get_height(_spr) * _esc, _esc);   // <<< NOVO
}

// Retrato dentro de um quadro. Usa "spr_retrato_<companheiro>" ou, no herói,   // <<< NOVO
// "spr_retrato_<raça>". Se não existir, mostra o boneco ampliado.
function desenhar_retrato(_p, _x1, _y1, _x2, _y2) {
    var _spr = asset_get_index("spr_retrato_" + ((_p.comp != "") ? _p.comp : _p.raca));
    var _w = _x2 - _x1, _h = _y2 - _y1;
    if (_spr != -1) {
        var _sw = sprite_get_width(_spr), _sh = sprite_get_height(_spr);
        var _e = min(_w / _sw, _h / _sh);
        desenhar_canto(_spr, 0, _x1 + (_w - _sw * _e) / 2, _y1 + (_h - _sh * _e) / 2, _e);   // <<< NOVO
        return;
    }
    var _esc = floor(min(_w, _h) / 16);
    desenhar_personagem(_p, _x1 + (_w - 16 * _esc) / 2, _y1 + (_h - 16 * _esc) / 2, DIR.BAIXO, 0, _esc, 16);   // <<< NOVO: só o busto
}
