/// obj_tenda — Draw (filho de obj_parede: lona de barraca)
// A barraca ocupa 3x2 tiles; só o do canto superior esquerdo desenha ela inteira.
if (instancia_no_tile(obj_tenda, x - TILE, y) == noone
 && instancia_no_tile(obj_tenda, x, y - TILE) == noone) {
    desenhar_canto(spr_barraca_acampamento, (x div TILE) mod 2, x, y - 8);   // <<< NOVO: bege ou listrada, 48x40
}
