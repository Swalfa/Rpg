/// obj_tenda — Draw (filho de obj_parede: lona de barraca)
draw_set_color(make_color_rgb(185, 160, 115));
draw_rectangle(x, y, x + TILE - 1, y + TILE - 1, false);
draw_set_color(make_color_rgb(150, 125, 85));
draw_line(x, y + 4, x + TILE, y + 4);
draw_line(x, y + 11, x + TILE, y + 11);
draw_set_color(make_color_rgb(120, 95, 60));
draw_rectangle(x, y, x + TILE - 1, y + TILE - 1, true);
draw_set_color(c_white);
