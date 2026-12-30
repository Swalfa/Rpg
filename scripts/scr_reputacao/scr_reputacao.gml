// =====================================================================
//  scr_reputacao  —  reputação na vila, emotes sobre o jogador e avisos
//
//  Nos diálogos, coloque numa opção:   reputacao:  10   (positiva)
//                                       reputacao:   0   (neutra)
//                                       reputacao: -10   (negativa)
//  O valor muda a reputação, e um emote aparece em cima do jogador:
//  coração (positiva), reticências (neutra) ou raiva (negativa).
// =====================================================================

function reputacao_niveis() {
    // do pior para o melhor: [limite mínimo, nome, cor]
    return [
        [-999, "Odiado",       make_color_rgb(220, 70, 60)],
        [ -30, "Malvisto",     make_color_rgb(230, 140, 80)],
        [ -10, "Desconhecido", make_color_rgb(190, 190, 200)],
        [  10, "Respeitado",   make_color_rgb(140, 210, 120)],
        [  30, "Herói da vila", make_color_rgb(255, 220, 120)]
    ];
}

// 0 = Odiado ... 4 = Herói da vila
function reputacao_indice() {
    var _n = reputacao_niveis();
    var _i = 0;
    for (var k = 0; k < array_length(_n); k++) if (global.reputacao >= _n[k][0]) _i = k;
    return _i;
}
function reputacao_nome() { var _n = reputacao_niveis(); return _n[reputacao_indice()][1]; }
function reputacao_cor()  { var _n = reputacao_niveis(); return _n[reputacao_indice()][2]; }

// Atalhos para os diálogos
function rep_boa() { return global.reputacao >= 10; }
function rep_ruim() { return global.reputacao <= -10; }

function reputacao_mudar(_valor) {
    global.reputacao = clamp(global.reputacao + _valor, -100, 100);
    if (_valor > 0)      emote_mostrar("positivo");
    else if (_valor < 0) emote_mostrar("negativo");
    else                 emote_mostrar("neutro");

    if (_valor != 0) {
        aviso_mostrar("Reputação na vila " + ((_valor > 0) ? "+" : "") + string(_valor) + "  (" + reputacao_nome() + ")",
                      (_valor > 0) ? make_color_rgb(140, 210, 120) : make_color_rgb(230, 110, 90));
    }
}

// =====================================================================
//  EMOTES em cima do jogador
// =====================================================================
function emote_mostrar(_tipo) {
    global.emote   = _tipo;
    global.emote_t = 0;
}

function emotes_iniciar() {
    global.emote   = "";
    global.emote_t = 0;
    var _pal = {
        k: make_color_rgb(35, 22, 15),    // contorno
        o: c_white,                       // balão
        r: make_color_rgb(220, 50, 60),   // coração / raiva
        p: make_color_rgb(255, 140, 150), // brilho do coração
        c: make_color_rgb(110, 110, 125), // reticências
        R: make_color_rgb(150, 25, 35)    // sombra da raiva
    };
    // balão 15x13 com o símbolo dentro (a "ponta" embaixo aponta para o jogador)
    var _positivo = [
        ".kkkkkkkkkkkkk.",
        "koooooooooooook",
        "kooorrooorroook",
        "koorprrorrrrook",
        "koorprrrrrrrook",
        "koorrrrrrrrrook",
        "kooorrrrrrroook",
        "koooorrrrrooook",
        "kooooorrroooook",
        "koooooorooooook",
        ".kkkkkoookkkkk.",
        ".....kook......",
        "......kk......."
    ];
    var _neutro = [
        ".kkkkkkkkkkkkk.",
        "koooooooooooook",
        "koooooooooooook",
        "koooooooooooook",
        "koooccoccoccook",
        "koooccoccoccook",
        "koooooooooooook",
        "koooooooooooook",
        "koooooooooooook",
        "koooooooooooook",
        ".kkkkkoookkkkk.",
        ".....kook......",
        "......kk......."
    ];
    var _negativo = [
        ".kkkkkkkkkkkkk.",
        "kooorrooorroook",
        "koorrRoooRrrook",
        "koorRoooooRrook",
        "koooooooooooook",
        "koooooooooooook",
        "koorRoooooRrook",
        "koorrRoooRrrook",
        "kooorrooorroook",
        "koooooooooooook",
        ".kkkkkoookkkkk.",
        ".....kook......",
        "......kk......."
    ];
    global.emote_artes = {
        positivo: cursor_montar(_positivo, _pal),
        neutro:   cursor_montar(_neutro, _pal),
        negativo: cursor_montar(_negativo, _pal)
    };
}

