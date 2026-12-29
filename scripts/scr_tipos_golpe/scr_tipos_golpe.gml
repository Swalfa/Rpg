// =====================================================================
//  scr_tipos_golpe  —  tipos de golpe, fraquezas e resistências
//
//  Todo golpe tem um TIPO (corte, fogo...). Cada alvo tem duas listas:
//     fraquezas:    ["fogo"]   -> 1.5x de dano, derruba e dá TURNO EXTRA
//     resistencias: ["gelo"]   -> metade do dano
//  Onde ficam: inimigos em scr_dados_inimigos, grupo em scr_dados_racas,
//  tipo da arma em scr_dados_itens (tipo_golpe).
// =====================================================================

#macro DANO_FRAQUEZA    1.5
#macro DANO_RESISTENCIA 0.5
#macro CONJUNTO_PODER   0.6    // <<< NOVO: força de cada pessoa no Ataque em Conjunto (1 = um ataque comum)

function dados_tipos_golpe() {
    global.tipos_golpe = {
        corte:      { nome: "Corte",      cor: make_color_rgb(215, 220, 230) },
        perfuracao: { nome: "Perfuração", cor: make_color_rgb(190, 215, 150) },
        impacto:    { nome: "Impacto",    cor: make_color_rgb(220, 170, 110) },
        fogo:       { nome: "Fogo",       cor: make_color_rgb(250, 130, 60) },
        gelo:       { nome: "Gelo",       cor: make_color_rgb(130, 205, 250) },
        luz:        { nome: "Luz",        cor: make_color_rgb(255, 240, 160) }
    };
    global.lista_tipos_golpe = ["corte", "perfuracao", "impacto", "fogo", "gelo", "luz"];
}

function golpe_nome(_tipo) { return global.tipos_golpe[$ _tipo].nome; }

// Como o alvo reage ao tipo: 1 = fraco | 0 = normal | -1 = resiste
function golpe_relacao(_alvo, _tipo) {
    var _d = (_alvo.lado == "inimigo") ? _alvo.dados : global.racas[$ _alvo.raca];
    if (array_get_index(_d[$ "fraquezas"]    ?? [], _tipo) != -1) return 1;
    if (array_get_index(_d[$ "resistencias"] ?? [], _tipo) != -1) return -1;
    return 0;
}

// O que o jogador já descobriu. Fica nas flags, então vai junto no save.
function golpe_descobrir(_alvo, _tipo) {
    if (_alvo.lado == "inimigo") flag_set("golpe_" + _alvo.tipo + "_" + _tipo);
}
function golpe_conhecido(_alvo, _tipo) {
    return _alvo.lado == "grupo" || flag("golpe_" + _alvo.tipo + "_" + _tipo);
}

// "Fogo, Luz, ?"  (o "?" some quando todos os tipos já foram testados)
function golpe_fraquezas_texto(_alvo) {
    var _txt = "", _falta = false;
    for (var i = 0; i < array_length(global.lista_tipos_golpe); i++) {
        var _t = global.lista_tipos_golpe[i];
        if (!golpe_conhecido(_alvo, _t)) { _falta = true; continue; }
        if (golpe_relacao(_alvo, _t) == 1) _txt += ((_txt == "") ? "" : ", ") + golpe_nome(_t);
    }
    if (_falta) _txt += (_txt == "") ? "?" : ", ?";
    return (_txt == "") ? "nenhuma" : _txt;
}
