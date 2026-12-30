// =====================================================================
//  scr_util  —  funções auxiliares usadas no jogo todo
// =====================================================================

function aproximar(_a, _b, _passo) {
    if (_a < _b) return min(_a + _passo, _b);
    return max(_a - _passo, _b);
}

// Mantém um índice de menu dentro de 0..n-1 (dá a volta)
function ciclo(_v, _n) {
    if (_n <= 0) return 0;
    return ((_v mod _n) + _n) mod _n;
}

function dir_para_vetor(_dir) {
    switch (_dir) {
        case DIR.BAIXO:    return [0, 1];
        case DIR.CIMA:     return [0, -1];
        case DIR.ESQUERDA: return [-1, 0];
        default:           return [1, 0];
    }
}

// ---------- Flags de história (missões, escolhas, etc.) ----------
function flag(_nome)            { return global.flags[$ _nome] ?? false; }
function flag_set(_nome, _v = true) { global.flags[$ _nome] = _v; }

// "flag_a|flag_b" -> true se qualquer uma estiver marcada
function flag_alguma(_lista) {
    if (_lista == "") return false;
    var _f = string_split(_lista, "|");
    for (var i = 0; i < array_length(_f); i++) if (flag(string_trim(_f[i]))) return true;
    return false;
}

// ---------- Mouse (coordenadas da interface / GUI) ----------
function mouse_gui_x() { return device_mouse_x_to_gui(0); }
function mouse_gui_y() { return device_mouse_y_to_gui(0); }
function mouse_sobre(_x1, _y1, _x2, _y2) {
    var _mx = mouse_gui_x(), _my = mouse_gui_y();
    var _dentro = _mx >= _x1 && _mx <= _x2 && _my >= _y1 && _my <= _y2;
    if (_dentro) global.cursor_hover = true;   // o cursor brilha em cima de coisas clicáveis
    return _dentro;
}
function clique_em(_x1, _y1, _x2, _y2) {
    return mouse_check_button_pressed(mb_left) && mouse_sobre(_x1, _y1, _x2, _y2);
}
// true quando o mouse se mexeu em cima da área (para não brigar com o teclado)
function hover_em(_x1, _y1, _x2, _y2) {
    return (global.mouse_moveu || mouse_check_button_pressed(mb_left)) && mouse_sobre(_x1, _y1, _x2, _y2);
}

// ---------- Mapa ----------
// Devolve o tile de uma camada de tiles pelo nome (0 = vazio)
function tile_em(_camada, _x, _y) {
    var _lay = layer_get_id(_camada);
    if (_lay == -1) return 0;
    var _tm = layer_tilemap_get_id(_lay);
    if (_tm == -1) return 0;
    return max(0, tilemap_get_at_pixel(_tm, _x, _y));
}

// Procura uma instância exatamente naquele tile (não precisa de máscara/sprite)
function instancia_no_tile(_obj, _x, _y) {
    var _achou = noone;
    with (_obj) {
        if (round(x) == round(_x) && round(y) == round(_y)) _achou = id;
    }
    return _achou;
}

// A instância está na tela, ou perto o bastante para a sombra dela aparecer?   // <<< NOVO
// (o mesmo limite vale para o desenho e para as sombras)
function perto_da_tela() {
    var _vx = camera_get_view_x(view_camera[0]), _vy = camera_get_view_y(view_camera[0]);
    return x >= _vx - 112 && x <= _vx + CAM_W + 80 && y >= _vy - 80 && y <= _vy + CAM_H + 64;
}

// Este obj_telhado é o canto de cima, à esquerda, da casa? É ele que desenha a casa inteira.   // <<< NOVO
// Procurar os vizinhos é caro e casa não anda: a conta é feita uma vez só e fica guardada.
function telhado_canto() {
    if (!variable_instance_exists(id, "canto")) {
        canto = instancia_no_tile(obj_telhado, x - TILE, y) == noone
             && instancia_no_tile(obj_telhado, x, y - TILE) == noone;
    }
    return canto;
}

function posicao_bloqueada(_x, _y) {
    if (_x < 0 || _y < 0 || _x >= room_width || _y >= room_height) return true;
    if (debug_pode_atravessar()) return false;   // F7 do modo debug   // <<< NOVO
    if (tile_em("Colisao", _x + TILE / 2, _y + TILE / 2) > 0) return true;
    if (instancia_no_tile(obj_parede, _x, _y) != noone) return true;   // paredes, árvores, casas
    if (instancia_no_tile(obj_npc, _x, _y) != noone) return true;
    return false;
}

