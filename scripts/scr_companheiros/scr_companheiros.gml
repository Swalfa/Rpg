// =====================================================================
//  scr_companheiros  —  companheiros, aprovação e laços (estilo Baldur's Gate)
//
//  Cada companheiro tem uma APROVAÇÃO de -100 a 100.
//  Nos diálogos, coloque numa opção:  aprovacao: { lyra: 5, bram: -3 }
//  Só conta para quem está no grupo, e aparece um aviso ("Lyra aprova").
//  Quanto maior a aprovação, mais conversas de laço abrem no acampamento.
// =====================================================================

#macro GRUPO_MAX 4   // herói + 3 companheiros

function dados_companheiros() {
    global.companheiros = {
        lyra: {
            nome: "Lyra", raca: "elfo",
            equip: ["manto_arcano", "cajado_carvalho"],
            dialogo_camp: "camp_lyra",
            habilidades: [["cura", 1], ["raio_luz", 3]],   // <<< NOVO: [id, nível em que aprende]
            gosta: "compaixão e conhecimento", nao_gosta: "crueldade e ganância"
        },
        bram: {
            nome: "Bram", raca: "anao",
            equip: ["cota_malha", "machado_guerra"],
            dialogo_camp: "camp_bram",
            habilidades: [["quebra_escudo", 1]],   // <<< NOVO: [id, nível em que aprende]
            gosta: "honra e coragem", nao_gosta: "covardia e subornos"
        },
        mira: {
            nome: "Mira", raca: "halfling",
            equip: ["capuz_couro", "tunica_linho", "adaga"],
            dialogo_camp: "camp_mira",
            habilidades: [["chuva_adagas", 1], ["assobio", 3]],   // <<< NOVO: [id, nível em que aprende]
            gosta: "esperteza e liberdade", nao_gosta: "obediência cega e sermões"
        }
    };
    global.lista_companheiros = ["lyra", "bram", "mira"];
}

// ---------- grupo ----------
function companheiro_no_grupo(_id) {
    for (var i = 0; i < array_length(global.grupo); i++) {
        if (global.grupo[i].comp == _id) return global.grupo[i];
    }
    return undefined;
}

function companheiro_criar(_id) {
    var _d = global.companheiros[$ _id];
    var _p = new Personagem(_d.nome, _d.raca);
    _p.comp = _id;
    for (var i = 0; i < array_length(_d.equip); i++) _p.equipar(_d.equip[i]);
    // começa no mesmo nível do herói
    var _alvo = global.grupo[0].nivel;
    while (_p.nivel < _alvo) _p.ganhar_xp(_p.xp_proximo() - _p.xp);
    _p.vida = _p.stat("vida_max");
    _p.vigor = _p.vigor_max();   // <<< NOVO
    return _p;
}

function companheiro_recrutar(_id) {
    if (companheiro_no_grupo(_id) != undefined) return false;
    if (array_length(global.grupo) >= GRUPO_MAX) {
        aviso_mostrar("O grupo já está cheio.", make_color_rgb(230, 110, 90));
        return false;
    }
    array_push(global.grupo, companheiro_criar(_id));
    flag_set("recrutado_" + _id);
    if (global.aprovacao[$ _id] == undefined) global.aprovacao[$ _id] = 0;
    aviso_mostrar(global.companheiros[$ _id].nome + " entrou para o grupo!", make_color_rgb(255, 220, 140));
    return true;
}

// ---------- aprovação ----------
function aprovacao(_id) { return global.aprovacao[$ _id] ?? 0; }

function aprovacao_mudar(_id, _valor) {
    if (companheiro_no_grupo(_id) == undefined || _valor == 0) return;
    var _antes = aprovacao(_id);
    global.aprovacao[$ _id] = clamp(_antes + _valor, -100, 100);
    var _nome = global.companheiros[$ _id].nome;
    var _forte = abs(_valor) >= 8;
    if (_valor > 0) aviso_mostrar(_nome + (_forte ? " aprova muito" : " aprova"), make_color_rgb(140, 210, 120));
    else            aviso_mostrar(_nome + (_forte ? " desaprova muito" : " desaprova"), make_color_rgb(230, 110, 90));

    // subiu de nível de laço?
    if (laco_indice(aprovacao(_id)) > laco_indice(_antes)) {
        aviso_mostrar("Laço com " + _nome + ": " + laco_nome(aprovacao(_id)), make_color_rgb(255, 160, 200));
    }
}

// Aplica o struct { lyra: 5, bram: -3 } de uma opção de diálogo
function aprovacao_aplicar(_mudancas) {
    var _ids = variable_struct_get_names(_mudancas);
    for (var i = 0; i < array_length(_ids); i++) aprovacao_mudar(_ids[i], _mudancas[$ _ids[i]]);
}

// ---------- níveis de laço ----------
function laco_niveis() {
    return [
        [-999, "Hostil",        make_color_rgb(220, 70, 60)],
        [ -25, "Desconfiado",   make_color_rgb(230, 140, 80)],
        [   0, "Neutro",        make_color_rgb(190, 190, 200)],
        [  20, "Amigo",         make_color_rgb(140, 210, 120)],
        [  45, "Próximo",       make_color_rgb(120, 190, 255)],
        [  70, "Laço profundo", make_color_rgb(255, 160, 200)]
    ];
}
function laco_indice(_valor) {
    var _n = laco_niveis(), _i = 0;
    for (var k = 0; k < array_length(_n); k++) if (_valor >= _n[k][0]) _i = k;
    return _i;
}
function laco_nome(_valor) { var _n = laco_niveis(); return _n[laco_indice(_valor)][1]; }
function laco_cor(_valor)  { var _n = laco_niveis(); return _n[laco_indice(_valor)][2]; }

// Recompensa de laço: bônus permanente de status
function laco_recompensa(_id, _stat, _valor) {
    var _p = companheiro_no_grupo(_id);
    if (_p == undefined) return;
    _p.base[$ _stat] += _valor;
    aviso_mostrar(_p.nome + ": +" + string(_valor) + " " + _stat + " (laço fortalecido)", make_color_rgb(255, 160, 200));
}

// ---------- acampamento ----------
function acampamento_ir() {
    if (!instance_exists(obj_player)) return;
    global.camp_retorno = { sala: room, x: obj_player.alvo_x, y: obj_player.alvo_y, dir: obj_player.dir };
    global.retorno      = { sala: asset_get_index("rm_acampamento"), x: 12 * TILE, y: 11 * TILE, dir: DIR.CIMA };
    global.estado       = ESTADO.EXPLORAR;
    room_goto(global.retorno.sala);
}

function acampamento_sair() {
    var _r = global.camp_retorno;
    if (_r == undefined) _r = { sala: asset_get_index("rm_vila"), x: 3 * TILE, y: 9 * TILE, dir: DIR.BAIXO };
    global.retorno = _r;
    global.estado  = ESTADO.EXPLORAR;
    room_goto(_r.sala);
}

function no_acampamento() { return room_get_name(room) == "rm_acampamento"; }

function grupo_descansar() {
    for (var i = 0; i < array_length(global.grupo); i++) {
        var _p = global.grupo[i];
        _p.vida = _p.stat("vida_max");
        _p.vigor = _p.vigor_max();   // <<< NOVO
    }
    // dormir leva até a manhã seguinte
    if (global.hora >= 7) global.dia++;
    global.hora = 7;
    aviso_mostrar("O grupo descansou e recuperou toda a vida e o Vigor.", make_color_rgb(140, 210, 120));
}
