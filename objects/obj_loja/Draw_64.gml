/// obj_loja — Draw GUI
usar_fonte();
var _dourado = make_color_rgb(255, 220, 140);
var _cinza   = make_color_rgb(170, 170, 185);
var _verde   = make_color_rgb(120, 230, 120);
var _verm    = make_color_rgb(240, 110, 110);

ui_escurecer(0.6);

// ---------- PAINEL 1: o que está à venda ----------
desenhar_caixa(12, 12, 334, 348);
draw_set_valign(fa_top);
draw_set_halign(fa_center);
draw_set_color(_dourado);
texto_ajustado(173, 22, loja.nome, 290);
ui_ornamento(173, 42, 270);
draw_set_halign(fa_left);
for (var i = 0; i < array_length(itens); i++) {
    var _y = linha_y(i), _s = (i == sel), _preco = loja_preco(itens[i]);
    if (_s) {
        ui_selecao(22, _y - 4, 324, _y + 32);
        ui_cursor(29, _y + 6);
    }
    ui_moldura(UI.QUADRO, 42, _y - 1, 71, _y + 28);
    item_desenhar(itens[i], 45, _y + 2);
    draw_set_color(_s ? c_white : _cinza);
    texto_ajustado(80, _y + 6, global.itens[$ itens[i]].nome, 170);
    ui_icone(ICONE.OURO, 268, _y + 6);
    draw_set_color((global.ouro >= _preco) ? _dourado : _verm);
    draw_text(288, _y + 6, string(_preco));
}

// quem atende
if (dono != undefined) {
    ui_moldura(UI.QUADRO, 26, 226, 106, 306);
    desenhar_personagem(dono, 34, 234, DIR.BAIXO, 0, 4, 16);   // <<< NOVO: busto
    draw_set_color(_dourado);
    draw_text(118, 232, dono.nome);
    draw_set_color(c_white);
    draw_text_ext(118, 252, fala, 17, 200);
}
draw_set_color(_cinza);
texto_ajustado(26, 324, tecla_da_acao("confirmar") + ": comprar    < >: quantidade    " + tecla_da_acao("voltar") + ": sair", 296);

// ---------- PAINEL 2: o item escolhido ----------
desenhar_caixa(344, 12, 624, 348);
var _id = itens[sel], _it = global.itens[$ _id], _total = loja_preco(_id) * qtd, _pode = (global.ouro >= _total);
draw_set_halign(fa_center);
draw_set_color(_dourado);
texto_ajustado(484, 22, _it.nome, 256);
ui_ornamento(484, 41, 230);

// brilho verde e o item, que pula quando é comprado
gpu_set_blendmode(bm_add);
draw_circle_color(484, 104, 70 + sin(current_time / 300) * 3, make_color_rgb(30, 84, 56), c_black, false);
gpu_set_blendmode(bm_normal);
ui_pedestal(484, 146, 44);
item_desenhar(_id, 484 - 36, 72 - sin(pi * feito / 24) * 10, 3);

draw_set_color(c_white);
draw_set_halign(fa_center);
draw_text_ext(484, 172, _it.desc, 17, 250);
draw_set_color(_cinza);
draw_text(484, 198, "Você tem: " + string(inv_contar(_id)));

// quantidade
draw_set_valign(fa_middle);
ui_moldura(UI.QUADRO, 454, 224, 514, 252);
draw_set_color(c_white);
draw_text(484, 238, "x" + string(qtd));
var _bt = [[menos, "-", qtd > 1], [mais, "+", qtd < LOJA_MAX]];
for (var i = 0; i < 2; i++) {
    var _b = _bt[i][0];
    ui_moldura(_bt[i][2] ? UI.PLACA : UI.BOTAO, _b.x1, _b.y1, _b.x2, _b.y2);
    draw_set_color(_bt[i][2] ? _dourado : _cinza);
    draw_text((_b.x1 + _b.x2) / 2, (_b.y1 + _b.y2) / 2, _bt[i][1]);
}

// desconto, botão e ouro
draw_set_color(_verde);
if (rep_boa()) texto_ajustado(484, 270, "Desconto pela sua boa fama!", 256);
var _cx = (botao.x1 + botao.x2) / 2, _cy = (botao.y1 + botao.y2) / 2;
ui_moldura(_pode ? UI.PLACA : UI.BOTAO, botao.x1, botao.y1, botao.x2, botao.y2);
if (_pode && mouse_sobre(botao.x1, botao.y1, botao.x2, botao.y2)) ui_moldura(UI.BRILHO, botao.x1 - 4, botao.y1 - 4, botao.x2 + 4, botao.y2 + 4);
draw_set_color(_pode ? _dourado : ((erro > 0 && erro mod 10 < 5) ? c_white : _verm));
texto_ajustado(_cx, _cy, (_pode ? "Comprar: " : "Falta ouro: ") + string(_total) + " de ouro", 246);
draw_set_valign(fa_top);
draw_set_color(_dourado);
var _txt = "Seu ouro: " + string(global.ouro);
draw_text(494, 326, _txt);
ui_icone(ICONE.OURO, 494 - string_width(_txt) / 2 - 20, 326);
draw_set_halign(fa_left);
draw_set_color(c_white);
