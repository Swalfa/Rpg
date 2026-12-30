// =====================================================================
//  scr_save  —  slots de save (cada slot é um arquivo JSON)
//  Slot 0 = save1.json, slot 1 = save2.json ...  (o save1.json antigo vira o Slot 1)
// =====================================================================

#macro SAVE_SLOTS 4                 // quantos slots aparecem nos menus

global.slot_atual = -1;             // slot do jogo em andamento (-1 = ainda não salvou)

function save_arquivo(_slot) {
    return "save" + string(_slot + 1) + ".json";
}

// Sem argumento: existe algum save em qualquer slot?
function save_existe(_slot = -1) {
    if (_slot >= 0) return file_exists(save_arquivo(_slot));
    for (var i = 0; i < SAVE_SLOTS; i++) if (file_exists(save_arquivo(i))) return true;
    return false;
}

function apagar_save(_slot) {
    if (file_exists(save_arquivo(_slot))) file_delete(save_arquivo(_slot));
    if (global.slot_atual == _slot) global.slot_atual = -1;
}

// Nome amigável da sala para mostrar no slot
function nome_local(_sala_nome) {
    switch (_sala_nome) {
        case "rm_vila":         return "Vila";
        case "rm_acampamento":  return "Acampamento";
        case "rm_farmacia":     return "Farmácia";       // <<< NOVO
        case "rm_casa_vila":    return "Casa da Vila";   // <<< NOVO
    }
    return string_replace(_sala_nome, "rm_", "");
}

// Um personagem -> dados simples para o arquivo   // <<< NOVO (antes ficava dentro do salvar_jogo)
function personagem_para_save(_p) {
    var _eq = [];
    for (var s = 0; s < SLOT.TOTAL; s++) array_push(_eq, _p.equipado[s] ?? "");
    return {
        nome: _p.nome, raca: _p.raca, classe: _p.classe, comp: _p.comp,
        cor_cabelo: _p.cor_cabelo ?? -1, tom_pele: _p.tom_pele,
        visual: visual_para_save(_p),   // <<< NOVO: o resto da aparência (scr_aparencia)
        base: _p.base, nivel: _p.nivel, xp: _p.xp, vida: _p.vida, vigor: _p.vigor,
        equipado: _eq
    };
}

// Aparência -> dados simples. undefined não existe no arquivo, então vira -1   // <<< NOVO
function visual_para_save(_p) {
    var _d = {};
    for (var i = 0; i < array_length(global.visual_campos); i++) {
        var _c = global.visual_campos[i];
        if (_c != "tom_pele" && _c != "cor_cabelo") _d[$ _c] = _p[$ _c] ?? -1;   // esses dois já ficam fora
    }
    return _d;
}

// Aparência guardada no save (saves antigos não têm tudo: ficam no padrão)   // <<< NOVO
function aparencia_do_save(_p, _g) {
    _p.classe     = _g.classe;
    _p.cor_cabelo = (_g.cor_cabelo == -1) ? undefined : _g.cor_cabelo;
    _p.tom_pele   = _g.tom_pele;
    var _d = _g[$ "visual"] ?? {};
    for (var i = 0; i < array_length(global.visual_campos); i++) {
        var _v = _d[$ global.visual_campos[i]];
        if (_v == undefined) continue;                       // save de antes desta opção
        if (is_string(_v) || _v != -1) _p[$ global.visual_campos[i]] = _v;
    }
}

// Dados do arquivo -> um personagem de verdade   // <<< NOVO (antes ficava dentro do carregar_jogo)
function personagem_do_save(_g, _heroi) {
    var _p = new Personagem(_g.nome, _g.raca);
    aparencia_do_save(_p, _g);   // <<< NOVO
    _p.comp       = _g[$ "comp"] ?? "";
    // saves antigos (antes dos companheiros): descobre pelo nome
    if (_p.comp == "" && !_heroi) {
        var _id = string_lower(_g.nome);
        if (variable_struct_exists(global.companheiros, _id)) { _p.comp = _id; flag_set("recrutado_" + _id); }
    }
    _p.base       = _g.base;
    _p.nivel      = _g.nivel;
    _p.xp         = _g.xp;
    for (var s = 0; s < SLOT.TOTAL; s++) {
        _p.equipado[s] = (_g.equipado[s] == "") ? undefined : _g.equipado[s];
    }
    _p.vida = min(_g.vida, _p.stat("vida_max"));
    _p.vigor = min(_g[$ "vigor"] ?? 9999, _p.vigor_max());   // <<< NOVO: saves antigos começam com Vigor cheio
    return _p;
}