function emote_atualizar() {
    if (global.emote != "") {
        global.emote_t++;
        if (global.emote_t > 150) global.emote = "";
    }
}

// Desenha na interface, na posição do jogador na tela (fica por cima do diálogo)
function emote_desenhar() {
    if (global.emote == "" || !instance_exists(obj_player)) return;
    var _cam = view_camera[0];
    var _esc = GUI_W / CAM_W;
    var _sx  = (obj_player.x + TILE / 2 - camera_get_view_x(_cam)) * _esc;
    var _sy  = (obj_player.y - camera_get_view_y(_cam)) * _esc;

    var _t   = global.emote_t;
    // aparece "pulando", flutua um pouco e some no final
    var _pop = (_t < 10) ? 1 + 0.35 * sin(_t / 10 * pi) : 1;
    if (_t < 6) _pop = _t / 6 * 1.2;
    var _a   = (_t > 125) ? 1 - (_t - 125) / 25 : 1;
    var _s   = 2 * _pop;                       // cada pixel do emote = 2 px da interface
    var _ox  = _sx - 7.5 * _s;
    var _oy  = _sy - 30 - 13 * _s - min(_t, 40) * 0.15;

    var _px = global.emote_artes[$ global.emote];
    draw_set_alpha(_a);
    for (var i = 0; i < array_length(_px); i++) {
        var _p = _px[i];
        draw_set_color(_p[2]);
        draw_rectangle(_ox + _p[0] * _s, _oy + _p[1] * _s, _ox + (_p[0] + 1) * _s - 1, _oy + (_p[1] + 1) * _s - 1, false);
    }
    draw_set_alpha(1);
    draw_set_color(c_white);
}

// =====================================================================
//  AVISOS no canto da tela ("Lyra aprova", "Reputação +10"...)
// =====================================================================
function aviso_mostrar(_texto, _cor = c_white, _item = "") {   // <<< NOVO: _item = id do item (ou "ouro") desenhado ao lado
    if (!variable_global_exists("avisos")) global.avisos = [];
    array_push(global.avisos, { texto: _texto, cor: _cor, item: _item, t: 0 });
    if (array_length(global.avisos) > 5) array_delete(global.avisos, 0, 1);
}

function avisos_desenhar() {
    if (!variable_global_exists("avisos")) return;
    if (global.estado == ESTADO.COMBATE) return;   // <<< NOVO: na luta eles esperam, para não cobrir os retratos
    usar_fonte();
    draw_set_halign(fa_left);
    draw_set_valign(fa_middle);
    for (var i = array_length(global.avisos) - 1; i >= 0; i--) {
        var _a = global.avisos[i];
        _a.t++;
        if (_a.t > 200) { array_delete(global.avisos, i, 1); continue; }
    }
    for (var i = 0; i < array_length(global.avisos); i++) {
        var _a  = global.avisos[i];
        var _al = min(1, _a.t / 10, (200 - _a.t) / 25);
        var _x  = 10 - max(0, 10 - _a.t) * 4;
        var _y  = 14 + i * 24;
        var _w  = string_width(_a.texto) + ((_a.item == "") ? 20 : 40);   // <<< NOVO
        ui_moldura(UI.PLACA, _x, _y - 11, _x + _w, _y + 11, _al);   // <<< NOVO
        draw_set_alpha(_al);
        if (_a.item == "") {
            ui_losango(_x, _y, 5, make_color_rgb(12, 8, 18));
            ui_losango(_x, _y, 3.5, _a.cor);
        } else {                                     // <<< NOVO: o item no lugar do losango
            var _ic = item_icone(_a.item);
            desenhar_canto(_ic[0], _ic[1], _x + 9, _y - 8);
        }
        draw_set_color(_a.cor);
        draw_text(_x + ((_a.item == "") ? 10 : 30), _y, _a.texto);
    }
    draw_set_alpha(1);
    draw_set_valign(fa_top);
    draw_set_color(c_white);
}
