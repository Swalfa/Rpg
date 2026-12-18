/// obj_dialogo — Draw GUI
usar_fonte();
draw_set_halign(fa_left);
draw_set_valign(fa_top);

var _digitando = chars < string_length(texto);

// ---------- RETRATO (ao lado do balão) ----------
var _rx1 = 16, _ry1 = 204, _rx2 = 144, _ry2 = 344;
desenhar_caixa(_rx1, _ry1, _rx2, _ry2);

var _spr_ret = (orador.retrato != "") ? asset_get_index(orador.retrato) : -1;
if (_spr_ret != -1) {
    // Retrato desenhado: encaixa no quadro (frame 1 = boca aberta, se existir)
    var _img = (_digitando && sprite_get_number(_spr_ret) > 1) ? floor(current_time / 120) mod 2 : 0;
    var _esc = min(112 / sprite_get_width(_spr_ret), 124 / sprite_get_height(_spr_ret));
    draw_sprite_ext(_spr_ret, _img,
        (_rx1 + _rx2) / 2 - sprite_get_width(_spr_ret) * _esc / 2 + sprite_get_xoffset(_spr_ret) * _esc,
        (_ry1 + _ry2) / 2 - sprite_get_height(_spr_ret) * _esc / 2 + sprite_get_yoffset(_spr_ret) * _esc,
        _esc, _esc, 0, c_white, 1);
} else if (orador.pers != undefined) {
    // Sem retrato: usa o próprio boneco ampliado (com os equipamentos dele)
    var _passo = _digitando ? floor(current_time / 150) : 0;
    desenhar_personagem(orador.pers, _rx1 + 8, _ry1 + 14, DIR.BAIXO, _passo, 7);
} else {
    // Narrador / fogueira: pergaminho com uma chama
    var _cx = (_rx1 + _rx2) / 2, _cy = (_ry1 + _ry2) / 2 + 10;
    var _tr = sin(current_time / 90) * 3;
    draw_set_color(make_color_rgb(90, 60, 35));
    draw_rectangle(_cx - 30, _cy + 22, _cx + 30, _cy + 30, false);
    draw_set_color(make_color_rgb(220, 80, 30));
    draw_triangle(_cx - 22, _cy + 22, _cx + 22, _cy + 22, _cx + _tr, _cy - 40, false);
    draw_set_color(make_color_rgb(250, 170, 50));
    draw_triangle(_cx - 13, _cy + 22, _cx + 13, _cy + 22, _cx - _tr, _cy - 18, false);
    draw_set_color(make_color_rgb(255, 240, 160));
    draw_triangle(_cx - 6, _cy + 22, _cx + 6, _cy + 22, _cx + _tr / 2, _cy, false);
}

// ---------- BALÃO DE FALA ----------
var _bx1 = 160, _by1 = 236, _bx2 = 624, _by2 = 344;
desenhar_caixa(_bx1, _by1, _bx2, _by2);
// "rabinho" do balão apontando para o retrato
draw_set_color(make_color_rgb(24, 20, 32));
draw_triangle(_bx1 + 1, 270, _bx1 + 1, 296, _rx2 + 4, 283, false);
draw_set_color(make_color_rgb(214, 182, 120));
draw_line(_bx1, 270, _rx2 + 4, 283);
draw_line(_bx1, 296, _rx2 + 4, 283);

// nome de quem fala
var _nome = orador.nome;
var _nw = string_width(_nome) + 20;
desenhar_caixa(_bx1 + 12, _by1 - 16, _bx1 + 12 + _nw, _by1 + 8);
draw_set_color(make_color_rgb(255, 220, 140));
draw_text(_bx1 + 22, _by1 - 12, _nome);

// texto
draw_set_color(c_white);
draw_text_ext(_bx1 + 16, _by1 + 16, string_copy(texto, 1, floor(chars)), 20, _bx2 - _bx1 - 32);

// indicador "continuar"
if (!_digitando && array_length(opcoes) == 0 && (current_time div 400) mod 2 == 0) {
    draw_triangle(_bx2 - 24, _by2 - 18, _bx2 - 12, _by2 - 18, _bx2 - 18, _by2 - 10, false);
}

// ---------- OPÇÕES DE DIÁLOGO ----------
if (!_digitando && array_length(opcoes) > 0) {
    var _n = array_length(opcoes);
    var _l = layout_opcoes();
    desenhar_caixa(_l.x1, _l.y1, _l.x2, _l.y2);
    for (var i = 0; i < _n; i++) {
        var _oy  = opcao_y(_l, i);
        var _sel = (i == escolha);
        if (_sel) {
            draw_set_alpha(0.18); draw_set_color(make_color_rgb(255, 220, 140));
            draw_rectangle(_l.x1 + 6, _oy - 3, _l.x2 - 6, _oy + 17, false);
            draw_set_alpha(1);
        }
        draw_set_color(_sel ? make_color_rgb(255, 220, 140) : make_color_rgb(190, 190, 200));
        draw_text(_l.x1 + 30, _oy, opcao_texto(opcoes[i]));
        if (_sel) draw_text(_l.x1 + 12, _oy, ">");
    }
}
draw_set_color(c_white);
