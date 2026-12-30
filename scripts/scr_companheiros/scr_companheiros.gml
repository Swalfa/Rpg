// =====================================================================
//  scr_companheiros  —  companheiros, aprovação e laços (estilo Baldur's Gate)
//
//  Cada companheiro tem uma APROVAÇÃO de -100 a 100.
//  Nos diálogos, coloque numa opção:  aprovacao: { lyra: 5, mira: -3 }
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
        mira: {
            nome: "Mira", raca: "halfling",
            equip: ["capuz_couro", "tunica_linho", "adaga"],
            dialogo_camp: "camp_mira",
            habilidades: [["chuva_adagas", 1], ["assobio", 3]],   // <<< NOVO: [id, nível em que aprende]
            gosta: "esperteza e liberdade", nao_gosta: "obediência cega e sermões"
        },
        kimi: {   // <<< NOVO: por enquanto só entra pelo modo debug (Ctrl+K). Vai morar na segunda vila.
            nome: "Kimi", raca: "humano",
            equip: ["presa_violeta"],
            dialogo_camp: "camp_kimi",
            habilidades: [["ataque_furtivo", 1], ["veneno_violeta", 3], ["ler_adversario", 5]],
            gosta: "companheirismo e piadas", nao_gosta: "solidão e abandono"
        },
        dagna: {   // <<< NOVO: convidada. Só vem na missão da mina, por isso não está na lista_companheiros.
            nome: "Dagna", raca: "anao",
            segue: true,          // <<< NOVO: anda atrás do herói (scr_seguidores)
            equip: ["cota_malha", "picareta"],
            dialogo_camp: "camp_dagna",
            habilidades: [["quebra_escudo", 1]],
            gosta: "pedras raras e coragem", nao_gosta: "pressa"
        }
    };
    global.lista_companheiros = ["lyra", "mira", "kimi"];   // <<< NOVO
    troca_montar();   // <<< NOVO: opções da fogueira
}

// ---------- grupo ----------
function companheiro_no_grupo(_id) {
    for (var i = 0; i < array_length(global.grupo); i++) {
        if (global.grupo[i].comp == _id) return global.grupo[i];
    }
    return undefined;
}

// ---------- reserva: companheiros que esperam no acampamento ----------   // <<< NOVO
// global.grupo   = quem viaja e luta (o herói é sempre o primeiro)
// global.reserva = quem já foi recrutado, mas ficou no acampamento

// Procura no grupo e na reserva
function companheiro_buscar(_id) {
    var _p = companheiro_no_grupo(_id);
    if (_p != undefined) return _p;
    for (var i = 0; i < array_length(global.reserva); i++) if (global.reserva[i].comp == _id) return global.reserva[i];
    return undefined;
}

// Tira do grupo quem deixou de ser companheiro (ex.: o Bram, que virou ferreiro) ao abrir um save antigo.   // <<< NOVO
// O que a pessoa usava volta para a mochila, para ninguém perder equipamento.
function companheiros_conferir() {
    var _listas = [global.grupo, global.reserva];
    for (var l = 0; l < 2; l++) {
        var _lista = _listas[l];
        for (var i = array_length(_lista) - 1; i >= ((l == 0) ? 1 : 0); i--) {      // o primeiro do grupo é o herói
            var _p = _lista[i];
            if (variable_struct_exists(global.companheiros, _p.comp)) continue;
            for (var s = 0; s < SLOT.TOTAL; s++) if (_p.equipado[s] != undefined) inv_adicionar(_p.equipado[s]);
            array_delete(_lista, i, 1);
            aviso_mostrar(_p.nome + " saiu do grupo. O equipamento está na mochila.", make_color_rgb(255, 220, 140));
        }
    }
}

function grupo_todos() { return array_concat(global.grupo, global.reserva); }

// Troca a pessoa de lista. Devolve false se o grupo já está cheio.
function grupo_alternar(_id) {
    var _p = companheiro_buscar(_id);
    if (_p == undefined) return false;
    var _i = array_get_index(global.grupo, _p);
    if (_i != -1) {
        array_delete(global.grupo, _i, 1);
        array_push(global.reserva, _p);
    } else {
        if (array_length(global.grupo) >= GRUPO_MAX) return false;
        array_delete(global.reserva, array_get_index(global.reserva, _p), 1);
        array_push(global.grupo, _p);
    }
    with (obj_camp) sentar();      // cada um vai para o seu lugar
    return true;
}

