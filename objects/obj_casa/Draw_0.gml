/// obj_casa — Draw (filho de obj_parede: parede de madeira)
draw_set_color(make_color_rgb(150, 105, 65));
draw_rectangle(x, y, x + TILE - 1, y + TILE - 1, false);
draw_set_color(make_color_rgb(115, 75, 45));
draw_line(x, y + 5, x + TILE, y + 5);
draw_line(x, y + 10, x + TILE, y + 10);
draw_set_color(c_white);
