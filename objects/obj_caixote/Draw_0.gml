/// obj_caixote — Draw
// O desenho agora são sacos de grãos (o nome do objeto continua obj_caixote). Fica centralizado no tile.   // <<< NOVO
desenhar_canto(spr_caixote, 0, x + (TILE - sprite_get_width(spr_caixote)) div 2, y + TILE + 1 - sprite_get_height(spr_caixote));