function salvar_jogo(_slot = global.slot_atual) {
    if (_slot < 0) _slot = 0;
    if (!instance_exists(obj_player)) return false;

    var _grupo = [], _reserva = [];                                                                               // <<< NOVO
    for (var i = 0; i < array_length(global.grupo); i++)   array_push(_grupo,   personagem_para_save(global.grupo[i]));     // <<< NOVO
    for (var i = 0; i < array_length(global.reserva); i++) array_push(_reserva, personagem_para_save(global.reserva[i]));   // <<< NOVO

    var _dados = {
        versao:      1,
        data:        date_datetime_string(date_current_datetime()),
        momento:     date_current_datetime(),   // número: serve para achar o save mais recente
        sala:        room_get_name(room),
        x:           obj_player.alvo_x,
        y:           obj_player.alvo_y,
        dir:         obj_player.dir,
        ouro:        global.ouro,
        flags:       global.flags,
        inventario:  global.inventario,
        dificuldade: global.dificuldade,
        capitulo:    global.capitulo,
        tempo_jogo:  global.tempo_jogo,
        reputacao:   global.reputacao,
        hora:        global.hora,
        dia:         global.dia,
        aprovacao:   global.aprovacao,
        camp_retorno: (global.camp_retorno == undefined) ? undefined
                      : { sala: room_get_name(global.camp_retorno.sala), x: global.camp_retorno.x,
                          y: global.camp_retorno.y, dir: global.camp_retorno.dir },
        grupo:       _grupo,
        reserva:     _reserva   // <<< NOVO
    };

    var _f = file_text_open_write(save_arquivo(_slot));
    if (_f == -1) return false;
    file_text_write_string(_f, json_stringify(_dados));
    file_text_close(_f);
    global.slot_atual = _slot;
    return true;
}

function ler_save(_slot) {
    if (_slot < 0 || !save_existe(_slot)) return undefined;
    var _f = file_text_open_read(save_arquivo(_slot));
    if (_f == -1) return undefined;
    var _txt = "";
    while (!file_text_eof(_f)) _txt += file_text_readln(_f);
    file_text_close(_f);
    try { return json_parse(_txt); }
    catch (_erro) { show_debug_message("Save corrompido no slot " + string(_slot + 1) + ": " + string(_erro)); return undefined; }
}

// Slot salvo por último (para o "Continuar"). -1 se não houver nenhum.
function save_mais_recente() {
    var _melhor = -1, _momento = -1;
    for (var i = 0; i < SAVE_SLOTS; i++) {
        var _d = ler_save(i);
        if (_d == undefined) continue;
        var _m = _d[$ "momento"] ?? 0;          // saves antigos não têm "momento"
        if (_m > _momento) { _momento = _m; _melhor = i; }
    }
    return _melhor;
}

// Tudo que a tela de slots precisa mostrar (undefined = slot vazio/corrompido)
function save_info(_slot) {
    var _d = ler_save(_slot);
    if (_d == undefined) return undefined;
    var _cap = global.capitulos[clamp(_d.capitulo, 0, array_length(global.capitulos) - 1)];
    var _h   = _d.grupo[0];

    // o grupo inteiro, para aparecer na faixa do slot   // <<< NOVO
    var _grupo = [];
    for (var i = 0; i < array_length(_d.grupo); i++) {
        if (i > 0 && !variable_struct_exists(global.companheiros, _d.grupo[i][$ "comp"] ?? "")) continue;   // <<< NOVO: não é mais companheiro
        var _p = new Personagem(_d.grupo[i].nome, _d.grupo[i].raca);
        _p.comp = _d.grupo[i][$ "comp"] ?? "";
        aparencia_do_save(_p, _d.grupo[i]);   // <<< NOVO: a faixa mostra o herói com a aparência dele
        array_push(_grupo, _p);
    }

    return {
        sala:       _d.sala,                                  // <<< NOVO
        hora:       _d[$ "hora"] ?? 8,                        // <<< NOVO
        progresso:  historia_progresso(_d.flags),             // <<< NOVO
        nome:       _h.nome,
        descricao:  global.racas[$ _h.raca].nome + " " + global.classes[$ _h.classe].nome + "  -  Nv. " + string(_h.nivel),
        capitulo:   "Cap. " + string(_d.capitulo + 1) + ": " + _cap.titulo,
        local:      global.nomes_salas[$ _d.sala] ?? nome_local(_d.sala),
        tempo:      tempo_texto(_d.tempo_jogo),
        data:       data_curta(_d),
        dificuldade: global.dificuldades[clamp(_d.dificuldade, 0, array_length(global.dificuldades) - 1)].nome,
        grupo:      _grupo   // <<< NOVO
    };
}

