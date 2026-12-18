/// obj_camp — Create (controlador do acampamento, fica na rm_acampamento)
depth = -10000;   // desenha a noite por cima do mapa

// Conversas rápidas ("Como você está?") voltam a cada visita
for (var i = 0; i < array_length(global.lista_companheiros); i++) {
    flag_set("papo_" + global.lista_companheiros[i], false);
}

// Companheiros sentam ao redor da fogueira (em tiles)
var _lugares = [[9, 7], [13, 7], [11, 5], [11, 9]];
var _k = 0;
for (var i = 1; i < array_length(global.grupo); i++) {
    var _c = global.grupo[i].comp;
    if (_c == "" || _k >= array_length(_lugares)) continue;
    var _l = _lugares[_k++];
    var _dir = (_l[0] < 11) ? DIR.DIREITA : ((_l[0] > 11) ? DIR.ESQUERDA : ((_l[1] < 7) ? DIR.BAIXO : DIR.CIMA));
    instance_create_depth(_l[0] * TILE, _l[1] * TILE, 0, obj_npc_companheiro, { comp: _c, direcao: _dir });
}

fogo_x = 11 * TILE + TILE / 2;
fogo_y = 7 * TILE + TILE / 2;

// Introdução: só na primeira visita
intro_t = 0;
if (!flag("camp_intro")) {
    intro_t = 45;
    global.estado = ESTADO.MENU;   // segura o jogador até a cena começar
}