// Cria o nó "grupo" no diálogo da fogueira, com uma linha para cada companheiro.
// Um companheiro novo na lista aparece aqui sozinho.
function troca_montar() {
    global.troca_cheia = false;
    var _ops = [];
    for (var i = 0; i < array_length(global.lista_companheiros); i++) {
        // method() guarda o id dentro da função; sem isso todas usariam o último da lista
        var _dono = { quem: global.lista_companheiros[i] };
        array_push(_ops, {
            texto: method(_dono, function() {
                return ((companheiro_no_grupo(quem) != undefined) ? "[X] " : "[   ] ") + global.companheiros[$ quem].nome;
            }),
            se:   method(_dono, function() { return companheiro_buscar(quem) != undefined; }),
            acao: method(_dono, function() { global.troca_cheia = !grupo_alternar(quem); }),
            ir: "grupo"
        });
    }
    array_push(_ops, { texto: "Pronto.", ir: "fim" });
    global.dialogos.fogueira.grupo = {
        quem: "narrador",
        fala: function() {
            if (global.troca_cheia) {
                global.troca_cheia = false;
                return "O grupo está cheio. Desmarque alguém antes.";
            }
            return "Quem vai com você? (" + string(array_length(global.grupo) - 1) + " de " + string(GRUPO_MAX - 1) + ") Os outros esperam aqui.";
        },
        opcoes: _ops
    };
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
    if (companheiro_buscar(_id) != undefined) return false;               // <<< NOVO
    var _cheio = (array_length(global.grupo) >= GRUPO_MAX);                // <<< NOVO: sem vaga, espera no acampamento
    array_push(_cheio ? global.reserva : global.grupo, companheiro_criar(_id));
    flag_set("recrutado_" + _id);
    if (global.aprovacao[$ _id] == undefined) global.aprovacao[$ _id] = 0;
    aviso_mostrar(global.companheiros[$ _id].nome + (_cheio ? " vai esperar no acampamento." : " entrou para o grupo!"), make_color_rgb(255, 220, 140));   // <<< NOVO
    with (obj_camp) sentar();   // <<< NOVO
    return true;
}

// ---------- aprovação ----------
function aprovacao(_id) { return global.aprovacao[$ _id] ?? 0; }

function aprovacao_mudar(_id, _valor) {
    // <<< NOVO: no acampamento, quem está na reserva também ouve a conversa
    var _presente = no_acampamento() ? companheiro_buscar(_id) : companheiro_no_grupo(_id);
    if (_presente == undefined || _valor == 0) return;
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

// Aplica o struct { lyra: 5, mira: -3 } de uma opção de diálogo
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
    var _p = companheiro_buscar(_id);   // <<< NOVO
    if (_p == undefined) return;
    _p.base[$ _stat] += _valor;
    aviso_mostrar(_p.nome + ": +" + string(_valor) + " " + _stat + " (laço fortalecido)", make_color_rgb(255, 160, 200));
}

// ---------- acampamento ----------
// Tile da fogueira na rm_acampamento. Mudou ela de lugar na sala? Mude aqui também.   // <<< NOVO
#macro CAMP_FOGO_X 17
#macro CAMP_FOGO_Y 12

function acampamento_ir() {
    if (!instance_exists(obj_player)) return;
    global.camp_retorno = { sala: room, x: obj_player.alvo_x, y: obj_player.alvo_y, dir: obj_player.dir };
    global.retorno      = { sala: asset_get_index("rm_acampamento"), x: 11 * TILE, y: 14 * TILE, dir: DIR.DIREITA };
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
    var _todos = grupo_todos();   // <<< NOVO: a reserva também descansa
    for (var i = 0; i < array_length(_todos); i++) {
        var _p = _todos[i];
        _p.vida = _p.stat("vida_max");
        _p.vigor = _p.vigor_max();   // <<< NOVO
    }
    // dormir leva até a manhã seguinte
    if (global.hora >= 7) global.dia++;
    global.hora = 7;
    aviso_mostrar("O grupo descansou e recuperou toda a vida e o Vigor.", make_color_rgb(140, 210, 120));
}
