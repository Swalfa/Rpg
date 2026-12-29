/// obj_telhado — Draw (filho de obj_parede: telhado)
var _canto = instancia_no_tile(obj_telhado, x - TILE, y) == noone
          && instancia_no_tile(obj_telhado, x, y - TILE) == noone;
if (_canto) {
    var _noite = (global.hora >= 18.5 || global.hora < 5.5);
    var _tipo  = variable_instance_exists(id, "casa_tipo") ? casa_tipo : "casa";
    // <<< NOVO: casa_tipo = "verde" usa o spr_casa_verde. Para outra cor, basta criar spr_casa_<cor>
    var _cor   = asset_get_index("spr_casa_" + _tipo);
    var _spr   = (_tipo == "forja") ? spr_forja : ((_cor != -1) ? _cor : spr_casa);
    desenhar_canto(_spr, _noite ? 1 : 0, x, y);
}