// =====================================================================
//  scr_sombras  —  sombras com a forma de cada personagem e objeto
//
//  A sombra é o próprio desenho, "deitado" no chão por uma matriz e pintado
//  de uma cor só. De dia ela segue o sol; à noite segue a lua (fraquinha)
//  e foge das luzes do chão (postes, fornalha e fogueira).
//
//  Tudo vai primeiro para uma superfície (uma imagem na memória) e só depois
//  para a tela. Assim duas sombras que se cruzam não ficam mais escuras.
// =====================================================================

#macro SOMBRA_COR make_color_rgb(20, 10, 40)   // arroxeada, não preta

global.sup_sombra = -1;

// Quem faz sombra. Os filhos entram junto (árvore, casa e poste são filhos de obj_parede).
global.sombra_objetos = [obj_parede, obj_npc, obj_inimigo_mapa, obj_player, obj_seguidor, obj_galinha];

// Para onde vai a sombra do sol ou da lua agora.
// sx, sy = quanto a sombra anda no chão para cada pixel de altura do objeto.
function sombra_ceu() {
    if (instance_exists(obj_camp)) return { sx: 0.5, sy: -0.4, alpha: 0.12 };   // lá é sempre noite
    if (!sala_ao_ar_livre())       return { sx: 0,   sy: 0,    alpha: 0 };      // dentro de casa

    var _h   = global.hora;
    var _sol = (_h >= 5.5 && _h < 18.5);
    // _t: 0 = acabou de nascer, 1 = está se pondo
    var _t   = _sol ? (_h - 5.5) / 13 : (((_h + 24 - 18.5) mod 24) / 11);
    var _lado = cos(pi * _t);                    // 1 ao nascer, 0 no alto, -1 ao se pôr
    return {
        sx: -_lado * (_sol ? 1.4 : 0.9),         // nasce à direita, então a sombra vai para a esquerda
        sy: -lerp(0.35, 0.55, abs(_lado)),       // mais comprida com o sol baixo
        alpha: (_sol ? 0.34 : 0.15) * clamp(sin(pi * _t) * 4, 0, 1)   // some no horizonte
    };
}

// Desenha a instância atual deitada no chão. _base = o y dos pés.
function sombra_projetar(_base, _sx, _sy, _alpha, _vx, _vy) {
    // x novo = x + altura * sx  |  y novo = base + altura * sy  |  altura = base - y
    matrix_set(matrix_world, [
        1,                0,                      0, 0,
        -_sx,             -_sy,                   0, 0,
        0,                0,                      1, 0,
        _sx * _base - _vx, _base * (1 + _sy) - _vy, 0, 1
    ]);
    draw_set_alpha(_alpha);
    event_perform(ev_draw, ev_draw_normal);      // o próprio Draw do objeto, com equipamentos e tudo
}

function sombras_desenhar() {
    var _cam = view_camera[0];
    var _vx = camera_get_view_x(_cam), _vy = camera_get_view_y(_cam);
    if (!surface_exists(global.sup_sombra)) global.sup_sombra = surface_create(CAM_W, CAM_H);

    var _ceu   = sombra_ceu();
    var _luzes = luzes_lista();
    var _normal = matrix_get(matrix_world);

    surface_set_target(global.sup_sombra);
    draw_clear_alpha(SOMBRA_COR, 0);
    gpu_set_fog(true, SOMBRA_COR, 0, 0);         // pinta qualquer desenho com uma cor só
    gpu_set_blendequation(bm_eq_max);            // onde duas sombras se cruzam, vale a mais forte

    for (var o = 0; o < array_length(global.sombra_objetos); o++) with (global.sombra_objetos[o]) {
        if (object_index == obj_fogueira || object_index == obj_bloqueio || object_index == obj_casa) continue;
        if (x < _vx - 112 || x > _vx + CAM_W + 80 || y < _vy - 80 || y > _vy + CAM_H + 64) continue;   // fora da tela

        // <<< NOVO: móvel encostado na parede: só uma faixa escura nos pés
        if (object_is_ancestor(object_index, obj_movel) && sala_casa()) {
            draw_set_alpha(0.3);
            draw_rectangle(x + 1 - _vx, y + TILE - 2 - _vy, x + larg * TILE - 2 - _vx, y + TILE + 1 - _vy, false);
            continue;
        }

        // tamanho no chão: a maioria ocupa 1 tile
        var _alt = TILE, _larg = TILE, _enc = 1;
        if (object_index == obj_telhado)   { _alt = 64; _larg = 80; _enc = 0.6; }   // casa: sombra mais curta
        else if (object_is_ancestor(object_index, obj_movel)) _larg = larg * TILE;   // <<< NOVO: banco, carroça...
        else if (object_index == obj_tenda) { _alt = 32; _larg = 48; _enc = 0.7; }
        // <<< NOVO: NPC andando: a sombra acompanha o desenho, que ainda não chegou no tile
        var _px = x, _py = y;
        if (object_is_ancestor(object_index, obj_npc)) { _px += desl_x; _py += desl_y; }
        var _base = _py + _alt - 1;

        // 1) sol ou lua
        if (_ceu.alpha > 0.01) sombra_projetar(_base, _ceu.sx * _enc, _ceu.sy * _enc, _ceu.alpha, _vx, _vy);

        // 2) cada luz do chão por perto empurra a sombra para o lado oposto
        if (object_index != obj_telhado) {
            var _bx = _px + _larg / 2;
            for (var i = 0; i < array_length(_luzes); i++) {
                var _l = _luzes[i];
                if (!_l.sombra) continue;
                var _d = point_distance(_l.chao_x, _l.chao_y, _bx, _base);
                if (_d < 8) continue;                                 // é o próprio poste
                var _f = _l.forca * (1 - _d / (_l.raio * 1.3));       // perto = forte, longe = some
                if (_f <= 0.02) continue;
                var _dir = point_direction(_l.chao_x, _l.chao_y, _bx, _base);
                sombra_projetar(_base, lengthdir_x(1, _dir) * _enc, lengthdir_y(0.8, _dir) * _enc, 0.6 * _f, _vx, _vy);
            }
        }

        // 3) manchinha embaixo dos pés, sempre: prende o personagem no chão
        matrix_set(matrix_world, _normal);
        if (_larg == TILE && object_index != obj_cerca && object_index != obj_parede) {
            draw_set_alpha(0.25);
            draw_ellipse(_px + 2 - _vx, _base - 2 - _vy, _px + 12 - _vx, _base + 1 - _vy, false);
        }
    }

    matrix_set(matrix_world, _normal);
    gpu_set_blendequation(bm_eq_add);
    gpu_set_fog(false, c_black, 0, 0);
    surface_reset_target();
    draw_set_alpha(1);
    draw_set_color(c_white);
    draw_surface(global.sup_sombra, _vx, _vy);
}
