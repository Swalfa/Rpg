/// obj_dialogo — Create
// Criado por dialogo_iniciar() já com: arvore (struct) e falante (instância do NPC ou noone)
global.estado = ESTADO.DIALOGO;

// "orador" = quem aparece no retrato e no nome. Pode mudar a cada nó (campo "quem").
orador_padrao = (falante != noone && instance_exists(falante))
    ? { nome: falante.nome, pers: (variable_instance_exists(falante, "sem_retrato") && falante.sem_retrato) ? undefined : falante.pers,
        retrato: falante.retrato }
    : { nome: "Narrador", pers: undefined, retrato: "" };
orador = orador_padrao;

resolver_orador = function(_quem) {
    switch (_quem) {
        case "narrador": return { nome: "Narrador", pers: undefined, retrato: "" };
        case "heroi":    return { nome: global.grupo[0].nome, pers: global.grupo[0], retrato: "" };
        case "grupo1":
           if (array_length(global.grupo) > 1) return { nome: global.grupo[1].nome, pers: global.grupo[1], retrato: "spr_retrato_" + global.grupo[1].comp };
            return orador_padrao;
    }
    var _c = companheiro_buscar(_quem);
    if (_c != undefined) return { nome: _c.nome, pers: _c, retrato: "spr_retrato_" + _c.comp };
    // <<< NOVO: não está no grupo, mas está na sala como NPC (ex.: a Dagna na forja)
    var _n = noone;
    with (obj_npc) if (pers.comp == _quem) _n = id;
    if (_n != noone) return { nome: _n.nome, pers: _n.pers, retrato: _n.retrato };
    return orador_padrao;
};

opcao_texto = function(_op) { return is_method(_op.texto) ? _op.texto() : _op.texto; };

// Aplica as consequências de uma escolha (reputação + emote, aprovação dos companheiros)
aplicar_escolha = function(_op) {
    if (variable_struct_exists(_op, "acao")) _op.acao();
    if (variable_struct_exists(_op, "reputacao")) reputacao_mudar(_op.reputacao);
    if (variable_struct_exists(_op, "aprovacao")) {
        aprovacao_aplicar(is_method(_op.aprovacao) ? _op.aprovacao() : _op.aprovacao);
    }
};

espera   = 2;        // ignora a tecla que abriu o diálogo
no       = undefined;
texto    = "";
chars    = 0;        // efeito máquina de escrever
opcoes   = [];
escolha  = 0;
combate_pendente = undefined;
abre     = 0;        // animação do balão: 0 = fechado, 1 = aberto   // <<< NOVO
fala_de  = "";       // quem falou por último: o balão só abre de novo quando muda a pessoa

encerrar = function() {
    instance_destroy();
    // NPC que deve sumir depois da conversa (ex.: bandido subornado)
    seguidores_atualizar();   // <<< NOVO: alguém entrou no grupo nesta conversa? Já sai andando atrás do herói
    if (falante != noone && instance_exists(falante) && variable_instance_exists(falante, "sumir_se_flag") && flag_alguma(falante.sumir_se_flag)) {
        instance_destroy(falante);
    }
    if (global.estado == ESTADO.DIALOGO) global.estado = ESTADO.EXPLORAR;
    global.bloqueio_input = 5;
    if (combate_pendente != undefined) {
        combate_iniciar(combate_pendente.inimigos, combate_pendente.flag, false);
    }
};

carregar_no = function(_nome) {
    if (_nome == "fim" || !variable_struct_exists(arvore, _nome)) { encerrar(); return; }

    no      = arvore[$ _nome];
    orador  = variable_struct_exists(no, "quem") ? resolver_orador(no.quem) : orador_padrao;
    texto   = is_method(no.fala) ? no.fala() : no.fala;
    chars   = 0;
    escolha = 0;
    opcoes  = [];

    if (variable_struct_exists(no, "opcoes")) {
        for (var i = 0; i < array_length(no.opcoes); i++) {
            var _op = no.opcoes[i];
            if (!variable_struct_exists(_op, "se") || _op.se()) array_push(opcoes, _op);
        }
    }
    if (variable_struct_exists(no, "acao")) no.acao();
    if (variable_struct_exists(no, "combate")) {
        combate_pendente = { inimigos: no.combate, flag: no[$ "flag_vitoria"] ?? "" };
    }
};

// Caixa das opções (usada pelo Draw e pelo mouse no Step, assim os dois batem)
layout_opcoes = function() {
    usar_fonte();
    var _n = array_length(opcoes), _w = 0;
    for (var i = 0; i < _n; i++) _w = max(_w, string_width(opcao_texto(opcoes[i])));
    var _x2 = 624, _x1 = _x2 - _w - 48;
    var _y2 = 236 - 24, _y1 = _y2 - _n * 22 - 14;
    return { x1: _x1, y1: _y1, x2: _x2, y2: _y2 };
};
opcao_y = function(_l, _i) { return _l.y1 + 8 + _i * 22; };   // topo do texto da opção i

carregar_no("inicio");
