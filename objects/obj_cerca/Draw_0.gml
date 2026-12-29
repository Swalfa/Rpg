/// obj_cerca — Draw
// Olha os vizinhos para saber se a cerca está deitada, em pé ou fazendo canto.   // <<< NOVO
var _lado = instancia_no_tile(obj_cerca, x - TILE, y) != noone || instancia_no_tile(obj_cerca, x + TILE, y) != noone;
var _pe   = instancia_no_tile(obj_cerca, x, y - TILE) != noone || instancia_no_tile(obj_cerca, x, y + TILE) != noone;
if (_pe)   desenhar_canto(spr_cerca_madeira, 1, x, y - 8);
if (_lado) desenhar_canto(spr_cerca_madeira, 0, x, y - 8);
if (!_pe && !_lado) desenhar_canto(spr_cerca_madeira, 2, x, y - 8);