// "22/12/2026 10:22" (saves antigos usam o texto que foi gravado)
function data_curta(_d) {
    var _m = _d[$ "momento"];
    if (_m == undefined) return _d.data;
    var _dd = function(_n) { return (_n < 10 ? "0" : "") + string(_n); };
    return _dd(date_get_day(_m)) + "/" + _dd(date_get_month(_m)) + "/" + string(date_get_year(_m))
         + " " + _dd(date_get_hour(_m)) + ":" + _dd(date_get_minute(_m));
}

// Resumo em uma linha (menu principal / pausa)
function save_resumo(_slot = save_mais_recente()) {
    var _i = save_info(_slot);
    if (_i == undefined) return "";
    return "Slot " + string(_slot + 1) + "  -  " + _i.nome + "  -  " + _i.capitulo + "  -  " + _i.tempo;
}

function carregar_jogo(_slot) {
    var _d = ler_save(_slot);
    if (_d == undefined) return false;

    global.dificuldade    = _d.dificuldade;
    global.flags          = _d.flags;
    global.viagem         = undefined;   // <<< NOVO: quem estava viajando já chegou
    global.ouro           = _d.ouro;
    global.inventario     = _d.inventario;
    global.capitulo       = _d.capitulo;
    global.tempo_jogo     = _d.tempo_jogo;
    global.reputacao      = _d[$ "reputacao"] ?? 0;
    global.hora           = _d[$ "hora"] ?? 8;
    global.dia            = _d[$ "dia"] ?? 1;
    global.aprovacao      = _d[$ "aprovacao"] ?? {};
    global.camp_retorno   = undefined;
    var _cr = _d[$ "camp_retorno"];
    if (is_struct(_cr)) global.camp_retorno = { sala: asset_get_index(_cr.sala), x: _cr.x, y: _cr.y, dir: _cr.dir };
    global.combate        = undefined;
    global.estado         = ESTADO.EXPLORAR;
    global.bloqueio_input = 5;

    global.grupo   = [];
    global.reserva = [];                          // <<< NOVO
    for (var i = 0; i < array_length(_d.grupo); i++) array_push(global.grupo, personagem_do_save(_d.grupo[i], i == 0));   // <<< NOVO
    var _res = _d[$ "reserva"] ?? [];             // <<< NOVO: saves antigos não têm reserva
    for (var i = 0; i < array_length(_res); i++)  array_push(global.reserva, personagem_do_save(_res[i], false));
    companheiros_conferir();                      // <<< NOVO: tira quem não é mais companheiro
    // <<< NOVO: a chave_ferro saiu do chão e foi para o baú do leste da rm_vila. Num save em que esse baú
    // já estava aberto e a chave não tinha sido pega, ela vai direto para a mochila.
    if (flag("bau_rm_vila_37_13") && !flag("item_rm_vila_38_1") && !flag("bau_rm_vila2_33_17") && inv_contar("chave_ferro") == 0) {
        inv_adicionar("chave_ferro");
        flag_set("item_rm_vila_38_1");
    }

    var _sala = asset_get_index(_d.sala);
    if (_sala == -1) _sala = asset_get_index("rm_vila");
    global.retorno = { sala: _sala, x: _d.x, y: _d.y, dir: _d.dir };
    global.slot_atual = _slot;          // salvar de novo grava no mesmo slot
    return true;
}
