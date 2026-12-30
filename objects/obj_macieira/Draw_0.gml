/// obj_macieira — Draw (filho de obj_arvore: sempre a árvore com maçãs, para o pomar)
var _a = draw_get_alpha();
if (instance_exists(obj_player) && abs(obj_player.x - x) < 14 && obj_player.y < y && obj_player.y > y - 26) draw_set_alpha(_a * 0.55);
desenhar_canto(spr_arvore_extra, 1, x - 8, y - 23);
draw_set_alpha(_a);
