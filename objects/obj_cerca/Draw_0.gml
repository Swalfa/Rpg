/// obj_cerca — Draw
// Olha os vizinhos para saber se a cerca está deitada, em pé ou fazendo canto.   // <<< NOVO
if (!perto_da_tela()) exit;                       // <<< NOVO
if (!variable_instance_exists(id, "em_pe")) {     // <<< NOVO: cerca não anda, então a conta é feita uma vez só
    deitada = instancia_no_tile(obj_cerca, x - TILE, y) != noone || instancia_no_tile(obj_cerca, x + TILE, y) != noone;
    em_pe   = instancia_no_tile(obj_cerca, x, y - TILE) != noone || instancia_no_tile(obj_cerca, x, y + TILE) != noone;
}
if (em_pe)   desenhar_canto(spr_cerca_madeira, 1, x, y - 8);
if (deitada) desenhar_canto(spr_cerca_madeira, 0, x, y - 8);
if (!em_pe && !deitada) desenhar_canto(spr_cerca_madeira, 2, x, y - 8);
