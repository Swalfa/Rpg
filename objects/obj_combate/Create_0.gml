/// obj_combate — Create
// Combate por turnos. A ordem é pela Agilidade. Nada de dados na tela:
// o dano é calculado pelos status, com uma variação pequena e invisível.
// Tela no estilo Omori (inimigos no centro, retratos nos cantos) e regras no estilo
// Persona: acertar a FRAQUEZA derruba o alvo e dá um TURNO EXTRA a quem acertou.   // <<< NOVO
global.estado = ESTADO.COMBATE;

// Permite testar rodando direto na rm_combate
cfg = global.combate ?? { inimigos: ["lobo", "goblin"], flag_vitoria: "", pode_fugir: true };

grupo    = global.grupo;
inimigos = [];

// ---------- monta os inimigos (com letra quando repetem: Goblin A, Goblin B) ----------
var _total = {};
for (var i = 0; i < array_length(cfg.inimigos); i++) {
    var _t = cfg.inimigos[i];
    _total[$ _t] = (_total[$ _t] ?? 0) + 1;
}
var _contagem = {};
for (var i = 0; i < array_length(cfg.inimigos); i++) {
    var _t = cfg.inimigos[i];
    var _e = new Inimigo(_t);
    if (_total[$ _t] > 1) {
        _contagem[$ _t] = (_contagem[$ _t] ?? 0) + 1;
        _e.nome += " " + chr(64 + _contagem[$ _t]);
    }
    // <<< NOVO: lado a lado no centro; quanto mais inimigos, menores eles ficam
    var _n   = array_length(cfg.inimigos);
    var _esp = [0, 150, 120, 90][min(_n, 4) - 1];       // distância entre eles
    _e.tam   = [128, 112, 96, 80][min(_n, 4) - 1];      // altura na tela
    _e.pos_x = GUI_W / 2 + (i - (_n - 1) / 2) * _esp;
    _e.pos_y = 236;                                     // onde ficam os pés
    _e.area  = [_e.pos_x - _e.tam / 2, _e.pos_y - _e.tam, _e.pos_x + _e.tam / 2, _e.pos_y + 24];
    array_push(inimigos, _e);
}

// <<< NOVO: um quadro em cada canto. Ordem: herói embaixo à esquerda, depois
// embaixo à direita, em cima à esquerda e em cima à direita.
var _cantos = [[8, 240], [516, 240], [8, 8], [516, 8]];
for (var i = 0; i < array_length(grupo); i++) {
    var _p = grupo[i];
    var _c = _cantos[i];
    _p.area  = [_c[0], _c[1], _c[0] + 116, _c[1] + 112];
    _p.pos_x = _c[0] + 58;
    _p.pos_y = _c[1] + 112;
    _p.caido = false;
    _p.recarga = 0;
    _p.defendendo = false;
    _p.flash = 0;
}

estado    = "inicio";     // inicio | menu | alvo | item | pensando | mensagem | fim
mensagem  = "Inimigos surgem!";
timer     = 60;
resultado = "";

ordem  = [];
indice = 0;
atual  = undefined;

menu_opcoes    = ["Atacar", "Habilidade", "Item", "Defender", "Fugir"];
menu_sel       = 0;
acao_pendente  = "";
alvo_lado      = "inimigo";
alvo_sel       = 0;
item_lista     = [];
item_sel       = 0;
item_escolhido = "";
numeros        = [];      // números de dano flutuando
hover_combatente = undefined;   // quem está embaixo do mouse
turno_extra    = false;   // <<< NOVO: quem agiu acertou uma fraqueza e joga de novo

// ---------- áreas clicáveis (as mesmas posições usadas no Draw GUI) ----------
// <<< NOVO: comandos e itens em 2 colunas de 3 linhas, preenchidas de cima para baixo
LINHAS = 3;
comando_rect = function(_i) {
    var _x = 144 + (_i div LINHAS) * 180, _y = 272 + (_i mod LINHAS) * 19;
    return [_x, _y, _x + 172, _y + 18];
};
item_rect = function(_i) { return comando_rect(_i mod (LINHAS * 2)); };   // 6 itens por página

// Anda na grade: cima/baixo na coluna, esquerda/direita troca de coluna
grade_mover = function(_sel, _total, _dv, _dh) {
    if (_dv != 0) return ciclo(_sel + _dv, _total);
    if (_dh != 0) {
        var _novo = _sel + _dh * LINHAS;
        if (_novo < 0) return _sel;
        if (_novo >= _total) return ((_sel div LINHAS) < ((_total - 1) div LINHAS)) ? _total - 1 : _sel;
        return _novo;
    }
    return _sel;
};

// Devolve o combatente da lista que está embaixo do mouse (ou undefined)
combatente_no_mouse = function(_lista) {
    var _mx = mouse_gui_x(), _my = mouse_gui_y();
    var _melhor = undefined, _dist = 9999;
    for (var i = 0; i < array_length(_lista); i++) {
        var _c = _lista[i];
        var _a = _c.area;                                                          // <<< NOVO
        if (_mx >= _a[0] && _mx <= _a[2] && _my >= _a[1] && _my <= _a[3]) {        // <<< NOVO
            var _d = abs(_mx - _c.pos_x);
            if (_d < _dist) { _dist = _d; _melhor = _c; }
        }
    }
    if (_melhor != undefined) global.cursor_hover = true;
    return _melhor;
};

