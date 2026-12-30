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
        aviso_mostrar("Encontrou: " + global.itens[$ _ordem[i]].nome + ((_qtd > 1) ? " x" + string(_qtd) : ""), make_color_rgb(255, 220, 140), _ordem[i]);   // <<< NOVO: com o desenho do item
    }
    if (_ouro > 0) {
        global.ouro += _ouro;
        aviso_mostrar("Encontrou: " + string(_ouro) + " de ouro", make_color_rgb(255, 220, 140), "ouro");   // <<< NOVO
    }
}

// Desenho do item no chão: devolve [sprite, frame]
// spr_itens_chao: 0 = saco de ouro, 1 = poção, 2 = erva, 3 = embrulho,
//                 4 em diante = um desenho para cada SLOT de equipamento   // <<< NOVO
function item_icone(_id) {
    if (_id == "ouro") return [spr_itens_chao, 0];   // <<< NOVO
    var _it = global.itens[$ _id];
    if (_it == undefined) return [spr_itens_chao, 3];
    switch (_it.tipo) {
        case "chave":      return [spr_chaves, _it.icone];
        case "material":   return [spr_minerio, 0];
        case "consumivel": return [spr_itens_chao, _it[$ "icone"] ?? 1];
        case "equip":      return [spr_itens_chao, 4 + _it.slot];   // <<< NOVO
        default:           return [spr_itens_chao, 3];
    }
}

// <<< NOVO: desenho grande do item (24x24), usado nas telas.
// O spr_ui_itens é uma tira com um quadro ao lado do outro, na mesma ordem desta lista.
// Item que não está na lista aparece como embrulho (o último quadro).
function item_quadro(_id) {
    static _ordem = [
        "capuz_couro", "elmo_ferro", "tunica_linho", "cota_malha", "manto_arcano",
        "adaga", "presa_violeta", "espada_ferro", "cajado_carvalho", "machado_guerra",
        "picareta", "escudo_madeira", "amuleto_lua", "pocao_vida", "erva_curativa",
        "minerio", "chave_ferro", "chave_dourada", "chave_masmorra", "ouro"
    ];
    var _it   = global.itens[$ _id];
    var _base = (_it == undefined) ? _id : (_it[$ "id_base"] ?? _id);   // "espada_ferro_mais2" usa o desenho da "espada_ferro"
    var _n    = array_get_index(_ordem, _base);
    return (_n < 0) ? array_length(_ordem) : _n;
}

// x, y = canto de cima, à esquerda
function item_desenhar(_id, _x, _y, _esc = 1, _cor = c_white, _alfa = 1) {
    draw_sprite_part_ext(spr_ui_itens, 0, item_quadro(_id) * 24, 0, 24, 24, _x, _y, _esc, _esc, _cor, _alfa);
}
