/// obj_melhoria — Draw GUI
usar_fonte();
var _dourado = make_color_rgb(255, 220, 140);
var _cinza   = make_color_rgb(170, 170, 185);
var _verde   = make_color_rgb(120, 230, 120);
var _verm    = make_color_rgb(240, 110, 110);

ui_escurecer(0.6);   // <<< NOVO

// ---------- PAINEL 1: abas e lista ----------
desenhar_caixa(12, 12, 334, 348);
draw_set_valign(fa_top);
draw_set_halign(fa_left);
for (var i = 0; i < 2; i++) {
    var _r = aba_rect(i);
    ui_moldura(i == aba ? UI.PLACA : UI.BOTAO, _r[0], _r[1], _r[2], _r[3]);   // <<< NOVO
    draw_set_color(i == aba ? _dourado : make_color_rgb(140, 134, 156));
    draw_set_halign(fa_center);
    draw_text((_r[0] + _r[2]) / 2, _r[1] + 3, NOMES_ABA[i]);
}
draw_set_halign(fa_left);

var _n = array_length(itens);
for (var i = topo; i < min(_n, topo + VISIVEIS); i++) {
    var _y = linha_y(i), _a = itens[i], _s = (i == sel);
    if (_s) {
        ui_selecao(22, _y - 4, 324, _y + 32);   // <<< NOVO
        ui_cursor(29, _y + 6);
    }
    draw_set_color(_s ? c_white : _cinza);
    ui_moldura(UI.QUADRO, 42, _y - 1, 71, _y + 28);   // <<< NOVO
    item_desenhar(_a.id_item, 45, _y + 2);
    draw_set_color(_s ? c_white : _cinza);
    texto_ajustado(80, _y, global.itens[$ _a.id_item].nome, 232);
    draw_set_color(make_color_rgb(130, 130, 145));
    var _qtd = (_a.dono == undefined) ? inv_contar(_a.id_item) : 1;
    texto_ajustado(80, _y + 16, (_a.dono != undefined) ? "Com " + _a.dono.nome : "Na mochila" + ((_qtd > 1) ? "  x" + string(_qtd) : ""), 232);
}
draw_set_color(_cinza);
if (topo > 0)             draw_text(306, 42, "^");
if (topo + VISIVEIS < _n) draw_text(306, 300, "v");
texto_ajustado(26, 324, tecla_da_acao("confirmar") + ": melhorar    < >: aba    " + tecla_da_acao("voltar") + ": sair", 290);

// ---------- PAINEL 2: o item escolhido ----------
desenhar_caixa(344, 12, 624, 348);
draw_set_halign(fa_center);
draw_set_color(_dourado);
draw_text(494, 326, "Ouro: " + string(global.ouro) + "            Minério: " + string(inv_contar("minerio")));
var _lt = string_width("Ouro: " + string(global.ouro) + "            Minério: " + string(inv_contar("minerio")));   // <<< NOVO
ui_icone(ICONE.OURO, 494 - _lt / 2 - 20, 326);
ui_icone(ICONE.MINERIO, 494 + _lt / 2 - string_width("Minério: " + string(inv_contar("minerio"))) - 20, 326);
if (_n == 0) {
    draw_set_color(_cinza);
    draw_text_ext(484, 140, melhoria_aba_aberta(aba) ? "Nada para melhorar aqui." : "Para mexer em armaduras, o Bram precisa do minério azul da mina velha.\n\nFale com a Dagna.", 18, 230);
    draw_set_halign(fa_left);
    draw_set_color(c_white);
    exit;
}

var _id = itens[sel].id_item, _it = global.itens[$ _id], _prox = melhoria_proxima(_id);
draw_set_color(_dourado);
texto_ajustado(484, 22, _it.nome, 256);
ui_ornamento(484, 41, 230);   // <<< NOVO

// <<< NOVO: brilho da brasa atrás da bigorna
gpu_set_blendmode(bm_add);
draw_circle_color(484, 118, 84 + sin(current_time / 160) * 3, make_color_rgb(110, 48, 22), c_black, false);
gpu_set_blendmode(bm_normal);
// bigorna com a arma em cima (treme a cada batida)
var _treme = (martelo > 0 && martelo mod 16 < 3) ? 2 : 0;
desenhar_canto(spr_bigorna, 0, 452, 84 + _treme, 4);
item_desenhar(_id, 484 - 30, 47 + _treme, 2.5);   // <<< NOVO: o desenho do item (scr_tesouros)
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
        ui_seta(530, _y + 8, 1);
        draw_set_color(_verde);
        draw_text(544, _y, "+" + string(_depois));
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
    ui_moldura(_pode ? UI.PLACA : UI.BOTAO, botao.x1, botao.y1, botao.x2, botao.y2);   // <<< NOVO
    if (_pode && mouse_sobre(botao.x1, botao.y1, botao.x2, botao.y2)) ui_moldura(UI.BRILHO, botao.x1 - 4, botao.y1 - 4, botao.x2 + 4, botao.y2 + 4);
    draw_set_color(_pode ? _dourado : ((erro > 0 && erro mod 10 < 5) ? c_white : _verm));
    texto_ajustado(_cx, _cy, (_pode ? "Melhorar: " : "Falta: ") + _custo, 246);
}
draw_set_halign(fa_left);
draw_set_valign(fa_top);
draw_set_color(c_white);
