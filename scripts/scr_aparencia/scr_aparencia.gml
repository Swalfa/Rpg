// =====================================================================
//  scr_aparencia  —  tudo o que dá para mudar no visual do herói
//
//  Cada tipo de peça fica numa folha (spr_visual_...): uma linha por peça e
//  16 quadros por linha (4 por direção: baixo, esquerda, direita, cima).
//  Cada quadro tem 16x24 e 1 pixel vazio em volta, então a célula tem 18x26.
//
//  As peças são cinza e recebem a cor na hora de desenhar (cinza x cor).
//
//  Peça nova: desenhe uma linha no fim da folha, ponha o id no fim da lista
//  em global.visual e o nome bonito em visual_opcoes().
// =====================================================================

global.visual = {   // a ordem é a mesma das linhas das folhas
    roupas:     ["armadura", "manto", "casaco", "tunica", "avental", "vestido", "colete", "nobre", "barbaro"],   // 4 linhas cada: fixo, pele, roupa, detalhe
    cabelos:    ["curto", "longo", "trancas", "rabo", "moicano", "espetado", "franja", "chanel", "ondulado", "black", "coque", "marias", "dreads", "careca"],
    barbas:     ["curta", "longa", "bigode", "cavanhaque", "trancada", "costeleta"],
    marcas:     ["cicatriz", "sardas", "pinta", "guerra", "tatuagem", "caveira", "maquiagem"],
    chapeus:    ["faixa", "bandana", "boina", "mago", "capuz", "laco", "palha", "elmo", "coroa", "flores", "chifres"],   // 2 linhas cada: pintada, fixa
    acessorios: ["cachecol", "capa", "colar", "oculos", "monoculo", "tapa_olho", "mascara", "brincos"]
};

// Campos do Personagem que guardam a aparência (vão para o save).
// "" ou undefined = o padrão da raça ou da classe
global.visual_campos = ["cor_cabelo", "tom_pele", "penteado", "barba", "cor_olhos", "marca", "altura",
    "roupa", "cor_roupa", "cor_detalhe", "chapeu", "acessorio", "cor_acessorio"];

// Peles de fantasia: tom_pele de 10 em diante
global.peles_fantasia = [make_color_rgb(140, 180, 226), make_color_rgb(176, 178, 190), make_color_rgb(196, 164, 220),
    make_color_rgb(150, 200, 130), make_color_rgb(222, 120, 112), make_color_rgb(240, 208, 120)];

// Cor da pele: a da raça, mais clara ou mais escura conforme o tom (-2 a 2), ou uma de fantasia (10+)
function pele_cor(_raca, _tom) {
    if (_tom >= 10) return global.peles_fantasia[min(_tom - 10, array_length(global.peles_fantasia) - 1)];
    var _c = global.racas[$ _raca].cor_pele;
    if (_tom <= 0) return merge_color(_c, c_white, [0.25, 0.42, 0.6][min(-_tom, 2)]);
    return merge_color(_c, make_color_rgb(84, 46, 34), (_tom == 1) ? 0.35 : 0.78);
}

