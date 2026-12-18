/// obj_combate — Draw GUI
usar_fonte();
draw_set_valign(fa_top);

var _dourado = make_color_rgb(255, 220, 140);
var _cinza   = make_color_rgb(170, 170, 185);

// ---------- CENÁRIO ----------
// o céu acompanha o ciclo de dia e noite
var _ceu = ciclo_cores_ceu();
draw_rectangle_color(0, 0, GUI_W, 200, _ceu[0], _ceu[0], _ceu[1], _ceu[1], false);
draw_rectangle_color(0, 200, GUI_W, GUI_H,
    make_color_rgb(70, 95, 60), make_color_rgb(70, 95, 60),
    make_color_rgb(50, 70, 45), make_color_rgb(50, 70, 45), false);
draw_set_color(make_color_rgb(60, 80, 50));
draw_ellipse(60, 150, 290, 280, false);
draw_ellipse(420, 150, 630, 280, false);

// anel dourado no chão embaixo de quem está com o mouse em cima
if (hover_combatente != undefined && estado != "fim") {
    var _hc = hover_combatente;
    draw_set_alpha(0.6 + 0.3 * sin(current_time / 150));
    draw_set_color(make_color_rgb(255, 210, 110));
    draw_ellipse(_hc.pos_x - 28, _hc.pos_y - 6, _hc.pos_x + 28, _hc.pos_y + 8, true);
    draw_ellipse(_hc.pos_x - 27, _hc.pos_y - 5, _hc.pos_x + 27, _hc.pos_y + 7, true);
    draw_set_alpha(1);
}

var _alvos = (estado == "alvo") ? alvos_validos() : [];
var _alvo_atual = (array_length(_alvos) > 0) ? _alvos[ciclo(alvo_sel, array_length(_alvos))] : undefined;

// ---------- INIMIGOS ----------
draw_set_halign(fa_center);
for (var i = 0; i < array_length(inimigos); i++) {
    var _e = inimigos[i];
    if (!_e.vivo() && _e.flash <= 0) continue;
    if (_e.flash > 0 && (_e.flash div 2) mod 2 == 0) continue;   // pisca ao levar dano
    desenhar_inimigo(_e.dados, _e.pos_x - 32, _e.pos_y - 64, 4);
    if (_e.vivo()) {
        draw_healthbar(_e.pos_x - 24, _e.pos_y + 2, _e.pos_x + 24, _e.pos_y + 6,
            _e.vida / _e.stat("vida_max") * 100, c_black, c_red, c_lime, 0, true, true);
    }
}

// ---------- GRUPO ----------
for (var i = 0; i < array_length(grupo); i++) {
    var _p = grupo[i];
    var _dx = (_p == atual && estado != "mensagem") ? -14 : 0;   // quem age dá um passo à frente
    draw_set_alpha(_p.vivo() ? 1 : 0.35);
    if (!(_p.flash > 0 && (_p.flash div 2) mod 2 == 0)) {
        desenhar_personagem(_p, _p.pos_x - 32 + _dx, _p.pos_y - 64, DIR.ESQUERDA, current_time / 400, 4);
    }
    draw_set_alpha(1);
}

// cursor de alvo
if (_alvo_atual != undefined) {
    var _bx = _alvo_atual.pos_x, _by = _alvo_atual.pos_y - 76 + sin(current_time / 120) * 3;
    draw_set_color(_dourado);
    draw_triangle(_bx - 8, _by, _bx + 8, _by, _bx, _by + 10, false);
    draw_text(_bx, _by - 20, _alvo_atual.nome);
}

// números de dano / cura
for (var i = 0; i < array_length(numeros); i++) {
    var _n = numeros[i];
    draw_set_alpha(min(1, _n.t / 15));
    draw_set_color(c_black);
    draw_text(_n.x + 1, _n.y + 1, _n.txt);
    draw_set_color(_n.cor);
    draw_text(_n.x, _n.y, _n.txt);
}
draw_set_alpha(1);
draw_set_halign(fa_left);

// ---------- PAINEL DE BAIXO ----------
// Mensagem
desenhar_caixa(148, 264, 380, 352);
draw_set_color(c_white);
draw_text_ext(160, 272, mensagem, 18, 210);

// Comandos
desenhar_caixa(8, 264, 140, 352);
if (estado == "menu" || estado == "alvo" || estado == "item") {
    for (var i = 0; i < array_length(menu_opcoes); i++) {
        var _sel = (i == menu_sel);
        var _txt = menu_opcoes[i];
        if (_sel) {
            var _cr = comando_rect(i);
            draw_set_alpha(0.18); draw_set_color(_dourado);
            draw_rectangle(_cr[0], _cr[1], _cr[2], _cr[3], false);
            draw_set_alpha(1);
        }
        if (i == 1 && atual.recarga > 0) _txt += " (" + string(atual.recarga) + ")";
        draw_set_color(_sel ? _dourado : _cinza);
        draw_text(32, 270 + i * 16, _txt);
        if (_sel) draw_text(16, 270 + i * 16, ">");
    }
}

// Lista de itens (substitui a mensagem)
if (estado == "item") {
    desenhar_caixa(148, 264, 380, 352);
    for (var i = 0; i < array_length(item_lista); i++) {
        var _sel = (i == item_sel);
        var _id = item_lista[i];
        draw_set_color(_sel ? _dourado : _cinza);
        draw_text(176, 270 + i * 16, global.itens[$ _id].nome + " x" + string(inv_contar(_id)));
        if (_sel) draw_text(160, 270 + i * 16, ">");
    }
}

// Status do grupo
desenhar_caixa(388, 264, 632, 352);
for (var i = 0; i < array_length(grupo); i++) {
    var _p = grupo[i];
    var _y = 270 + i * 20;
    draw_set_color(_p == atual ? _dourado : c_white);
    draw_text(400, _y, _p.nome);
    draw_healthbar(480, _y + 4, 560, _y + 12, _p.vida / _p.stat("vida_max") * 100,
        c_black, c_red, c_lime, 0, true, true);
    draw_set_color(_cinza);
    draw_text(568, _y, string(_p.vida) + "/" + string(_p.stat("vida_max")));
}

// dica ao passar o mouse sobre alguém
if (hover_combatente != undefined && estado != "fim") {
    var _hc  = hover_combatente;
    var _l1  = _hc.nome + "   " + string(_hc.vida) + "/" + string(_hc.stat("vida_max"));
    var _l2  = "";
    if (estado == "menu" && _hc.lado == "inimigo") _l2 = "Clique para atacar";
    if (estado == "alvo") _l2 = "Clique para escolher";
    var _tw  = max(string_width(_l1), string_width(_l2)) + 20;
    var _th  = (_l2 == "") ? 24 : 42;
    var _tx  = clamp(mouse_gui_x() + 14, 4, GUI_W - _tw - 4);
    var _ty  = clamp(mouse_gui_y() - _th - 8, 4, GUI_H - _th - 4);
    desenhar_caixa(_tx, _ty, _tx + _tw, _ty + _th);
    draw_set_halign(fa_left);
    draw_set_color(c_white);
    draw_text(_tx + 10, _ty + 5, _l1);
    if (_l2 != "") { draw_set_color(_dourado); draw_text(_tx + 10, _ty + 23, _l2); }
}

if (estado == "fim" && (current_time div 400) mod 2 == 0) {
    draw_set_color(_dourado);
    draw_set_halign(fa_right);
    draw_text(374, 334, "[" + tecla_da_acao("confirmar") + "]");
    draw_set_halign(fa_left);
}
draw_set_color(c_white);
