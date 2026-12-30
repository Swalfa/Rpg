// =====================================================================
//  scr_personagem  —  personagens do grupo e inimigos de combate
// =====================================================================

function Personagem(_nome, _raca) constructor {
    nome = _nome;
    raca = _raca;
    lado = "grupo";

    var _r = global.racas[$ _raca];
    base = {
        vida_max:  _r.vida_max,
        ataque:    _r.ataque,
        defesa:    _r.defesa,
        magia:     _r.magia,
        agilidade: _r.agilidade
    };
    equipado   = array_create(SLOT.TOTAL, undefined);   // id do item em cada slot
    nivel = 1;
    xp    = 0;
    vida  = base.vida_max;

    // aparência escolhida na criação (undefined/0 = padrão da raça)
    classe     = "";
    comp       = "";     // id do companheiro ("lyra", "mira", "kimi"); "" = herói
    cor_cabelo = undefined;
    tom_pele   = 0;      // de -2 (mais clara) a 2 (mais escura); 10 em diante = fantasia   // <<< NOVO
    // <<< NOVO: o resto do visual (listas e desenho no scr_aparencia); "" ou undefined = padrão
    penteado   = "";
    barba      = "";
    cor_olhos  = undefined;
    marca      = "";
    altura     = "";
    roupa      = "";
    cor_roupa  = undefined;
    cor_detalhe   = undefined;
    chapeu        = "";
    acessorio     = "";
    cor_acessorio = undefined;

    // usados no combate
    defendendo = false;
    caido      = false;          // <<< NOVO: derrubado por um golpe na fraqueza
    provocando = 0;              // <<< NOVO: turnos chamando a atenção dos inimigos
    veneno     = 0;              // <<< NOVO: turnos envenenado
    quebra     = 0;              // <<< NOVO: turnos com a defesa pela metade
    area       = [0, 0, 0, 0];   // <<< NOVO: retângulo dele na tela de combate
    flash      = 0;
    pos_x = 0; pos_y = 0;

    // Status total = base da raça + bônus de todos os equipamentos
    static stat = function(_s) {
        var _v = base[$ _s];
        for (var i = 0; i < SLOT.TOTAL; i++) {
            _v += item_bonus(equipado[i], _s);
        }
        return max(_v, 0);
    };

    // Equipa e devolve o item antigo daquele slot (ou undefined)
    static equipar = function(_id) {
        var _it = global.itens[$ _id];
        if (_it == undefined || _it.tipo != "equip") return undefined;
        var _antigo = equipado[_it.slot];
        equipado[_it.slot] = _id;
        vida = min(vida, stat("vida_max"));
        vigor = min(vigor, vigor_max());   // <<< NOVO
        return _antigo;
    };

    static desequipar = function(_slot) {
        var _antigo = equipado[_slot];
        equipado[_slot] = undefined;
        vida = min(vida, stat("vida_max"));
        vigor = min(vigor, vigor_max());   // <<< NOVO
        return _antigo;
    };

    static vivo = function() { return vida > 0; };

    // Veneno da arma equipada: { chance, turnos } ou undefined   // <<< NOVO
    static veneno_arma = function() {
        var _arma = equipado[SLOT.ARMA];
        return (_arma == undefined) ? undefined : global.itens[$ _arma][$ "veneno"];
    };

    // Vigor: gasto pelas habilidades. O máximo cresce com o nível e a Magia.   // <<< NOVO
    static vigor_max = function() { return 14 + nivel * 2 + floor(stat("magia") / 2); };

    // Ids das habilidades que ele já sabe: a da raça + as da classe ou do companheiro.   // <<< NOVO
    // É calculado pelo nível, então não precisa ir no save.
    static habilidades = function() {
        var _ids  = [global.racas[$ raca].habilidade];
        var _dono = (comp != "") ? global.companheiros[$ comp] : global.classes[$ classe];
        if (_dono == undefined) return _ids;
        for (var i = 0; i < array_length(_dono.habilidades); i++) {
            var _h = _dono.habilidades[i];
            if (nivel >= _h[1]) array_push(_ids, _h[0]);
        }
        return _ids;
    };

    // Tipo do ataque comum = o da arma equipada (sem arma: soco)   // <<< NOVO
    static tipo_ataque = function() {
        var _arma = equipado[SLOT.ARMA];
        if (_arma == undefined) return "impacto";
        return global.itens[$ _arma][$ "tipo_golpe"] ?? "impacto";
    };

    static xp_proximo = function() { return nivel * 20; };

    // Devolve true se subiu de nível
    static ganhar_xp = function(_qtd) {
        xp += _qtd;
        var _subiu = false;
        while (xp >= xp_proximo()) {
            xp -= xp_proximo();
            nivel++;
            base.vida_max  += 5;
            base.ataque    += 1;
            base.defesa    += 1;
            base.magia     += 1;
            base.agilidade += 1;
            _subiu = true;
        }
        if (_subiu) { vida = stat("vida_max"); vigor = vigor_max(); }   // <<< NOVO
        return _subiu;
    };

    vigor = vigor_max();   // <<< NOVO: começa cheio
}

function Inimigo(_tipo) constructor {
    tipo  = _tipo;
    dados = global.inimigos[$ _tipo];
    nome  = dados.nome;
    lado  = "inimigo";
    vida_max_real = max(1, round(dados.vida_max * dificuldade().vida_inimigo));   // dificuldade
    vida  = vida_max_real;
    defendendo = false;
    caido      = false;          // <<< NOVO: derrubado por um golpe na fraqueza
    provocando = 0;              // <<< NOVO: turnos chamando a atenção dos inimigos
    veneno     = 0;              // <<< NOVO: turnos envenenado
    quebra     = 0;              // <<< NOVO: turnos com a defesa pela metade
    area       = [0, 0, 0, 0];   // <<< NOVO: retângulo dele na tela de combate
    flash      = 0;
    pos_x = 0; pos_y = 0;

    static stat  = function(_s) {
        if (_s == "vida_max") return vida_max_real;
        return dados[$ _s] ?? 0;
    };
    static vivo  = function()   { return vida > 0; };
    static tipo_ataque = function() { return dados[$ "golpe"] ?? "impacto"; };   // <<< NOVO
}
