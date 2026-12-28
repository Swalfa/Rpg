// =====================================================================
//  scr_desenho  —  desenha personagens em camadas (corpo + equipamentos)
//
//  Layout dos sprites (16x16, origem no CENTRO, 16 frames):   // <<< NOVO
//     frames 0-3 = baixo | 4-7 = esquerda | 8-11 = direita | 12-15 = cima
//  Nomes:  spr_corpo_<raca>   ex: spr_corpo_elfo
//          sprite definido no item  ex: spr_eq_espada_ferro
//  Se o sprite não existir, é desenhado um boneco provisório colorido,
//  então o jogo já roda sem nenhuma arte.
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

function desenhar_personagem(_p, _x, _y, _dir, _anim, _esc) {
    var _alpha = draw_get_alpha();
    var _passo = floor(_anim) mod 2;      // usado só pelo boneco provisório

    // ---------- CORPO (raça) ----------
    // <<< NOVO: companheiro com corpo próprio (ex.: spr_corpo_kimi); sem ele, usa o da raça
    var _comp = _p[$ "comp"] ?? "";
    var _spr  = (_comp != "") ? asset_get_index("spr_corpo_" + _comp) : -1;
    if (_spr == -1) _spr = asset_get_index("spr_corpo_" + _p.raca);
    if (_spr != -1) {
        desenhar_canto(_spr, quadro_dir(_spr, _dir, _anim), _x, _y, _esc);   // <<< NOVO
    } else {
        var _r    = global.racas[$ _p.raca];
        var _pele = _r.cor_pele;
        var _tom  = _p[$ "tom_pele"] ?? 0;
        if (_tom < 0) _pele = merge_color(_pele, c_white, 0.3);
        if (_tom > 0) _pele = merge_color(_pele, c_black, 0.35);
        var _cab  = _p[$ "cor_cabelo"] ?? _r.cor_cabelo;
        // pernas (alternam ao andar)
        px_ret(_x, _y, 5, 13, 7, 16 - _passo, make_color_rgb(70, 50, 40), _esc);
        px_ret(_x, _y, 9, 13, 11, 15 + _passo, make_color_rgb(70, 50, 40), _esc);
        // tronco e braços
        px_ret(_x, _y, 4, 8, 12, 13, make_color_rgb(105, 95, 85), _esc);
        px_ret(_x, _y, 3, 8, 4, 12, _pele, _esc);
        px_ret(_x, _y, 12, 8, 13, 12, _pele, _esc);
        // cabeça
        px_ret(_x, _y, 5, 2, 11, 8, _pele, _esc);
        if (_r.traco == "orelhas") {
            px_ret(_x, _y, 3, 3, 5, 5, _pele, _esc);
            px_ret(_x, _y, 11, 3, 13, 5, _pele, _esc);
        }
        // cabelo
        if (_dir == DIR.CIMA) px_ret(_x, _y, 5, 2, 11, 7, _cab, _esc);
        else                  px_ret(_x, _y, 5, 2, 11, 4, _cab, _esc);
        // olhos
        switch (_dir) {
            case DIR.BAIXO:
                px_ret(_x, _y, 6, 5, 7, 6, c_black, _esc);
                px_ret(_x, _y, 9, 5, 10, 6, c_black, _esc);
            break;
            case DIR.ESQUERDA: px_ret(_x, _y, 5, 5, 6, 6, c_black, _esc); break;
            case DIR.DIREITA:  px_ret(_x, _y, 10, 5, 11, 6, c_black, _esc); break;
        }
        // traços de raça
        if (_dir != DIR.CIMA) {
            if (_r.traco == "barba")  px_ret(_x, _y, 5, 6, 11, 10, _cab, _esc);
            if (_r.traco == "presas") {
                px_ret(_x, _y, 6, 7, 7, 8, c_white, _esc);
                px_ret(_x, _y, 9, 7, 10, 8, c_white, _esc);
            }
        }
        if (_r.traco == "chifres") {
            px_ret(_x, _y, 5, 0, 6, 2, make_color_rgb(50, 30, 40), _esc);
            px_ret(_x, _y, 10, 0, 11, 2, make_color_rgb(50, 30, 40), _esc);
        }
    }

    // ---------- EQUIPAMENTOS (ordem das camadas) ----------
    // <<< NOVO: equipar só muda os status. Herói e companheiros aparecem sempre com a própria roupa.
    // Só os NPCs comuns (guarda, ferreiro...) usam as peças, como figurino: veja obj_npc.
    if (!(_p[$ "figurino"] ?? false)) { draw_set_color(c_white); return; }

    var _ordem = [SLOT.CORPO, SLOT.CABECA, SLOT.ESCUDO, SLOT.ARMA, SLOT.ACESSORIO];
    for (var i = 0; i < array_length(_ordem); i++) {
        var _slot = _ordem[i];
        // <<< NOVO: camada por cima da armadura e embaixo do elmo (ex.: a barba, spr_frente_anao)
        if (_slot == SLOT.CABECA && _spr != -1) {
            var _frente = asset_get_index(string_replace(sprite_get_name(_spr), "spr_corpo_", "spr_frente_"));
            if (_frente != -1) desenhar_canto(_frente, quadro_dir(_frente, _dir, _anim), _x, _y, _esc);
        }
        var _id = _p.equipado[_slot];
        if (_id == undefined) continue;
        var _it = global.itens[$ _id];

        var _spr_eq = asset_get_index(_it.sprite);
        if (_spr_eq != -1) {
            desenhar_canto(_spr_eq, quadro_dir(_spr_eq, _dir, _anim), _x, _y, _esc);   // <<< NOVO
            continue;
        }
        // provisório: blocos coloridos
        var _c = _it.cor;
        var _lado_arma   = (_dir == DIR.ESQUERDA) ? 2 : 13;
        var _lado_escudo = (_dir == DIR.ESQUERDA) ? 12 : 1;
        switch (_slot) {
            case SLOT.CORPO:     px_ret(_x, _y, 4, 8, 12, 13, _c, _esc); break;
            case SLOT.CABECA:    px_ret(_x, _y, 4, 1, 12, 4, _c, _esc); break;
            case SLOT.ARMA:      px_ret(_x, _y, _lado_arma, 4, _lado_arma + 1, 13, _c, _esc); break;
            case SLOT.ESCUDO:    if (_dir != DIR.CIMA) px_ret(_x, _y, _lado_escudo, 8, _lado_escudo + 3, 13, _c, _esc); break;
            case SLOT.ACESSORIO: if (_dir != DIR.CIMA) px_ret(_x, _y, 7, 8, 9, 10, _c, _esc); break;
        }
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
    desenhar_personagem(_p, _x1 + (_w - 16 * _esc) / 2, _y1 + (_h - 16 * _esc) / 2, DIR.BAIXO, 0, _esc);
}
