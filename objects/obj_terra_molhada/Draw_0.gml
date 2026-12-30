/// obj_terra_molhada — Draw
draw_set_alpha(0.38 * min(1, vida / (vida_max * 0.5)));      // na segunda metade, vai sumindo
draw_set_color(make_color_rgb(40, 24, 40));
draw_rectangle(x + 1, y + 2, x + TILE - 2, y + TILE - 2, false);
draw_rectangle(x, y + 4, x + TILE - 1, y + TILE - 4, false);
draw_set_alpha(1);
draw_set_color(c_white);
