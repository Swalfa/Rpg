/// obj_tenda — Draw (filho de obj_parede: lona de barraca)
if (instancia_no_tile(obj_tenda, x - TILE, y) == noone
 && instancia_no_tile(obj_tenda, x, y - TILE) == noone) {
    desenhar_canto(spr_tenda, 0, x, y);
}