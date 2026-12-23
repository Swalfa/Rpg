/// obj_mato — Draw
draw_set_color(make_color_rgb(50, 115, 50));
draw_rectangle(x, y, x + TILE - 1, y + TILE - 1, false);
draw_set_color(make_color_rgb(80, 160, 70));
for (var i = 0; i < 4; i++) {
    var _bx = x + 2 + i * 4;
    draw_triangle(_bx, y + 14, _bx + 3, y + 14, _bx + 1, y + 6 + (i mod 2) * 2, false);
}
draw_set_color(c_white);
