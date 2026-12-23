// =====================================================================
//  scr_save  —  salvar e carregar o jogo (arquivo JSON)
// =====================================================================

#macro ARQUIVO_SAVE "save1.json"

function save_existe() {
    return file_exists(ARQUIVO_SAVE);
}

function salvar_jogo() {
    if (!instance_exists(obj_player)) return false;

    var _grupo = [];
    for (var i = 0; i < array_length(global.grupo); i++) {
        var _p = global.grupo[i];
        var _eq = [];
        for (var s = 0; s < SLOT.TOTAL; s++) array_push(_eq, _p.equipado[s] ?? "");
        array_push(_grupo, {
            nome: _p.nome, raca: _p.raca, classe: _p.classe, comp: _p.comp,
            cor_cabelo: _p.cor_cabelo ?? -1, tom_pele: _p.tom_pele,
            base: _p.base, nivel: _p.nivel, xp: _p.xp, vida: _p.vida,
            equipado: _eq
        });
    }

    var _dados = {
        versao:      1,
        data:        date_datetime_string(date_current_datetime()),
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
        grupo:       _grupo
    };

    var _f = file_text_open_write(ARQUIVO_SAVE);
    if (_f == -1) return false;
    file_text_write_string(_f, json_stringify(_dados));
    file_text_close(_f);
    return true;
}

function ler_save() {
    if (!save_existe()) return undefined;
    var _f = file_text_open_read(ARQUIVO_SAVE);
    if (_f == -1) return undefined;
    var _txt = "";
    while (!file_text_eof(_f)) _txt += file_text_readln(_f);
    file_text_close(_f);
    try { return json_parse(_txt); }
    catch (_erro) { show_debug_message("Save corrompido: " + string(_erro)); return undefined; }
}

// Resumo para mostrar no menu principal
function save_resumo() {
    var _d = ler_save();
    if (_d == undefined) return "";
    var _cap = global.capitulos[clamp(_d.capitulo, 0, array_length(global.capitulos) - 1)];
    return "Cap. " + string(_d.capitulo + 1) + ": " + _cap.titulo + "  -  " + tempo_texto(_d.tempo_jogo) + "  -  " + _d.data;
}

// Carrega e prepara tudo. Depois é só ir para global.retorno.sala
function carregar_jogo() {
    var _d = ler_save();
    if (_d == undefined) return false;

    global.dificuldade    = _d.dificuldade;
    global.flags          = _d.flags;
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

    global.grupo = [];
    for (var i = 0; i < array_length(_d.grupo); i++) {
        var _g = _d.grupo[i];
        var _p = new Personagem(_g.nome, _g.raca);
        _p.classe     = _g.classe;
        _p.comp       = _g[$ "comp"] ?? "";
        // saves antigos (antes dos companheiros): descobre pelo nome
        if (_p.comp == "" && i > 0) {
            var _id = string_lower(_g.nome);
            if (variable_struct_exists(global.companheiros, _id)) { _p.comp = _id; flag_set("recrutado_" + _id); }
        }
        _p.cor_cabelo = (_g.cor_cabelo == -1) ? undefined : _g.cor_cabelo;
        _p.tom_pele   = _g.tom_pele;
        _p.base       = _g.base;
        _p.nivel      = _g.nivel;
        _p.xp         = _g.xp;
        for (var s = 0; s < SLOT.TOTAL; s++) {
            _p.equipado[s] = (_g.equipado[s] == "") ? undefined : _g.equipado[s];
        }
        _p.vida = min(_g.vida, _p.stat("vida_max"));
        array_push(global.grupo, _p);
    }

    var _sala = asset_get_index(_d.sala);
    if (_sala == -1) _sala = asset_get_index("rm_vila");
    global.retorno = { sala: _sala, x: _d.x, y: _d.y, dir: _d.dir };
    return true;
}
