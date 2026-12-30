/// obj_coqueiro — Draw (filho de obj_parede)
// O lado para onde ele se inclina depende da coluna. Fica transparente com o herói atrás, como a árvore.
var _f = (x div TILE) mod 2, _a = draw_get_alpha();
if (instance_exists(obj_player) && abs(obj_player.x - x) < 14 && obj_player.y < y && obj_player.y > y - 32) draw_set_alpha(_a * 0.55);
desenhar_canto(spr_coqueiro, _f, x - ((_f == 0) ? 11 : 13), y - 32);
draw_set_alpha(_a);
