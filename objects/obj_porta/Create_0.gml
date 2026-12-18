/// obj_porta — Create  (objeto PAI das saídas para outros mapas, invisível)
// Crie um filho (ex.: obj_porta_floresta) que define destino, destino_x e destino_y
// (em TILES) e depois chama event_inherited(). Coloque-o no tile de saída.
if (!variable_instance_exists(id, "destino"))   destino = "rm_vila";
if (!variable_instance_exists(id, "destino_x")) destino_x = 1;
if (!variable_instance_exists(id, "destino_y")) destino_y = 1;

x = floor(x / TILE) * TILE;
y = floor(y / TILE) * TILE;

atravessar = function(_dir) {
    var _sala = asset_get_index(destino);
    if (_sala == -1) { show_debug_message("Sala não existe: " + destino); return; }
    global.retorno = { sala: _sala, x: destino_x * TILE, y: destino_y * TILE, dir: _dir };
    room_goto(_sala);
};
