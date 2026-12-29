/// obj_melhoria — Draw GUI
usar_fonte();
var _dourado = make_color_rgb(255, 220, 140);
var _cinza   = make_color_rgb(170, 170, 185);
var _verde   = make_color_rgb(120, 230, 120);
var _verm    = make_color_rgb(240, 110, 110);

draw_set_alpha(0.6);
draw_set_color(c_black);
draw_rectangle(0, 0, GUI_W, GUI_H, false);
draw_set_alpha(1);

// ---------- PAINEL 1: abas e lista ----------
desenhar_caixa(12, 12, 334, 348);
draw_set_valign(fa_top);
draw_set_halign(fa_left);
for (var i = 0; i < 2; i++) {
    var _r = aba_rect(i);
    draw_set_color(i == aba ? _dourado : make_color_rgb(110, 106, 126));
    draw_roundrect(_r[0], _r[1], _r[2], _r[3], true);
    draw_set_halign(fa_center);
    draw_text((_r[0] + _r[2]) / 2, _r[1] + 3, NOMES_ABA[i]);
}
draw_set_halign(fa_left);

var _n = array_length(itens);
for (var i = topo; i < min(_n, topo + VISIVEIS); i++) {
    var _y = linha_y(i), _a = itens[i], _s = (i == sel);
    if (_s) {
        draw_set_alpha(0.18);
        draw_set_color(_dourado);
        draw_roundrect(22, _y - 4, 324, _y + 32, false);
        draw_set_alpha(1);
        draw_text(28, _y, ">");
    }
    draw_set_color(_s ? c_white : _cinza);
    texto_ajustado(42, _y, global.itens[$ _a.id_item].nome, 270);
    draw_set_color(make_color_rgb(130, 130, 145));
    var _qtd = (_a.dono == undefined) ? inv_contar(_a.id_item) : 1;
    texto_ajustado(42, _y + 16, (_a.dono != undefined) ? "Com " + _a.dono.nome : "Na mochila" + ((_qtd > 1) ? "  x" + string(_qtd) : ""), 270);
}
draw_set_color(_cinza);
if (topo > 0)             draw_text(306, 42, "^");
if (topo + VISIVEIS < _n) draw_text(306, 300, "v");
texto_ajustado(26, 324, tecla_da_acao("confirmar") + ": melhorar    < >: aba    " + tecla_da_acao("voltar") + ": sair", 290);

// ---------- PAINEL 2: o item escolhido ----------
desenhar_caixa(344, 12, 624, 348);
draw_set_halign(fa_center);
draw_set_color(_dourado);
draw_text(484, 326, "Ouro: " + string(global.ouro) + "     Minério: " + string(inv_contar("minerio")));
if (_n == 0) {
    draw_set_color(_cinza);
    draw_text_ext(484, 140, melhoria_aba_aberta(aba) ? "Nada para melhorar aqui." : "Para mexer em armaduras, o Bram precisa do minério azul da mina velha.\n\nFale com a Dagna.", 18, 230);
    draw_set_halign(fa_left);
    draw_set_color(c_white);
    exit;
}

var _id = itens[sel].id_item, _it = global.itens[$ _id], _prox = melhoria_proxima(_id);
draw_set_color(_dourado);
texto_ajustado(484, 24, _it.nome, 256);

// bigorna com a arma em cima (treme a cada batida)
var _treme = (martelo > 0 && martelo mod 16 < 3) ? 2 : 0;
desenhar_canto(spr_bigorna, 0, 452, 84 + _treme, 4);
var _spr = asset_get_index(_it.sprite);
if (_spr != -1 && sprite_get_width(_spr) == 16) {
    // o sprite é o da arma na mão: recorta só a parte desenhada e centraliza em cima da bigorna
    var _bx = sprite_get_bbox_left(_spr), _by = sprite_get_bbox_top(_spr);
    var _bw = sprite_get_bbox_right(_spr) - _bx + 1, _bh = sprite_get_bbox_bottom(_spr) - _by + 1;
    var _e = min(3, 56 / _bh);
    draw_sprite_part_ext(_spr, 0, _bx, _by, _bw, _bh, 484 - _bw * _e / 2, 104 - _bh * _e + _treme, _e, _e, c_white, 1);
}
for (var i = 0; i < array_length(faiscas); i++) {
    var _f = faiscas[i];
    draw_set_color(merge_color(make_color_rgb(230, 90, 30), make_color_rgb(255, 240, 160), _f.vida / 26));
    draw_rectangle(_f.x, _f.y, _f.x + 2, _f.y + 2, false);
}

// marcas de melhoria: uma por nível
for (var i = 0; i < MELHORIA_MAX; i++) {
    var _mx = 484 + (i - (MELHORIA_MAX - 1) / 2) * 20;
    draw_set_color(i < _it.melhoria ? _dourado : make_color_rgb(70, 66, 84));
    draw_primitive_begin(pr_trianglefan);
    draw_vertex(_mx, 155); draw_vertex(_mx + 6, 161); draw_vertex(_mx, 167); draw_vertex(_mx - 6, 161);
    draw_primitive_end();
}

// status: agora e depois
var _y = 180;
for (var i = 0; i < array_length(stats); i++) {
    var _agora = _it.bonus[$ stats[i]] ?? 0;
    var _depois = (_prox == undefined) ? _agora : (global.itens[$ _prox].bonus[$ stats[i]] ?? 0);
    if (_agora == 0 && _depois == 0) continue;
    draw_set_halign(fa_left);
    draw_set_color(_cinza);
    draw_text(384, _y, nomes_stat[$ stats[i]]);
    draw_set_color(c_white);
    draw_text(490, _y, ((_agora >= 0) ? "+" : "") + string(_agora));
    if (_depois != _agora) {
        draw_set_color(_verde);
        draw_text(526, _y, ">  +" + string(_depois));
    }
    _y += 20;
}

// aviso e botão
draw_set_halign(fa_center);
draw_set_valign(fa_middle);
if (feito != "") {
    draw_set_color(_verde);
    texto_ajustado(484, 272, "Pronto: " + feito + "!", 256);
}
var _cx = (botao.x1 + botao.x2) / 2, _cy = (botao.y1 + botao.y2) / 2;
if (_prox == undefined) {
    draw_set_color(_dourado);
    draw_text(_cx, _cy, "No máximo!");
} else {
    var _preco = melhoria_preco(_id), _min = melhoria_custo_minerio(_id), _pode = melhoria_pode(_id);
    var _custo = string(_preco) + " ouro" + ((_min > 0) ? " + " + string(_min) + " minério" + ((_min > 1) ? "s" : "") : "");
    if (_pode && mouse_sobre(botao.x1, botao.y1, botao.x2, botao.y2)) {
        draw_set_alpha(0.25); draw_set_color(_dourado);
        draw_roundrect(botao.x1, botao.y1, botao.x2, botao.y2, false);
        draw_set_alpha(1);
    }
    draw_set_color(_pode ? _dourado : ((erro > 0 && erro mod 10 < 5) ? c_white : _verm));
    draw_roundrect(botao.x1, botao.y1, botao.x2, botao.y2, true);
    texto_ajustado(_cx, _cy, (_pode ? "Melhorar: " : "Falta: ") + _custo, 246);
}
draw_set_halign(fa_left);
draw_set_valign(fa_top);
draw_set_color(c_white);
