/// obj_arvore — Draw (filho de obj_parede)
if (!perto_da_tela()) exit;   // <<< NOVO: são centenas; as que estão longe não precisam de conta nenhuma
// Quatro árvores (32x40): spr_arvore = carvalho e pinheiro; spr_arvore_extra = árvore clara e macieira.
// A conta com a posição sorteia uma delas, mas sempre a mesma no mesmo tile.   // <<< NOVO
var _k = floor(frac(abs(sin(x * 12.9898 + y * 78.233) * 437.585)) * 10);   // 0 a 9, sem padrão visível
var _spr = spr_arvore, _f = (_k < 5) ? 1 : 0;
if (_k >= 8) { _spr = spr_arvore_extra; _f = _k - 8; }
if (y <= 0 || y >= room_height - TILE) { if (_k == 9) { _spr = spr_arvore; _f = 0; } }   // sem macieiras na borda
if (x <= 0 || x >= room_width - TILE) { _spr = spr_arvore; _f = 1; }   // nas laterais, o pinheiro, que é mais fino

// O herói está atrás da copa? A árvore fica meio transparente.   // <<< NOVO
var _a = draw_get_alpha();
if (instance_exists(obj_player) && abs(obj_player.x - x) < 14 && obj_player.y < y && obj_player.y > y - 26) draw_set_alpha(_a * 0.55);
desenhar_canto(_spr, _f, x - 8, y - 23);
draw_set_alpha(_a);