// O mapa mudou e o herói do save ficou em cima de algo? Vai para o tile livre mais perto.   // <<< NOVO
function jogador_desprender() {
    if (!instance_exists(obj_player)) return;
    var _p = obj_player;
    if (!posicao_bloqueada(_p.x, _p.y)) return;
    for (var _r = 1; _r <= 6; _r++) {                       // anéis cada vez maiores em volta dele
        for (var _dx = -_r; _dx <= _r; _dx++) for (var _dy = -_r; _dy <= _r; _dy++) {
            var _x = _p.x + _dx * TILE, _y = _p.y + _dy * TILE;
            if (max(abs(_dx), abs(_dy)) != _r || posicao_bloqueada(_x, _y) || instancia_no_tile(obj_porta, _x, _y) != noone) continue;
            _p.x = _x;       _p.y = _y;
            _p.alvo_x = _x;  _p.alvo_y = _y;
            return;
        }
    }
}

// ---------- Inventário (array de ids de itens, repetidos = quantidade) ----------
function inv_adicionar(_id, _qtd = 1) {
    repeat (_qtd) array_push(global.inventario, _id);
}

function inv_remover(_id) {
    var _i = array_get_index(global.inventario, _id);
    if (_i >= 0) { array_delete(global.inventario, _i, 1); return true; }
    return false;
}

function inv_contar(_id) {
    var _n = 0;
    for (var i = 0; i < array_length(global.inventario); i++) {
        if (global.inventario[i] == _id) _n++;
    }
    return _n;
}

// Itens equipáveis num slot (sem repetir)
function inv_equipaveis(_slot) {
    var _lista = [];
    for (var i = 0; i < array_length(global.inventario); i++) {
        var _id = global.inventario[i];
        var _it = global.itens[$ _id];
        if (_it.tipo == "equip" && _it.slot == _slot && array_get_index(_lista, _id) == -1) {
            array_push(_lista, _id);
        }
    }
    return _lista;
}

function inv_consumiveis() {
    var _lista = [];
    for (var i = 0; i < array_length(global.inventario); i++) {
        var _id = global.inventario[i];
        if (global.itens[$ _id].tipo == "consumivel" && array_get_index(_lista, _id) == -1) {
            array_push(_lista, _id);
        }
    }
    return _lista;
}

function item_bonus(_id, _stat) {
    if (_id == undefined || _id == "") return 0;
    return global.itens[$ _id].bonus[$ _stat] ?? 0;
}

// ---------- Diálogo e combate ----------
function dialogo_iniciar(_id, _npc = noone) {
    var _arvore = global.dialogos[$ _id];
    if (_arvore == undefined) {
        show_debug_message("Diálogo não encontrado: " + string(_id));
        return;
    }
    instance_create_depth(0, 0, -1000, obj_dialogo, { arvore: _arvore, falante: _npc });
}

function combate_iniciar(_inimigos, _flag_vitoria = "", _pode_fugir = true) {
    if (global.estado == ESTADO.COMBATE) return;
    global.estado = ESTADO.COMBATE;
    if (instance_exists(obj_player)) {
        global.retorno = { sala: room, x: obj_player.x, y: obj_player.y, dir: obj_player.dir };
    }
    global.combate = { inimigos: _inimigos, flag_vitoria: _flag_vitoria, pode_fugir: _pode_fugir };
    room_goto(asset_get_index("rm_combate"));
}

function combate_terminar() {
    global.combate = undefined;
    global.estado = ESTADO.EXPLORAR;
    global.bloqueio_input = 5;
    room_goto(global.retorno.sala);
}

// ---------- Visual ----------
function usar_fonte() {
    // Fonte com acentos carregada no obj_jogo (arquivo em Included Files)
    if (variable_global_exists("fonte") && global.fonte != -1) { draw_set_font(global.fonte); return; }
    var _f = asset_get_index("fnt_jogo");
    if (_f != -1) draw_set_font(_f);
}

function desenhar_caixa(_x1, _y1, _x2, _y2) {
    // <<< NOVO: moldura de verdade (scr_ui). Caixa baixa vira uma placa; o resto, painel com estampa.
    if (_y2 - _y1 < 46) ui_moldura(UI.PLACA, _x1, _y1, _x2, _y2);
    else ui_painel(_x1, _y1, _x2, _y2);
    draw_set_alpha(1);
    draw_set_color(c_white);
}

// Texto em uma linha que encolhe para caber na largura   // <<< NOVO
function texto_ajustado(_x, _y, _txt, _larg) {
    var _e = min(1, _larg / max(1, string_width(_txt)));
    draw_text_transformed(_x, _y, _txt, _e, _e, 0);
}