// =====================================================================
//  FUNÇÕES
// =====================================================================

vivos = function(_arr) {
    var _r = [];
    for (var i = 0; i < array_length(_arr); i++) if (_arr[i].vivo()) array_push(_r, _arr[i]);
    return _r;
};

comecar_rodada = function() {
    ordem = array_concat(vivos(grupo), vivos(inimigos));
    array_sort(ordem, function(_a, _b) { return _b.stat("agilidade") - _a.stat("agilidade"); });
    indice = 0;
};

proximo_turno = function() {
    if (array_length(vivos(inimigos)) == 0) { vitoria(); return; }
    if (array_length(vivos(grupo)) == 0)    { derrota(); return; }

    // <<< NOVO: acertou uma fraqueza? A mesma pessoa joga de novo.
    if (turno_extra && atual != undefined && atual.vivo()) {
        turno_extra = false;
        iniciar_vez("Turno extra! ");
        return;
    }
    turno_extra = false;

    while (true) {
        if (indice >= array_length(ordem)) comecar_rodada();
        atual = ordem[indice];
        indice++;
        if (atual.vivo()) break;
    }
    atual.defendendo = false;
    atual.caido = false;                    // <<< NOVO: levanta quando chega a vez dele
    if (atual.recarga > 0) atual.recarga--;
    iniciar_vez();
};

// Abre o menu (grupo) ou prepara o ataque (inimigo)   // <<< NOVO
iniciar_vez = function(_antes = "") {
    if (atual.lado == "grupo") {
        estado   = "menu";
        menu_sel = 0;
        mensagem = _antes + "Vez de " + atual.nome + ".";
    } else {
        estado   = "pensando";
        timer    = 25;
        mensagem = _antes + atual.nome + " se prepara...";
    }
};

abrir_alvos = function(_lado) {
    alvo_lado = _lado;
    alvo_sel  = 0;
    estado    = "alvo";
};

alvos_validos = function() {
    return (alvo_lado == "inimigo") ? vivos(inimigos) : vivos(grupo);
};

calcular_dano = function(_atk, _def, _alvo, _tipo) {
    var _d = max(1, _atk - _def * 0.5) * random_range(0.9, 1.1);
    var _rel = golpe_relacao(_alvo, _tipo);          // <<< NOVO
    if (_rel == 1)  _d *= DANO_FRAQUEZA;             // <<< NOVO
    if (_rel == -1) _d *= DANO_RESISTENCIA;          // <<< NOVO
    if (atual != undefined && atual.lado == "inimigo") _d *= dificuldade().dano_inimigo;
    if (_alvo.defendendo) _d *= 0.5;
    return max(1, round(_d));
};

// Dá o golpe e devolve o texto. É aqui que a fraqueza vira queda e turno extra.   // <<< NOVO
golpear = function(_ator, _alvo, _atk, _def, _tipo) {
    var _rel  = golpe_relacao(_alvo, _tipo);
    var _dano = calcular_dano(_atk, _def, _alvo, _tipo);
    var _cor  = (_rel == 1) ? make_color_rgb(255, 210, 90) : ((_rel == -1) ? make_color_rgb(160, 160, 175) : c_white);
    aplicar_dano(_alvo, _dano, _cor);
    golpe_descobrir(_alvo, _tipo);

    var _txt = string(_dano) + " de dano em " + _alvo.nome + ".";
    if (_rel == -1) _txt += " Resistiu!";
    if (_rel == 1) {
        _txt += " Fraqueza!";
        // Quem se defende não cai. Quem já está caído não dá outro turno extra,
        // senão daria para bater no mesmo alvo para sempre.
        if (!_alvo.defendendo && !_alvo.caido) {
            _alvo.caido = true;
            turno_extra = true;
            if (_alvo.vivo()) _txt += " " + _alvo.nome + " caiu!";
        }
    }
    return _txt;
};

aplicar_dano = function(_alvo, _dano, _cor = c_white) {
    _alvo.vida  = max(0, _alvo.vida - _dano);
    _alvo.flash = 14;
    if (global.config.numeros_dano) array_push(numeros, { x: _alvo.pos_x, y: _alvo.area[1] + 12, txt: string(_dano), cor: _cor, t: 45 });
};

curar = function(_alvo, _qtd) {
    var _antes = _alvo.vida;
    _alvo.vida = min(_alvo.stat("vida_max"), _alvo.vida + _qtd);
    var _real = _alvo.vida - _antes;
    if (global.config.numeros_dano) array_push(numeros, { x: _alvo.pos_x, y: _alvo.area[1] + 12, txt: "+" + string(_real), cor: make_color_rgb(120, 230, 120), t: 45 });
    return _real;
};

