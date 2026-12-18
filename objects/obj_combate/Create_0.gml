/// obj_combate — Create
// Combate por turnos. A ordem é pela Agilidade. Nada de dados na tela:
// o dano é calculado pelos status, com uma variação pequena e invisível.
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
    _e.pos_x = 130 + (i mod 2) * 70;
    _e.pos_y = 115 + i * 42;
    array_push(inimigos, _e);
}

// posições do grupo (lado direito)
for (var i = 0; i < array_length(grupo); i++) {
    var _p = grupo[i];
    _p.pos_x = 490 + (i mod 2) * 50;
    _p.pos_y = 120 + i * 45;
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

// ---------- áreas clicáveis (as mesmas posições usadas no Draw GUI) ----------
comando_rect = function(_i) { return [12, 268 + _i * 16, 136, 284 + _i * 16]; };
item_rect    = function(_i) { return [152, 268 + _i * 16, 376, 284 + _i * 16]; };
status_rect  = function(_i) { return [392, 268 + _i * 20, 628, 286 + _i * 20]; };

// Devolve o combatente da lista que está embaixo do mouse (ou undefined)
combatente_no_mouse = function(_lista) {
    var _mx = mouse_gui_x(), _my = mouse_gui_y();
    var _melhor = undefined, _dist = 9999;
    for (var i = 0; i < array_length(_lista); i++) {
        var _c = _lista[i];
        if (_mx >= _c.pos_x - 34 && _mx <= _c.pos_x + 32 && _my >= _c.pos_y - 66 && _my <= _c.pos_y + 6) {
            var _d = point_distance(_mx, _my, _c.pos_x, _c.pos_y - 30);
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

    while (true) {
        if (indice >= array_length(ordem)) comecar_rodada();
        atual = ordem[indice];
        indice++;
        if (atual.vivo()) break;
    }
    atual.defendendo = false;
    if (atual.recarga > 0) atual.recarga--;

    if (atual.lado == "grupo") {
        estado   = "menu";
        menu_sel = 0;
        mensagem = "Vez de " + atual.nome + ".";
    } else {
        estado   = "pensando";
        timer    = 25;
        mensagem = atual.nome + " se prepara...";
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

calcular_dano = function(_atk, _def, _alvo) {
    var _d = max(1, _atk - _def * 0.5) * random_range(0.9, 1.1);
    if (atual != undefined && atual.lado == "inimigo") _d *= dificuldade().dano_inimigo;
    if (_alvo.defendendo) _d *= 0.5;
    return max(1, round(_d));
};

aplicar_dano = function(_alvo, _dano) {
    _alvo.vida  = max(0, _alvo.vida - _dano);
    _alvo.flash = 14;
    if (global.config.numeros_dano) array_push(numeros, { x: _alvo.pos_x, y: _alvo.pos_y - 70, txt: string(_dano), cor: c_white, t: 45 });
};

curar = function(_alvo, _qtd) {
    var _antes = _alvo.vida;
    _alvo.vida = min(_alvo.stat("vida_max"), _alvo.vida + _qtd);
    var _real = _alvo.vida - _antes;
    if (global.config.numeros_dano) array_push(numeros, { x: _alvo.pos_x, y: _alvo.pos_y - 70, txt: "+" + string(_real), cor: make_color_rgb(120, 230, 120), t: 45 });
    return _real;
};

executar = function(_ator, _acao, _alvo, _item = "") {
    var _msg = "";
    switch (_acao) {
        case "atacar":
            var _d = calcular_dano(_ator.stat("ataque"), _alvo.stat("defesa"), _alvo);
            aplicar_dano(_alvo, _d);
            _msg = _ator.nome + " ataca " + _alvo.nome + ": " + string(_d) + " de dano.";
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
                var _d2  = calcular_dano(_atk, _def, _alvo);
                aplicar_dano(_alvo, _d2);
                _msg = _ator.nome + " usa " + _h.nome + "! " + string(_d2) + " de dano em " + _alvo.nome + ".";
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
    if (_alvo != undefined && _alvo.vida <= 0 && _acao != "item") _msg += " " + _alvo.nome + " caiu!";
    mensagem = _msg;
    estado   = "mensagem";
    timer    = 55;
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
