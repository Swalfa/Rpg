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
    _p.provocando = 0;   // <<< NOVO
    _p.veneno = 0;       // <<< NOVO
    _p.quebra = 0;       // <<< NOVO
    _p.defendendo = false;
    _p.flash = 0;
}

estado    = "inicio";     // inicio | menu | alvo | item | habilidade | pensando | mensagem | fim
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
hab_lista      = [];      // <<< NOVO: habilidades de quem está jogando
hab_sel        = 0;       // <<< NOVO
hab_escolhida  = "";      // <<< NOVO: id da habilidade que está sendo mirada
turno_extra    = false;   // <<< NOVO: quem agiu acertou uma fraqueza e joga de novo

// <<< NOVO: ATAQUE EM CONJUNTO (todos os inimigos caídos)
conjunto_opcoes = ["Ataque em Conjunto!", "Continuar sozinho"];
conjunto_sel    = 0;
conjunto_t      = 0;      // frame da animação
conjunto_quem   = [];     // quem participa
tremor          = 0;      // frames com a tela tremendo
CONJUNTO_GOLPE  = 58;     // frame em que o dano acontece
CONJUNTO_FIM    = 84;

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
        // <<< NOVO: esse golpe derrubou o último que estava de pé? O grupo pode atacar junto.
        if (atual.lado == "grupo" && conjunto_pode()) {
            estado       = "conjunto";
            conjunto_sel = 0;
            mensagem     = "Todos os inimigos caíram! É a chance do grupo!";
            return;
        }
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
    if (atual.quebra > 0)     atual.quebra--;                                   // <<< NOVO
    if (atual.provocando > 0) atual.provocando--;                               // <<< NOVO
    if (atual.lado == "grupo") atual.vigor = min(atual.vigor_max(), atual.vigor + VIGOR_POR_TURNO);   // <<< NOVO

    // <<< NOVO: o veneno age no começo da vez e pode tirar a pessoa da luta
    var _antes = "";
    if (atual.veneno > 0) {
        atual.veneno--;
        var _dv = max(1, round(atual.stat("vida_max") * VENENO_DANO));
        aplicar_dano(atual, _dv, make_color_rgb(150, 220, 90));
        if (!atual.vivo()) {
            mensagem = atual.nome + " não resiste ao veneno!";
            estado   = "mensagem";
            timer    = 60;
            return;
        }
        _antes = "Veneno: -" + string(_dv) + ". ";
    }
    iniciar_vez(_antes);
};

// ---------- ATAQUE EM CONJUNTO ----------   // <<< NOVO
// Quem pode participar: está na luta e de pé
conjunto_participantes = function() {
    return array_filter(grupo, function(_p) { return _p.vivo() && !_p.caido; });
};

// Precisa de todos os inimigos caídos e de pelo menos duas pessoas
conjunto_pode = function() {
    var _v = vivos(inimigos);
    if (array_length(_v) == 0) return false;
    for (var i = 0; i < array_length(_v); i++) if (!_v[i].caido) return false;
    return array_length(conjunto_participantes()) >= 2;
};

conjunto_comecar = function() {
    conjunto_quem = conjunto_participantes();
    conjunto_t    = 0;
    estado        = "conjunto_anim";
    som_tocar("snd_conjunto");
};

