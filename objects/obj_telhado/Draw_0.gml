/// obj_telhado — Draw (filho de obj_parede: telhado)
draw_set_color(make_color_rgb(160, 55, 45));
draw_rectangle(x, y, x + TILE - 1, y + TILE - 1, false);
draw_set_color(make_color_rgb(120, 40, 35));
for (var i = 3; i < TILE; i += 4) draw_line(x, y + i, x + TILE, y + i);
draw_set_color(c_white);
