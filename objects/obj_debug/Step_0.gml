/// obj_debug — Step
// F1 ou Ctrl+D: abre e fecha o painel (Ctrl+D ajuda em notebook que usa a tecla Fn)
if (keyboard_check_pressed(vk_f1) || (keyboard_check(vk_control) && keyboard_check_pressed(ord("D")))) {
    global.debug = !global.debug;
}
if (!global.debug) exit;

// ---------- durante o combate: F9 vence a luta ----------
if (instance_exists(obj_combate)) {
    if (keyboard_check_pressed(vk_f9)) {
        with (obj_combate) {
            if (estado == "menu") {      // só na vez do jogador, para não cortar uma ação no meio
                for (var i = 0; i < array_length(inimigos); i++) inimigos[i].vida = 0;
                proximo_turno();         // percebe que não sobrou inimigo e chama vitoria()
            }
        }
    }
    exit;
}

// O resto só funciona explorando (e nunca no meio de uma troca de sala)
if (!instance_exists(obj_player) || instance_exists(obj_transicao) || global.estado != ESTADO.EXPLORAR) exit;

if (keyboard_check_pressed(vk_f2)) {
    for (var i = 0; i < array_length(global.grupo); i++) {
        global.grupo[i].vida  = global.grupo[i].stat("vida_max");
        global.grupo[i].vigor = global.grupo[i].vigor_max();   // <<< NOVO
    }
    debug_aviso("Grupo curado");
}
if (keyboard_check_pressed(vk_f3)) { global.ouro += 50; debug_aviso("+50 de ouro"); }
if (keyboard_check_pressed(vk_f4)) {
    for (var i = 0; i < array_length(global.grupo); i++) {
        var _p = global.grupo[i];
        _p.ganhar_xp(_p.xp_proximo() - _p.xp);     // exatamente o que falta para subir
    }
    debug_aviso("Grupo subiu para o nível " + string(global.grupo[0].nivel));
}
if (keyboard_check_pressed(vk_f5)) {
    global.hora += 3;
    if (global.hora >= 24) { global.hora -= 24; global.dia++; }
    debug_aviso("Agora são " + ciclo_hora_texto());
}
if (keyboard_check_pressed(vk_f6)) global.debug_colisao    = !global.debug_colisao;
if (keyboard_check_pressed(vk_f7)) global.debug_atravessar = !global.debug_atravessar;
if (keyboard_check_pressed(vk_f8)) global.debug_paz  = !global.debug_paz;
if (keyboard_check_pressed(vk_f11)) {
    inv_adicionar("pocao_vida", 3);
    inv_adicionar("chave_ferro");
    debug_aviso("+3 poções e 1 chave de ferro");
}

// Ctrl + K: recruta a Kimi (até a segunda vila existir)   // <<< NOVO
if (keyboard_check(vk_control) && keyboard_check_pressed(ord("K"))) {
    if (!companheiro_recrutar("kimi")) debug_aviso("A Kimi já está com você");
}

// Ctrl + clique: teleporta para o tile do mouse
if (keyboard_check(vk_control) && mouse_check_button_pressed(mb_left)) {
    var _cam = view_camera[0];
    var _mx  = camera_get_view_x(_cam) + mouse_gui_x() * CAM_W / GUI_W;    // interface -> mundo
    var _my  = camera_get_view_y(_cam) + mouse_gui_y() * CAM_H / GUI_H;
    debug_teleportar(floor(_mx / TILE), floor(_my / TILE));
}

// Estes dois trocam de sala, por isso ficam por último
if (keyboard_check_pressed(vk_f9)) { combate_iniciar(["lobo", "goblin"]); exit; }
if (keyboard_check_pressed(vk_f10)) {
    var _i = 0;
    for (var i = 0; i < array_length(salas); i++) if (salas[i][0] == room_get_name(room)) _i = i + 1;
    var _s = salas[_i mod array_length(salas)];
    trocar_sala(_s[0], _s[1], _s[2], DIR.BAIXO);
}
