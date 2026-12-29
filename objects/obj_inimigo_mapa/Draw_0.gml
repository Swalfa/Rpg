/// obj_inimigo_mapa — Draw
var _bob = round(sin(current_time / 200) * 1);
// <<< NOVO: sprite grande (a aranha tem 64x64) encolhe para caber no mapa, com os pés no tile
var _spr = asset_get_index(visual.sprite);
if (_spr != -1 && sprite_get_height(_spr) > 24) desenhar_inimigo_grande(visual, x + TILE / 2, y + TILE + _bob, 24);
else desenhar_inimigo(visual, x, y + _bob, 1);