// As linhas da tela "Mudar aparência": o campo, os valores possíveis e os nomes.
// "cor: true" mostra um quadradinho com a cor. Tela, sorteio e prévia usam esta mesma tabela.
function visual_opcoes() {
    var _cores = [undefined, make_color_rgb(190, 60, 54), make_color_rgb(214, 120, 54), make_color_rgb(214, 170, 64),
        make_color_rgb(72, 140, 80), make_color_rgb(64, 160, 156), make_color_rgb(70, 110, 190), make_color_rgb(48, 60, 120),
        make_color_rgb(130, 80, 170), make_color_rgb(216, 116, 160), make_color_rgb(120, 80, 52), make_color_rgb(72, 70, 86),
        make_color_rgb(140, 142, 156), make_color_rgb(226, 222, 212)];
    var _nomes = ["Vermelho", "Laranja", "Dourado", "Verde", "Turquesa", "Azul", "Azul-escuro", "Roxo", "Rosa",
        "Marrom", "Preto", "Cinza", "Branco"];
    // lista de ids com uma opção na frente ("" = padrão ou nenhum)
    var _mais = function(_v, _lista) { return array_concat([_v], _lista); };
    return [
        { rot: "Penteado", campo: "penteado", cor: false, val: _mais("", global.visual.cabelos),
          nomes: ["Padrão da raça", "Curto", "Longo", "Tranças", "Rabo de cavalo", "Moicano", "Espetado", "Franja de lado",
                  "Chanel", "Ondulado", "Black power", "Coque", "Maria-chiquinha", "Dreads", "Careca"] },
        { rot: "Cor do cabelo", campo: "cor_cabelo", cor: true,
          val: [undefined, make_color_rgb(30, 25, 25), make_color_rgb(62, 38, 26), make_color_rgb(95, 60, 35), make_color_rgb(230, 205, 120),
                make_color_rgb(246, 236, 200), make_color_rgb(175, 60, 30), make_color_rgb(230, 126, 50), make_color_rgb(140, 140, 150),
                make_color_rgb(225, 225, 230), make_color_rgb(200, 40, 50), make_color_rgb(232, 120, 170), make_color_rgb(140, 80, 190),
                make_color_rgb(70, 90, 175), make_color_rgb(60, 170, 170), make_color_rgb(60, 140, 80)],
          nomes: ["Padrão da raça", "Preto", "Castanho-escuro", "Castanho", "Loiro", "Platinado", "Ruivo", "Laranja", "Grisalho",
                  "Branco", "Vermelho", "Rosa", "Roxo", "Azul", "Turquesa", "Verde"] },
        { rot: "Barba", campo: "barba", cor: false, val: array_concat(["", "nenhuma"], global.visual.barbas),
          nomes: ["Padrão da raça", "Sem barba", "Curta", "Longa", "Bigode", "Cavanhaque", "Trançada", "Costeletas"] },
        { rot: "Cor dos olhos", campo: "cor_olhos", cor: true,
          val: [undefined, make_color_rgb(110, 66, 36), make_color_rgb(70, 130, 210), make_color_rgb(60, 156, 90), make_color_rgb(226, 160, 50),
                make_color_rgb(140, 150, 166), make_color_rgb(170, 100, 226), make_color_rgb(216, 50, 50), make_color_rgb(244, 220, 90)],
          nomes: ["Padrão da raça", "Castanhos", "Azuis", "Verdes", "Âmbar", "Cinza", "Violeta", "Vermelhos", "Dourados"] },
        { rot: "Pele", campo: "tom_pele", cor: true, val: [0, -2, -1, 1, 2, 10, 11, 12, 13, 14, 15],
          nomes: ["Padrão da raça", "Muito clara", "Clara", "Escura", "Muito escura", "Azulada", "Cinzenta", "Lilás", "Esverdeada", "Avermelhada", "Dourada"] },
        { rot: "Marca no rosto", campo: "marca", cor: false, val: _mais("", global.visual.marcas),
          nomes: ["Nenhuma", "Cicatriz", "Sardas", "Pinta", "Pintura de guerra", "Tatuagem", "Caveira", "Maquiagem"] },
        { rot: "Altura", campo: "altura", cor: false, val: ["", "alto", "baixo"], nomes: ["Padrão da raça", "Alta", "Baixa"] },
        { rot: "Roupa", campo: "roupa", cor: false, val: _mais("", global.visual.roupas),
          nomes: ["Padrão da classe", "Armadura", "Manto", "Casaco", "Túnica", "Avental", "Vestido", "Colete", "Traje nobre", "Peles"] },
        { rot: "Cor da roupa", campo: "cor_roupa", cor: true, val: _cores, nomes: _mais("Padrão da classe", _nomes) },
        { rot: "Cor dos detalhes", campo: "cor_detalhe", cor: true, val: _cores, nomes: _mais("Padrão", _nomes) },
        { rot: "Na cabeça", campo: "chapeu", cor: false, val: _mais("", global.visual.chapeus),
          nomes: ["Nada", "Faixa", "Bandana", "Boina", "Chapéu de mago", "Capuz", "Laço", "Chapéu de palha", "Elmo", "Coroa", "Coroa de flores", "Chifres"] },
        { rot: "Acessório", campo: "acessorio", cor: false, val: _mais("", global.visual.acessorios),
          nomes: ["Nenhum", "Cachecol", "Capa", "Colar", "Óculos", "Monóculo", "Tapa-olho", "Máscara", "Brincos"] },
        { rot: "Cor do acessório", campo: "cor_acessorio", cor: true, val: _cores, nomes: _mais("Padrão", _nomes) }
    ];
}

