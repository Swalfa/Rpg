// =====================================================================
//  scr_missao_mina  —  a missão da Dagna: buscar minério na mina velha
//
//  Flags, na ordem em que acontecem:
//    missao_mina            aceitou a missão (abre a mina em rm_vila2)
//    dagna_no_grupo         ela está viajando com o grupo (e some da forja)
//    inimigo_golem_mina     venceu o golem
//    minerio_encontrado     minerou o veio grande
//    missao_mina_concluida  entregou ao Bram (abre as armaduras na forja)
//  global.flags.dagna_vaga  quem ficou no acampamento para ela entrar ("" = ninguém)
// =====================================================================

function missao_mina_comecar() {
    if (companheiro_buscar("dagna") != undefined) return;
    flag_set("missao_mina");
    flag_set("dagna_vaga", "");

    // grupo cheio: o último da fila espera no acampamento e volta quando ela sair
    if (array_length(global.grupo) >= GRUPO_MAX) {
        var _ultimo = global.grupo[array_length(global.grupo) - 1];
        flag_set("dagna_vaga", _ultimo.comp);
        grupo_alternar(_ultimo.comp);
        aviso_mostrar(_ultimo.nome + " vai esperar no acampamento.", make_color_rgb(200, 190, 170));
    }
    array_push(global.grupo, companheiro_criar("dagna"));
    flag_set("dagna_no_grupo");
    aviso_mostrar("Dagna entrou para o grupo!", make_color_rgb(255, 220, 140));
}

function missao_mina_concluir() {
    if (flag("missao_mina_concluida")) return;
    flag_set("missao_mina_concluida");
    flag_set("dagna_no_grupo", false);

    // Ela sai do grupo e devolve o que você emprestou (fica só com a roupa e a picareta dela)
    var _d = companheiro_buscar("dagna");
    if (_d != undefined) {
        var _dela = global.companheiros.dagna.equip;
        for (var s = 0; s < SLOT.TOTAL; s++) {
            var _item = _d.equipado[s];
            if (_item != undefined && array_get_index(_dela, _item) == -1) inv_adicionar(_item);
        }
        var _i = array_get_index(global.grupo, _d);
        if (_i != -1) array_delete(global.grupo, _i, 1);
        else array_delete(global.reserva, array_get_index(global.reserva, _d), 1);
        aviso_mostrar("Dagna voltou para casa.", make_color_rgb(200, 190, 170));
    }

    // quem tinha ficado esperando volta para o lugar dele
    var _vaga = global.flags[$ "dagna_vaga"] ?? "";
    if (is_string(_vaga) && _vaga != "" && companheiro_buscar(_vaga) != undefined && companheiro_no_grupo(_vaga) == undefined) {
        if (grupo_alternar(_vaga)) aviso_mostrar(global.companheiros[$ _vaga].nome + " voltou para o grupo!", make_color_rgb(255, 220, 140));
    }

    global.ouro += 30;
    aviso_mostrar("Recompensa: 30 de ouro", make_color_rgb(255, 220, 140));

    // ela reaparece na forja, ao lado do Bram
    if (room == asset_get_index("rm_forja") && !instance_exists(obj_npc_dagna)) {
        var _tx = (instance_exists(obj_player) && obj_player.x == 11 * TILE && obj_player.y == 5 * TILE) ? 12 : 11;
        instance_create_depth(_tx * TILE, 5 * TILE, 0, obj_npc_dagna);
    }
}
