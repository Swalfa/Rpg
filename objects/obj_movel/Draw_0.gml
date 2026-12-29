/// obj_movel — Draw (os filhos usam este mesmo desenho)
var _quadros = sprite_get_number(sprite_index);             // o fogo tem 3 quadros; o resto, 1
desenhar_canto(sprite_index, (current_time div 140) mod _quadros,
    x + (larg * TILE - sprite_get_width(sprite_index)) div 2,   // centralizado nos tiles que ocupa
    y + TILE - sprite_get_height(sprite_index));                // pés no fim do tile
