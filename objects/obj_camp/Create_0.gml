/// obj_camp — Create (controlador do acampamento, fica na rm_acampamento)
depth = -10000;   // desenha a noite por cima do mapa

// Conversas rápidas ("Como você está?") voltam a cada visita
for (var i = 0; i < array_length(global.lista_companheiros); i++) {
    flag_set("papo_" + global.lista_companheiros[i], false);
}

// Coloca cada um no seu lugar (em tiles, contados a partir da fogueira). Roda ao chegar e sempre que o grupo muda.   // <<< NOVO
sentar = function() {
    instance_destroy(obj_npc_companheiro);
    colocar(global.grupo,   [[-2, 0], [2, 0], [0, -2], [0, 2]]);                        // nos troncos, em volta do fogo
    colocar(global.reserva, [[-4, -2], [5, -2], [5, 2], [-5, 2], [-4, 4], [5, 4]]);      // em pé, perto das barracas
};

colocar = function(_lista, _lugares) {
    var _k = 0;
    for (var i = 0; i < array_length(_lista); i++) {
        var _c = _lista[i].comp;
        if (_c == "") continue;                                   // o herói não é NPC
        var _fx = CAMP_FOGO_X, _fy = CAMP_FOGO_Y;   // <<< NOVO
        // pula o lugar em que o jogador está parado
        while (_k < array_length(_lugares) && instance_exists(obj_player)
            && obj_player.x == (_fx + _lugares[_k][0]) * TILE && obj_player.y == (_fy + _lugares[_k][1]) * TILE) _k++;
        if (_k >= array_length(_lugares)) return;
        var _l = _lugares[_k++];
        var _dir = (_l[0] < 0) ? DIR.DIREITA : ((_l[0] > 0) ? DIR.ESQUERDA : ((_l[1] < 0) ? DIR.BAIXO : DIR.CIMA));
        instance_create_depth((_fx + _l[0]) * TILE, (_fy + _l[1]) * TILE, 0, obj_npc_companheiro, { comp: _c, direcao: _dir });
    }
};
sentar();

fogo_x = CAMP_FOGO_X * TILE + TILE / 2;
fogo_y = CAMP_FOGO_Y * TILE + TILE / 2;

// Introdução: só na primeira visita
intro_t = 0;
if (!flag("camp_intro")) {
    intro_t = 45;
    global.estado = ESTADO.MENU;   // segura o jogador até a cena começar
}
