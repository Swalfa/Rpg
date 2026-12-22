/// obj_npc — Draw
draw_set_alpha(0.25);
draw_set_color(make_color_rgb(20, 10, 40));   // sombra arroxeada, não preta
draw_ellipse(x + 3, y + 13, x + 12, y + 16, false);
draw_set_alpha(1);
draw_set_color(c_white);
desenhar_personagem(pers, x, y, dir, 0, 1);
