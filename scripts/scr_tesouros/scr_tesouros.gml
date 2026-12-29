// =====================================================================
//  scr_tesouros  —  o que os baús (obj_bau) e os itens no chão (obj_item_chao) têm em comum
//
//  Exemplo de Creation Code:
//     itens = ["pocao_vida", "erva_curativa"];   // ids do scr_dados_itens
//     ouro  = 10;
//  Só para baús trancados:
//     chave       = "chave_ferro";
//     gasta_chave = true;
// =====================================================================

// Entrega os itens e o ouro ao grupo, com um aviso para cada tipo de coisa
function tesouro_dar(_itens, _ouro = 0) {
    var _contagem = {}, _ordem = [];
    for (var i = 0; i < array_length(_itens); i++) {
        var _id = _itens[i];
        if (!variable_struct_exists(global.itens, _id)) { show_debug_message("Tesouro: item não existe: " + string(_id)); continue; }
        inv_adicionar(_id);
        if (!variable_struct_exists(_contagem, _id)) { _contagem[$ _id] = 0; array_push(_ordem, _id); }
        _contagem[$ _id]++;
    }
    for (var i = 0; i < array_length(_ordem); i++) {
        var _qtd = _contagem[$ _ordem[i]];
        aviso_mostrar("Encontrou: " + global.itens[$ _ordem[i]].nome + ((_qtd > 1) ? " x" + string(_qtd) : ""), make_color_rgb(255, 220, 140));
    }
    if (_ouro > 0) {
        global.ouro += _ouro;
        aviso_mostrar("Encontrou: " + string(_ouro) + " de ouro", make_color_rgb(255, 220, 140));
    }
}

// Desenho do item no chão: devolve [sprite, frame]
// spr_itens_chao: 0 = saco de ouro, 1 = poção, 2 = erva, 3 = embrulho (equipamentos)
function item_icone(_id) {
    var _it = global.itens[$ _id];
    if (_it == undefined) return [spr_itens_chao, 3];
    switch (_it.tipo) {
        case "chave":      return [spr_chaves, _it.icone];
        case "material":   return [spr_minerio, 0];
        case "consumivel": return [spr_itens_chao, _it[$ "icone"] ?? 1];
        default:           return [spr_itens_chao, 3];
    }
}