// A cor que aparece de verdade (trata o "padrão"). Usada no desenho e nos quadradinhos da tela
function visual_cor(_p, _campo) {
    var _r = global.racas[$ _p.raca];
    switch (_campo) {
        case "cor_cabelo":    return _p.cor_cabelo    ?? _r.cor_cabelo;
        case "tom_pele":      return pele_cor(_p.raca, _p.tom_pele);
        case "cor_olhos":     return _p.cor_olhos     ?? _r.cor_olhos;
        case "cor_roupa":     return _p.cor_roupa     ?? global.classes[$ (_p.classe != "") ? _p.classe : "guerreiro"].cor_roupa;
        case "cor_detalhe":   return _p.cor_detalhe   ?? make_color_rgb(232, 200, 96);
        case "cor_acessorio": return _p.cor_acessorio ?? make_color_rgb(200, 62, 56);
    }
    return c_white;
}

// Sorteia uma posição para cada linha da tabela. O que deixaria tudo carregado
// demais (barba, marca, chapéu, acessório) só aparece de vez em quando.
function visual_sortear(_tab, _indices) {
    for (var i = 0; i < array_length(_tab); i++) {
        var _t = _tab[i], _n = array_length(_t.val), _k = irandom(_n - 1);
        switch (_t.campo) {
            case "barba":     if (random(1) < 0.6) _k = 1;             break;   // sem barba
            case "marca":     if (random(1) < 0.6) _k = 0;             break;
            case "chapeu":    if (random(1) < 0.5) _k = 0;             break;
            case "acessorio": if (random(1) < 0.4) _k = 0;             break;
            case "altura":    if (random(1) < 0.6) _k = 0;             break;
            case "tom_pele":  if (random(1) < 0.85) _k = irandom(4);   break;   // quase sempre um tom natural
        }
        _indices[@ i] = _k;
    }
}

// ---------------------------------------------------------------------
//  DESENHO
// ---------------------------------------------------------------------

// Linhas _ini até _fim (sem incluir _fim) de uma peça da folha. _y = onde fica a linha 0 dela.
function visual_peca(_spr, _linha, _img, _x, _y, _esc, _cor, _ini = 0, _fim = 24) {
    if (_fim <= _ini) return;
    draw_sprite_part_ext(_spr, 0, _img * 18 + 1, _linha * 26 + 1 + _ini, 16, _fim - _ini,
        _x, _y + _ini * _esc, _esc, _esc, _cor, draw_get_alpha());
}

// Posição na lista; se o save tiver uma peça que não existe mais, usa a primeira
function visual_linha(_lista, _id) { return max(0, array_get_index(_lista, _id)); }

