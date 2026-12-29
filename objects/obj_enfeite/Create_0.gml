/// obj_enfeite — Create (PAI do que não bloqueia: quadros, janelas, tapetes)
x = floor(x / TILE) * TILE;
y = floor(y / TILE) * TILE;
larg  = max(1, round(sprite_get_width(sprite_index) / TILE));
sobe  = (sprite_get_height(sprite_index) > 14) ? 6 : 11;    // quantos pixels acima do rodapé fica pendurado
depth = 120;                                                // atrás de tudo que fica de pé
