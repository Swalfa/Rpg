/// obj_parede — Draw (pedra provisória; troque por sprite/tiles quando quiser)
draw_set_color(make_color_rgb(110, 110, 120));
draw_rectangle(x, y, x + TILE - 1, y + TILE - 1, false);
draw_set_color(make_color_rgb(80, 80, 90));
draw_rectangle(x, y, x + TILE - 1, y + TILE - 1, true);
draw_line(x, y + 8, x + TILE, y + 8);
draw_line(x + 8, y, x + 8, y + 8);
draw_set_color(c_white);
