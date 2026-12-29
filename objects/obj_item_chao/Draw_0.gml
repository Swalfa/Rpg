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
