// =====================================================================
//  scr_melhorias  —  melhorar armas e armaduras na forja
//
//  Cada equipamento ganha versões prontas em global.itens: "espada_ferro" vira também
//  "espada_ferro_mais1", "espada_ferro_mais2" e "espada_ferro_mais3".
//  Melhorar é só trocar um id pelo seguinte. Por isso o inventário, o menu de
//  equipamento, o combate e o save funcionam sem saber que a melhoria existe.
//  Um equipamento novo no scr_dados_itens ganha as versões dele sozinho.
// =====================================================================

#macro MELHORIA_MAX   3    // até +3

// Custo de cada passo: +1, +2, +3
global.melhoria_precos  = [15, 30, 50];
global.melhoria_minerio = [0, 1, 2];        // quantos "minerio" cada passo gasta

// O que cada aba da forja mostra (acessórios não melhoram)
global.melhoria_abas = [[SLOT.ARMA], [SLOT.CABECA, SLOT.CORPO, SLOT.ESCUDO]];

// Quanto o status principal sobe por passo: armas +2, armaduras +1
function melhoria_bonus(_it) { return (_it.slot == SLOT.ARMA) ? 2 : 1; }

// O status que sobe: o maior entre Ataque, Magia e Defesa do próprio item
function melhoria_status(_it) {
    var _melhor = (_it.slot == SLOT.ARMA) ? "ataque" : "defesa";
    var _lista  = ["ataque", "magia", "defesa"];
    for (var i = 0; i < 3; i++) {
        if ((_it.bonus[$ _lista[i]] ?? 0) > (_it.bonus[$ _melhor] ?? 0)) _melhor = _lista[i];
    }
    return _melhor;
}

// Chamada no fim do dados_itens(): cria as versões +1, +2 e +3
function melhorias_criar() {
    var _ids = variable_struct_get_names(global.itens);
    for (var i = 0; i < array_length(_ids); i++) {
        var _base = global.itens[$ _ids[i]];
        if (_base.tipo != "equip" || _base.slot == SLOT.ACESSORIO) continue;
        _base.melhoria = 0;
        _base.id_base  = _ids[i];
        var _st = melhoria_status(_base);
        for (var n = 1; n <= MELHORIA_MAX; n++) {
            var _novo = variable_clone(_base);        // cópia separada: mudar uma não muda a outra
            _novo.nome        = _base.nome + " +" + string(n);
            _novo.melhoria    = n;
            _novo.bonus[$ _st] = (_base.bonus[$ _st] ?? 0) + n * melhoria_bonus(_base);
            global.itens[$ _ids[i] + "_mais" + string(n)] = _novo;
        }
    }
}

// Id da próxima versão, ou undefined se já está no máximo
function melhoria_proxima(_id) {
    var _it = global.itens[$ _id];
    if (_it.melhoria >= MELHORIA_MAX) return undefined;
    return _it.id_base + "_mais" + string(_it.melhoria + 1);
}

function melhoria_preco(_id)   { return global.melhoria_precos[global.itens[$ _id].melhoria]; }
function melhoria_custo_minerio(_id) { return global.melhoria_minerio[global.itens[$ _id].melhoria]; }
function melhoria_pode(_id)    { return global.ouro >= melhoria_preco(_id) && inv_contar("minerio") >= melhoria_custo_minerio(_id); }

// As armaduras só abrem depois da missão da mina
function melhoria_aba_aberta(_aba) { return _aba == 0 || flag("missao_mina_concluida"); }

// O que dá para melhorar numa aba: primeiro o que está equipado (grupo e reserva), depois a mochila.
// dono = o Personagem que está usando, ou undefined se está na mochila
function melhoria_lista(_aba) {
    var _lista = [], _todos = grupo_todos(), _slots = global.melhoria_abas[_aba];
    if (!melhoria_aba_aberta(_aba)) return _lista;
    for (var i = 0; i < array_length(_todos); i++) for (var s = 0; s < array_length(_slots); s++) {
        var _item = _todos[i].equipado[_slots[s]];
        if (_item != undefined) array_push(_lista, { id_item: _item, dono: _todos[i] });
    }
    for (var s = 0; s < array_length(_slots); s++) {
        var _bolsa = inv_equipaveis(_slots[s]);
        for (var i = 0; i < array_length(_bolsa); i++) array_push(_lista, { id_item: _bolsa[i], dono: undefined });
    }
    return _lista;
}

// Paga e troca o item pela próxima versão. Devolve o id novo, ou undefined se não deu.
function melhoria_fazer(_entrada) {
    var _id = _entrada.id_item, _novo = melhoria_proxima(_id);
    if (_novo == undefined || !melhoria_pode(_id)) return undefined;
    var _preco = melhoria_preco(_id), _min = melhoria_custo_minerio(_id);

    if (_entrada.dono != undefined) {
        _entrada.dono.equipado[global.itens[$ _id].slot] = _novo;   // continua com quem usa
    } else {
        if (!inv_remover(_id)) return undefined;
        inv_adicionar(_novo);                                       // só um: os outros iguais ficam como estão
    }
    global.ouro -= _preco;
    repeat (_min) inv_remover("minerio");
    return _novo;
}