// O golpe: a força de todos somada, em cada inimigo. Não tem tipo, então ignora fraqueza e resistência.
conjunto_golpe = function() {
    var _v = vivos(inimigos), _total = 0, _fora = 0;
    for (var i = 0; i < array_length(_v); i++) {
        var _soma = 0;
        for (var k = 0; k < array_length(conjunto_quem); k++) {
            var _p = conjunto_quem[k];
            var _forca = max(_p.stat("ataque"), _p.stat("magia"));     // cada um usa o que tem de melhor
            _soma += max(1, _forca - defesa_de(_v[i]) * 0.5) * CONJUNTO_PODER;
        }
        _soma = max(1, round(_soma * random_range(0.9, 1.1)));
        aplicar_dano(_v[i], _soma, make_color_rgb(255, 120, 90));
        _v[i].caido = false;                                           // quem sobrar se levanta
        _total += _soma;
        if (!_v[i].vivo()) _fora++;
    }
    tremor   = 22;
    mensagem = "Ataque em Conjunto! " + string(_total) + " de dano" + ((array_length(_v) > 1) ? " no total." : ".");
    if (_fora == array_length(_v)) mensagem += " Ninguém ficou de pé!";
    else if (_fora > 0)            mensagem += " " + string(_fora) + ((_fora == 1) ? " saiu da luta!" : " saíram da luta!");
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
    if (alvo_lado == "inimigo" || alvo_lado == "inimigos") return vivos(inimigos);   // <<< NOVO
    if (alvo_lado == "fora") {                                                       // <<< NOVO
        var _r = [];
        for (var i = 0; i < array_length(grupo); i++) if (!grupo[i].vivo() || grupo[i].caido) array_push(_r, grupo[i]);
        return _r;
    }
    return vivos(grupo);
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

// Defesa na hora do golpe: Quebra-Escudo corta pela metade   // <<< NOVO
defesa_de = function(_c) { return _c.stat("defesa") * ((_c.quebra > 0) ? 0.5 : 1); };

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
    if (!_alvo.vivo()) _txt += " " + _alvo.nome + " sai da luta!";   // <<< NOVO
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

// Tipo do golpe que está sendo mirado agora ("" = cura ou item)   // <<< NOVO
tipo_pendente = function() {
    if (acao_pendente == "atacar") return atual.tipo_ataque();
    if (acao_pendente == "habilidade") return habilidade_golpe(atual, global.habilidades[$ hab_escolhida]);   // <<< NOVO
    return "";
};

// Por que "atual" não pode usar a habilidade agora ("" = pode)   // <<< NOVO
habilidade_impedida = function(_h) {
    if (atual.vigor < _h.custo) return "Falta Vigor: precisa de " + string(_h.custo) + ".";
    if (_h.alvo == "fora") {
        for (var i = 0; i < array_length(grupo); i++) if (!grupo[i].vivo() || grupo[i].caido) return "";
        return "Ninguém precisa de ajuda agora.";
    }
    return "";
};

// Faz o efeito de uma habilidade e devolve o texto da luta   // <<< NOVO
usar_habilidade = function(_ator, _h, _alvo) {
    var _msg = _ator.nome + " usa " + _h.nome + "!";
    switch (_h.tipo) {
        case "cura":
            return _msg + " " + _alvo.nome + " recupera " + string(curar(_alvo, round(_ator.stat("magia") * _h.poder + 6))) + ".";

        case "provocar":
            _ator.provocando = 2;
            return _msg + " Os inimigos só olham para " + _ator.nome + ".";

        case "analisar":   // <<< NOVO: revela a primeira fraqueza ainda desconhecida
            for (var i = 0; i < array_length(global.lista_tipos_golpe); i++) {
                var _tg = global.lista_tipos_golpe[i];
                if (golpe_relacao(_alvo, _tg) != 1 || golpe_conhecido(_alvo, _tg)) continue;
                golpe_descobrir(_alvo, _tg);
                return _msg + " Fraqueza de " + _alvo.nome + ": " + golpe_nome(_tg) + "!";
            }
            return _msg + " Não há mais nenhuma fraqueza para descobrir.";

        case "levantar":
            _alvo.caido = false;
            if (!_alvo.vivo()) curar(_alvo, max(1, round(_alvo.stat("vida_max") * _h.poder)));
            return _msg + " " + _alvo.nome + " se levanta.";
    }

    // Golpes: "dano" usa Ataque; "magia" usa Magia e ignora metade da defesa
    var _magico = (_h.tipo == "magia");
    var _atk    = _ator.stat(_magico ? "magia" : "ataque") * _h.poder;
    var _tipo   = habilidade_golpe(_ator, _h);
    var _alvos  = (_h.alvo == "inimigos") ? vivos(inimigos) : [_alvo];
    var _vezes  = _h[$ "vezes"] ?? 1;

    for (var i = 0; i < array_length(_alvos); i++) {
        var _a = _alvos[i];
        // <<< NOVO: Ataque Furtivo. Confere antes do golpe, porque o próprio golpe pode derrubar.
        var _surpresa = _a.caido ? (_h[$ "furtivo"] ?? 1) : 1;
        if (_surpresa > 1) _msg += " Pego de surpresa!";
        for (var v = 0; v < _vezes; v++) {
            if (!_a.vivo()) break;                       // caiu no primeiro golpe
            _msg += " " + golpear(_ator, _a, _atk * _surpresa, defesa_de(_a) * (_magico ? 0.5 : 1), _tipo);
        }
        if (!_a.vivo()) continue;
        if (_h[$ "veneno"] != undefined) { _a.veneno = _h.veneno; _msg += " Envenenado!"; }
        if (_h[$ "quebra"] != undefined) { _a.quebra = _h.quebra; _msg += " Defesa quebrada!"; }
    }
    return _msg;
};

// "caído, veneno" para as dicas   // <<< NOVO
situacao_texto = function(_c) {
    var _t = [];
    if (_c.caido)          array_push(_t, "caído");
    if (_c.veneno > 0)     array_push(_t, "veneno");
    if (_c.quebra > 0)     array_push(_t, "defesa quebrada");
    if (_c.provocando > 0) array_push(_t, "provocando");
    if (_c.defendendo)     array_push(_t, "defesa");
    return (array_length(_t) == 0) ? "" : "  (" + string_join_ext(", ", _t) + ")";
};

executar = function(_ator, _acao, _alvo, _item = "") {
    var _msg = "";
    switch (_acao) {
        case "atacar":
            _msg = _ator.nome + " ataca! "
                 + golpear(_ator, _alvo, _ator.stat("ataque"), defesa_de(_alvo), _ator.tipo_ataque());   // <<< NOVO
            // <<< NOVO: inimigo venenoso (campo "veneno" em scr_dados_inimigos). Quem se defende não é envenenado.
            // Vale também para o grupo, quando a arma tem "veneno" (Presa Violeta).   // <<< NOVO
            if (_alvo.vivo() && !_alvo.defendendo) {
                var _ven = (_ator.lado == "inimigo") ? _ator.dados[$ "veneno"] : _ator.veneno_arma();
                if (_ven != undefined && random(1) < _ven.chance) {
                    _alvo.veneno = _ven.turnos;
                    _msg += " O veneno pegou em " + _alvo.nome + "!";
                }
            }
        break;

        case "habilidade":
            // _item traz o id da habilidade. _alvo é undefined quando ela pega todos.   // <<< NOVO
            var _h = global.habilidades[$ _item];
            _ator.vigor -= _h.custo;
            _msg = usar_habilidade(_ator, _h, _alvo);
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
    mensagem = _msg;
    estado   = "mensagem";
    timer    = max(60, string_length(_msg));
    if (turno_extra) timer += 25;   // <<< NOVO: um pouco mais de tempo para ler
};

turno_inimigo = function() {
    var _alvos = vivos(grupo);
    var _alvo  = _alvos[irandom(array_length(_alvos) - 1)];
    // às vezes mira em quem está mais fraco
    if (random(1) < 0.35) {
        for (var i = 0; i < array_length(_alvos); i++) if (_alvos[i].vida < _alvo.vida) _alvo = _alvos[i];
    }
    // quem está provocando atrai os golpes   // <<< NOVO
    for (var i = 0; i < array_length(_alvos); i++) if (_alvos[i].provocando > 0) _alvo = _alvos[i];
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
        var _sabia = array_length(_p.habilidades());   // <<< NOVO
        if (_p.vivo() && _p.ganhar_xp(_xp)) {
            _msg += "\n" + _p.nome + " subiu para o nível " + string(_p.nivel) + "!";
            var _sabe = _p.habilidades();              // <<< NOVO: avisa o que aprendeu
            for (var k = _sabia; k < array_length(_sabe); k++) _msg += " Aprendeu " + global.habilidades[$ _sabe[k]].nome + "!";
        }
        if (!_p.vivo()) _p.vida = 1;   // caídos levantam com 1 de vida
    }
    // <<< NOVO: quem ficou no acampamento também aprende, para não ficar para trás
    for (var i = 0; i < array_length(global.reserva); i++) global.reserva[i].ganhar_xp(_xp);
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
