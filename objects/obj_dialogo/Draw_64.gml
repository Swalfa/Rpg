/// obj_dialogo — Draw GUI
usar_fonte();
draw_set_halign(fa_left);
draw_set_valign(fa_top);

var _digitando = chars < string_length(texto);
var _narra = (orador.pers == undefined);   // <<< NOVO: narrador e placas usam o rolo, sem rabicho
var _cor   = fala_cor(orador);             // <<< NOVO

// <<< NOVO: outra pessoa começou a falar? O balão abre de novo
if (fala_de != orador.nome) { fala_de = orador.nome; abre = 0; }
abre = min(1, abre + 0.1);

// ---------- RETRATO (ao lado do balão) ----------
var _rx1 = 16, _ry1 = 204, _rx2 = 144, _ry2 = 344;
ui_moldura(UI.QUADRO, _rx1, _ry1, _rx2, _ry2);   // <<< NOVO
ui_degrade(_rx1 + 5, _ry1 + 40, _rx2 - 5, _ry2 - 5, _cor, 0, 0, 0.55, 0.55);   // <<< NOVO: fundo na cor de quem fala

var _spr_ret = (orador.retrato != "") ? asset_get_index(orador.retrato) : -1;
if (_spr_ret != -1) {
    // Retrato desenhado: encaixa no quadro (frame 1 = boca aberta, se existir)
    var _img = (_digitando && sprite_get_number(_spr_ret) > 1) ? floor(current_time / 120) mod 2 : 0;
    var _esc = min(112 / sprite_get_width(_spr_ret), 124 / sprite_get_height(_spr_ret));
    desenhar_canto(_spr_ret, _img,   // <<< NOVO
        (_rx1 + _rx2) / 2 - sprite_get_width(_spr_ret) * _esc / 2,
        (_ry1 + _ry2) / 2 - sprite_get_height(_spr_ret) * _esc / 2, _esc);
} else if (orador.pers != undefined) {
    // Sem retrato: usa o rosto do próprio boneco, ampliado
    var _passo = _digitando ? floor(current_time / 150) : 0;
    desenhar_personagem(orador.pers, _rx1 + 8, _ry1 + 14, DIR.BAIXO, _passo, 7, 16);   // <<< NOVO: busto
} else {
    // Narrador / fogueira: a própria fogueira do acampamento, com um clarão atrás   // <<< NOVO
    var _cx = (_rx1 + _rx2) / 2, _cy = (_ry1 + _ry2) / 2;
    gpu_set_blendmode(bm_add);
    draw_circle_color(_cx, _cy + 10, 56 + sin(current_time / 90) * 3, make_color_rgb(150, 80, 30), c_black, false);
    gpu_set_blendmode(bm_normal);
    desenhar_canto(spr_fogueira, (current_time div 120) mod 4, _cx - 40, _cy - 36, 5);
}
ui_moldura(UI.FILETE, _rx1, _ry1, _rx2, _ry2);   // <<< NOVO: a borda passa por cima do retrato

// ---------- BALÃO DE FALA ----------   // <<< NOVO: pergaminho (as peças estão no fim do scr_ui)
ui_balao(_narra, abre);

// nome de quem fala, numa fita da cor da pessoa
ui_fita(168, 215, orador.nome, _cor, abre);

// texto
var _larg = _narra ? 396 : 428;
var _alt  = (string_height_ext(texto, 20, _larg) > 64) ? 19 : 20;       // 4 linhas: um pouco mais juntas
var _red  = 1;                                                          // fala comprida demais: letra menor até caber
while (_red > 0.7 && string_height_ext(texto, _alt, _larg / _red) * _red > 78) _red -= 0.05;
draw_set_alpha(abre);
draw_set_color(BALAO_TINTA);
draw_text_ext_transformed(184, 253, string_copy(texto, 1, floor(chars)), _alt, _larg / _red, _red, _red, 0);
draw_set_alpha(1);

// indicador "continuar": a seta aponta para baixo e pula
if (!_digitando && array_length(opcoes) == 0) {
    var _sx = _narra ? 586 : 606, _sy = 320 + abs(sin(current_time / 220)) * 3;
    draw_set_color(BALAO_TINTA);
    draw_triangle(_sx - 8, _sy - 2, _sx + 8, _sy - 2, _sx, _sy + 9, false);
    draw_set_color(_cor);
    draw_triangle(_sx - 5, _sy, _sx + 5, _sy, _sx, _sy + 6, false);
}

// ---------- OPÇÕES DE DIÁLOGO ----------
if (!_digitando && array_length(opcoes) > 0) {
    var _n = array_length(opcoes);
    var _l = layout_opcoes();
    ui_moldura(0, _l.x1 + 3, _l.y1 + 4, _l.x2 + 3, _l.y2 + 4, 0.35, c_black, spr_balao_opcoes);   // <<< NOVO: sombra e papel
    ui_moldura(0, _l.x1, _l.y1, _l.x2, _l.y2, 1, c_white, spr_balao_opcoes);
    for (var i = 0; i < _n; i++) {
        var _oy  = opcao_y(_l, i);
        var _sel = (i == escolha);
        if (_sel) {
            // <<< NOVO: a escolhida vira uma faixa escura que clareia para a direita
            ui_degrade(_l.x1 + 6, _oy - 2, _l.x2 - 6, _oy + 18, make_color_rgb(104, 40, 48), 1, 0.72, 1, 0.72);
        }
        draw_set_color(_sel ? make_color_rgb(255, 232, 170) : make_color_rgb(104, 72, 56));
        draw_text(_l.x1 + 30, _oy, opcao_texto(opcoes[i]));
        if (_sel) ui_cursor(_l.x1 + 15, _oy);
    }
}
draw_set_color(c_white);