// O herói, peça por peça, de trás para a frente.
// _x, _y = canto do tile dos pés; _linhas > 0 = só o busto (veja desenhar_personagem).
function desenhar_heroi(_p, _x, _y, _dir, _anim, _esc, _linhas) {
    var _v = global.visual, _r = global.racas[$ _p.raca];
    var _cl    = global.classes[$ (_p.classe != "") ? _p.classe : "guerreiro"];
    var _passo = floor(_anim) mod 4;
    var _img   = _dir * 4 + _passo;
    var _topo  = (_linhas > 0) ? _y : _y - 8 * _esc;          // o desenho tem 24 de altura, o tile 16
    var _max   = (_linhas > 0) ? _linhas : 24;
    var _baixo = (_p.altura != "") ? (_p.altura == "baixo") : _r.baixo;

    var _pele = visual_cor(_p, "tom_pele");
    var _cab  = merge_color(visual_cor(_p, "cor_cabelo"), c_white, 0.15);
    var _acor = visual_cor(_p, "cor_acessorio");

    // ---------- corpo: 4 camadas (fixa, pele, roupa, detalhe) ----------
    // Gente baixa usa o mesmo desenho sem 2 linhas da barriga: a parte de cima desce 2 pixels.
    var _l     = visual_linha(_v.roupas, (_p.roupa != "") ? _p.roupa : _cl.roupa) * 4;
    var _cores = [c_white, _pele, visual_cor(_p, "cor_roupa"), visual_cor(_p, "cor_detalhe")];
    var _corte = 17 - (_passo mod 2);                          // nos passos 1 e 3 o tronco sobe 1 pixel
    for (var i = 0; i < 4; i++) {
        if (_baixo) {
            visual_peca(spr_visual_roupas, _l + i, _img, _x, _topo + 2 * _esc, _esc, _cores[i], 0, min(_corte, _max - 2));
            visual_peca(spr_visual_roupas, _l + i, _img, _x, _topo, _esc, _cores[i], _corte + 2, _max);
        } else visual_peca(spr_visual_roupas, _l + i, _img, _x, _topo, _esc, _cores[i], 0, _max);
    }

    // ---------- da cabeça para cima ----------
    if (_baixo) { _topo += 2 * _esc; _max -= 2; }
    visual_peca(spr_visual_racas, 6, _img, _x, _topo, _esc, visual_cor(_p, "cor_olhos"), 0, _max);
    if (_p.marca != "") visual_peca(spr_visual_marcas, visual_linha(_v.marcas, _p.marca), _img, _x, _topo, _esc, c_white, 0, _max);

    // cachecol, capa e colar ficam embaixo do cabelo; o resto, por cima de tudo
    var _ac = _p.acessorio, _atras = (_ac == "cachecol" || _ac == "capa" || _ac == "colar");
    if (_atras) visual_peca(spr_visual_acessorios, visual_linha(_v.acessorios, _ac), _img, _x, _topo, _esc, _acor, 0, _max);

    // cabelo volumoso não cabe no elmo, e o capuz esconde tudo
    var _pent = (_p.penteado != "") ? _p.penteado : _r.penteado;
    if (_p.chapeu == "elmo" && array_contains(["black", "coque", "moicano", "espetado", "rabo"], _pent)) _pent = "curto";
    if (_p.chapeu == "capuz") _pent = "careca";
    if (_pent == "careca" || _pent == "moicano")
        visual_peca(spr_visual_cabelos, visual_linha(_v.cabelos, "careca"), _img, _x, _topo, _esc, _pele, 0, _max);
    if (_pent != "careca")
        visual_peca(spr_visual_cabelos, visual_linha(_v.cabelos, _pent), _img, _x, _topo, _esc, _cab, 0, _max);

    var _barba = (_p.barba != "") ? _p.barba : _r.barba;
    if (_barba != "nenhuma") visual_peca(spr_visual_barbas, visual_linha(_v.barbas, _barba), _img, _x, _topo, _esc, _cab, 0, _max);

    // orelhas, presas e chifres da raça (2 linhas: fixa e pele)
    var _rl = array_get_index(["elfo", "orc", "tiefling"], _p.raca);
    if (_rl != -1) {
        visual_peca(spr_visual_racas, _rl * 2,     _img, _x, _topo, _esc, c_white, 0, _max);
        visual_peca(spr_visual_racas, _rl * 2 + 1, _img, _x, _topo, _esc, _pele, 0, _max);
    }
    if (_p.chapeu != "") {
        var _h = visual_linha(_v.chapeus, _p.chapeu) * 2;
        visual_peca(spr_visual_chapeus, _h,     _img, _x, _topo, _esc, _acor, 0, _max);
        visual_peca(spr_visual_chapeus, _h + 1, _img, _x, _topo, _esc, c_white, 0, _max);
    }
    if (_ac != "" && !_atras) visual_peca(spr_visual_acessorios, visual_linha(_v.acessorios, _ac), _img, _x, _topo, _esc, _acor, 0, _max);
}
