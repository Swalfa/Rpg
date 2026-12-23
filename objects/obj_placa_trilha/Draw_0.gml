/// obj_placa_trilha — Draw (placa de madeira)
draw_set_color(make_color_rgb(95, 60, 30));
draw_rectangle(x + 7, y + 6, x + 8, y + 15, false);
draw_set_color(make_color_rgb(160, 115, 65));
draw_rectangle(x + 2, y + 2, x + 13, y + 8, false);
draw_set_color(make_color_rgb(95, 60, 30));
draw_rectangle(x + 2, y + 2, x + 13, y + 8, true);
draw_line(x + 5, y + 5, x + 10, y + 5);
draw_triangle(x + 10, y + 3, x + 10, y + 7, x + 12, y + 5, false);
draw_set_color(c_white);
