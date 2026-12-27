/// obj_camp — Create (controlador do acampamento, fica na rm_acampamento)
depth = -10000;   // desenha a noite por cima do mapa

// Conversas rápidas ("Como você está?") voltam a cada visita
for (var i = 0; i < array_length(global.lista_companheiros); i++) {
    flag_set("papo_" + global.lista_companheiros[i], false);
}

// Coloca cada um no seu lugar (em tiles). Roda ao chegar e sempre que o grupo muda.   // <<< NOVO
sentar = function() {
    instance_destroy(obj_npc_companheiro);
    colocar(global.grupo,   [[9, 7], [13, 7], [11, 5], [11, 9]]);                        // nos troncos, em volta do fogo
    colocar(global.reserva, [[7, 5], [16, 5], [16, 9], [6, 9], [7, 11], [16, 11]]);      // em pé, perto das barracas
};

colocar = function(_lista, _lugares) {
    var _k = 0;
    for (var i = 0; i < array_length(_lista); i++) {
        var _c = _lista[i].comp;
        if (_c == "") continue;                                   // o herói não é NPC
        // pula o lugar em que o jogador está parado
        while (_k < array_length(_lugares) && instance_exists(obj_player)
            && obj_player.x == _lugares[_k][0] * TILE && obj_player.y == _lugares[_k][1] * TILE) _k++;
        if (_k >= array_length(_lugares)) return;
        var _l = _lugares[_k++];
        var _dir = (_l[0] < 11) ? DIR.DIREITA : ((_l[0] > 11) ? DIR.ESQUERDA : ((_l[1] < 7) ? DIR.BAIXO : DIR.CIMA));
        instance_create_depth(_l[0] * TILE, _l[1] * TILE, 0, obj_npc_companheiro, { comp: _c, direcao: _dir });
    }
};
sentar();

fogo_x = 11 * TILE + TILE / 2;
fogo_y = 7 * TILE + TILE / 2;

// Introdução: só na primeira visita
intro_t = 0;
if (!flag("camp_intro")) {
    intro_t = 45;
    global.estado = ESTADO.MENU;   // segura o jogador até a cena começar
}
