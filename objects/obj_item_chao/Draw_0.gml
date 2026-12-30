/// obj_item_chao — Draw
if (!pronto) preparar();
if (flag("item_" + id_item)) exit;

// sombra e um leve sobe e desce, para chamar a atenção
draw_set_alpha(0.25);
draw_set_color(c_black);
draw_ellipse(x + 4, y + 13, x + 11, y + 15, false);
draw_set_alpha(1);
draw_set_color(c_white);
var _icone = (array_length(itens) > 0) ? item_icone(itens[0]) : [spr_itens_chao, 0];   // sem item = saco de ouro
desenhar_canto(_icone[0], _icone[1], x, y - 1 - (current_time div 400) mod 2);

// <<< NOVO: um brilhinho em cruz que aparece de tempos em tempos (cada item no seu tempo)
var _b = (current_time + x * 37 + y * 11) mod 1800;
if (_b < 360) {
    var _t = (_b < 120 || _b >= 240) ? 0 : 1;      // pequeno, grande, pequeno
    draw_set_color(make_color_rgb(255, 250, 214));
    draw_rectangle(x + 12 - _t, y + 2, x + 12 + _t, y + 2, false);
    draw_rectangle(x + 12, y + 2 - _t, x + 12, y + 2 + _t, false);
    draw_set_color(c_white);
}
