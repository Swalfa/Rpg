// =====================================================================
//  scr_loja  —  lojas: o que cada uma vende e por quanto
//
//  Loja nova: uma entrada em global.lojas e, numa conversa,
//     acao: function() { loja_abrir("nome_da_loja"); }
//  O preço fica no próprio item (campo "preco" no scr_dados_itens).
// =====================================================================

global.lojas = {
    farmacia: { nome: "Farmácia da Melissa", dono: "melissa", itens: ["erva_curativa", "pocao_vida"] }
};

#macro LOJA_MAX 9       // quantos dá para levar de uma vez

// Quem tem boa reputação paga 30% a menos (arredonda para cima)
function loja_preco(_id) {
    var _p = global.itens[$ _id][$ "preco"] ?? 10;
    return rep_boa() ? ceil(_p * 0.7) : _p;
}

// Cobra e entrega. Devolve false se faltar ouro; nesse caso, nada muda.
function loja_comprar(_id, _qtd) {
    var _total = loja_preco(_id) * _qtd;
    if (_qtd < 1 || global.ouro < _total) return false;
    global.ouro -= _total;
    inv_adicionar(_id, _qtd);
    return true;
}

function loja_abrir(_nome) {
    instance_create_depth(0, 0, -1000, obj_loja, { loja: global.lojas[$ _nome] });
}
