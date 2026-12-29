/// obj_janela — Draw (filho de obj_enfeite)
// Quadro 0 = dia, quadro 1 = noite. A noite aparece aos poucos por cima.
var _noite = ciclo_luz_hora().escuro;
var _px = x + (larg * TILE - sprite_get_width(sprite_index)) div 2;
var _py = y + TILE - sobe - sprite_get_height(sprite_index);
desenhar_canto(sprite_index, 0, _px, _py);
draw_set_alpha(_noite);
desenhar_canto(sprite_index, 1, _px, _py);

// raio de sol no chão: some conforme anoitece
draw_set_alpha(0.16 * (1 - _noite));
draw_set_color(make_color_rgb(255, 236, 170));
gpu_set_blendmode(bm_add);
draw_primitive_begin(pr_trianglestrip);
draw_vertex(x + 6,  y + TILE);      draw_vertex(x + 26, y + TILE);
draw_vertex(x - 6,  y + TILE + 44); draw_vertex(x + 22, y + TILE + 44);
draw_primitive_end();
gpu_set_blendmode(bm_normal);
draw_set_alpha(1);
draw_set_color(c_white);
