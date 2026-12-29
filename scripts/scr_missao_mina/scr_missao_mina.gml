// =====================================================================
//  scr_missao_mina  —  a missão da Dagna: buscar minério na mina velha
//
//  Flags, na ordem em que acontecem:
//    missao_mina            aceitou a missão (abre a mina em rm_vila2)
//    dagna_no_grupo         ela está viajando com o grupo (e some da forja)
//    inimigo_golem_mina     venceu o golem
//    minerio_encontrado     minerou o veio grande
//    visto_dagna_despedida  ela se despediu na saída da mina e foi a pé para a forja (scr_viagem)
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

// Ela sai do grupo e devolve o que você emprestou (fica só com a roupa e a picareta dela)
function dagna_sair() {
    var _d = companheiro_buscar("dagna");
    flag_set("dagna_no_grupo", false);
    if (_d == undefined) return;

    var _dela = global.companheiros.dagna.equip;
    for (var s = 0; s < SLOT.TOTAL; s++) {
        var _item = _d.equipado[s];
        if (_item != undefined && array_get_index(_dela, _item) == -1) inv_adicionar(_item);
    }
    var _i = array_get_index(global.grupo, _d);
    if (_i != -1) array_delete(global.grupo, _i, 1);
    else array_delete(global.reserva, array_get_index(global.reserva, _d), 1);
    aviso_mostrar("Dagna saiu do grupo.", make_color_rgb(200, 190, 170));

    // quem tinha ficado esperando volta para o lugar dele
    var _vaga = global.flags[$ "dagna_vaga"] ?? "";
    if (is_string(_vaga) && _vaga != "" && companheiro_buscar(_vaga) != undefined && companheiro_no_grupo(_vaga) == undefined) {
        if (grupo_alternar(_vaga)) aviso_mostrar(global.companheiros[$ _vaga].nome + " voltou para o grupo!", make_color_rgb(255, 220, 140));
    }
}

// Fim da conversa na saída da mina: ela sai do grupo e vai a pé até a forja   // <<< NOVO
function dagna_despedir() {
    var _d = companheiro_buscar("dagna");
    if (_d == undefined) return;

    // começa de onde ela está na fila
    var _ini = [22, 3];
    with (obj_seguidor) if (comp == "dagna") _ini = [round(alvo_x / TILE), round(alvo_y / TILE)];

    viagem_comecar(_d, [
        { sala: "rm_vila2", ini: _ini,     fim: [0, 10], passos: 32 },    // até a saída oeste
        { sala: "rm_vila",  ini: [39, 10], fim: [5, 5],  passos: 40 },    // até a porta da forja
        { sala: "rm_forja", ini: [9, 8],   fim: [11, 5], passos: 5 }      // até o lugar dela
    ], dagna_na_forja);
    dagna_sair();
    seguidores_atualizar();     // tira ela da fila...
    viagem_atualizar();         // ...e coloca quem viaja no mesmo tile, no mesmo instante
}

// Ela volta a ser a NPC da forja, ao lado do Bram
function dagna_na_forja() {
    if (room != asset_get_index("rm_forja") || instance_exists(obj_npc_dagna)) return;
    var _tx = (instance_exists(obj_player) && obj_player.x == 11 * TILE && obj_player.y == 5 * TILE) ? 12 : 11;
    instance_create_depth(_tx * TILE, 5 * TILE, 0, obj_npc_dagna);
}

// Ela está aqui para participar da conversa com o Bram?
function dagna_presente() {
    return companheiro_no_grupo("dagna") != undefined || instance_exists(obj_npc_dagna);
}

function missao_mina_concluir() {
    if (flag("missao_mina_concluida")) return;
    flag_set("missao_mina_concluida");
    global.ouro += 30;
    aviso_mostrar("Recompensa: 30 de ouro", make_color_rgb(255, 220, 140));

    // Se ela ainda está no grupo (não houve despedida na saída da mina), fica em casa agora
    if (companheiro_buscar("dagna") != undefined) {
        dagna_sair();
        seguidores_atualizar();
        dagna_na_forja();
    }
}
