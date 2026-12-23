/// obj_fogueira — Draw (fogo animado)
var _t = current_time / 1000;
// pedras e lenha
draw_set_color(make_color_rgb(90, 90, 100));
draw_circle(x + 3, y + 13, 2, false); draw_circle(x + 13, y + 13, 2, false);
draw_circle(x + 8, y + 15, 2, false);
draw_set_color(make_color_rgb(95, 55, 30));
draw_line_width(x + 2, y + 14, x + 14, y + 10, 2);
draw_line_width(x + 2, y + 10, x + 14, y + 14, 2);
// chamas
var _a = sin(_t * 9) * 1.5, _b = cos(_t * 7) * 1.5;
draw_set_color(make_color_rgb(210, 60, 25));
draw_triangle(x + 2, y + 12, x + 14, y + 12, x + 8 + _a, y - 1, false);
draw_set_color(make_color_rgb(250, 150, 40));
draw_triangle(x + 4, y + 12, x + 12, y + 12, x + 8 + _b, y + 3, false);
draw_set_color(make_color_rgb(255, 235, 140));
draw_triangle(x + 6, y + 12, x + 10, y + 12, x + 8 + _a * 0.5, y + 7, false);
// fagulhas
draw_set_color(make_color_rgb(255, 200, 80));
for (var i = 0; i < 3; i++) {
    var _f = frac(_t * 0.7 + i / 3);
    draw_point(x + 8 + sin(_f * 9 + i) * 4, y + 2 - _f * 12);
}
draw_set_color(c_white);