// Tipo da habilidade ("arma" = o mesmo da arma equipada)   // <<< NOVO
tipo_habilidade = function(_p) {
    var _t = _p.habilidade[$ "golpe"] ?? "arma";
    return (_t == "arma") ? _p.tipo_ataque() : _t;
};

// Tipo do golpe que está sendo mirado agora ("" = cura ou item)   // <<< NOVO
tipo_pendente = function() {
    if (acao_pendente == "atacar") return atual.tipo_ataque();
    if (acao_pendente == "habilidade" && atual.habilidade.tipo != "cura") return tipo_habilidade(atual);
    return "";
};

executar = function(_ator, _acao, _alvo, _item = "") {
    var _msg = "";
    switch (_acao) {
        case "atacar":
            _msg = _ator.nome + " ataca! "
                 + golpear(_ator, _alvo, _ator.stat("ataque"), _alvo.stat("defesa"), _ator.tipo_ataque());   // <<< NOVO
        break;

        case "habilidade":
            var _h = _ator.habilidade;
            _ator.recarga = _h.recarga + 1;
            if (_h.tipo == "cura") {
                var _q = curar(_alvo, round(_ator.stat("magia") * _h.poder + 6));
                _msg = _ator.nome + " usa " + _h.nome + ": " + _alvo.nome + " recupera " + string(_q) + ".";
            } else {
                var _magico = (_h.tipo == "magia");
                var _atk = (_magico ? _ator.stat("magia") : _ator.stat("ataque")) * _h.poder;
                var _def = _magico ? _alvo.stat("defesa") * 0.5 : _alvo.stat("defesa");
                _msg = _ator.nome + " usa " + _h.nome + "! "
                     + golpear(_ator, _alvo, _atk, _def, tipo_habilidade(_ator));   // <<< NOVO
            }
        break;

        case "item":
            inv_remover(_item);
            var _it = global.itens[$ _item];
            var _q2 = curar(_alvo, _it.cura);
            _msg = _ator.nome + " usa " + _it.nome + " em " + _alvo.nome + " (+" + string(_q2) + ").";
        break;

        case "defender":
            _ator.defendendo = true;
            _msg = _ator.nome + " se defende.";
        break;

        case "fugir":
            if (!cfg.pode_fugir) {
                _msg = "Não há como fugir desta luta!";
            } else {
                var _ag_g = 0, _ag_i = 0, _vg = vivos(grupo), _vi = vivos(inimigos);
                for (var i = 0; i < array_length(_vg); i++) _ag_g += _vg[i].stat("agilidade");
                for (var i = 0; i < array_length(_vi); i++) _ag_i += _vi[i].stat("agilidade");
                _ag_g /= max(1, array_length(_vg));
                _ag_i /= max(1, array_length(_vi));
                var _chance = clamp(0.5 + (_ag_g - _ag_i) * 0.05 + dificuldade().fuga, 0.1, 0.98);
                if (random(1) < _chance) {
                    mensagem  = "O grupo escapou!";
                    estado    = "fim";
                    resultado = "fuga";
                    return;
                }
                _msg = "Não conseguiram fugir!";
            }
        break;
    }
    if (_alvo != undefined && _alvo.vida <= 0 && _acao != "item") _msg += " " + _alvo.nome + " sai da luta!";   // <<< NOVO: "caiu" agora é a queda por fraqueza
    mensagem = _msg;
    estado   = "mensagem";
    timer    = turno_extra ? 85 : 60;   // <<< NOVO: um pouco mais de tempo para ler
};

turno_inimigo = function() {
    var _alvos = vivos(grupo);
    var _alvo  = _alvos[irandom(array_length(_alvos) - 1)];
    // às vezes mira em quem está mais fraco
    if (random(1) < 0.35) {
        for (var i = 0; i < array_length(_alvos); i++) if (_alvos[i].vida < _alvo.vida) _alvo = _alvos[i];
    }
    executar(atual, "atacar", _alvo);
};

vitoria = function() {
    var _xp = 0, _ouro = 0;
    for (var i = 0; i < array_length(inimigos); i++) {
        _xp   += inimigos[i].dados.xp;
        _ouro += inimigos[i].dados.ouro;
    }
    _xp   = round(_xp * dificuldade().recompensa);
    _ouro = round(_ouro * dificuldade().recompensa);
    global.ouro += _ouro;
    var _msg = "Vitória! +" + string(_xp) + " XP e +" + string(_ouro) + " de ouro.";
    for (var i = 0; i < array_length(grupo); i++) {
        var _p = grupo[i];
        if (_p.vivo() && _p.ganhar_xp(_xp)) _msg += "\n" + _p.nome + " subiu para o nível " + string(_p.nivel) + "!";
        if (!_p.vivo()) _p.vida = 1;   // caídos levantam com 1 de vida
    }
    if (cfg.flag_vitoria != "") flag_set(cfg.flag_vitoria);
    mensagem  = _msg;
    estado    = "fim";
    resultado = "vitoria";
};

derrota = function() {
    mensagem  = "O grupo foi derrotado...";
    estado    = "fim";
    resultado = "derrota";
};
