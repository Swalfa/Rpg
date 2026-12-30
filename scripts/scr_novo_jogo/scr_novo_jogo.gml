// =====================================================================
//  scr_novo_jogo  —  classes, dificuldades e início de uma nova aventura
// =====================================================================

// Classe = kit inicial de equipamentos (muda só os status)
function dados_classes() {
    global.classes = {
        guerreiro: {
            roupa: "armadura", cor_roupa: make_color_rgb(176, 60, 52),   // <<< NOVO
            nome: "Guerreiro", desc: "Linha de frente. Aguenta pancada e bate forte.",
            equip: ["cota_malha", "espada_ferro", "escudo_madeira"],
            habilidades: [["corte_giratorio", 1], ["provocar", 3]]   // <<< NOVO: [id, nível em que aprende]
        },
        mago: {
            roupa: "manto", cor_roupa: make_color_rgb(78, 92, 190),   // <<< NOVO
            nome: "Mago", desc: "Frágil, mas suas magias ignoram armaduras.",
            equip: ["manto_arcano", "cajado_carvalho", "amuleto_lua"],
            habilidades: [["bola_fogo", 1], ["lanca_gelo", 3]]   // <<< NOVO: [id, nível em que aprende]
        },
        ladino: {
            roupa: "casaco", cor_roupa: make_color_rgb(92, 76, 104),   // <<< NOVO
            nome: "Ladino", desc: "Rápido e furtivo. Age antes de quase todos.",
            equip: ["capuz_couro", "tunica_linho", "adaga"],
            habilidades: [["golpe_duplo", 1], ["lamina_envenenada", 3]]   // <<< NOVO: [id, nível em que aprende]
        }
    };
    global.lista_classes = ["guerreiro", "mago", "ladino"];
}

function dados_dificuldades() {
    global.dificuldades = [
        {
            nome: "Fácil", desc: "Para curtir a história e explorar sem pressa.",
            vida_inimigo: 0.75, dano_inimigo: 0.7, recompensa: 1.25, fuga: 0.25
        },
        {
            nome: "Normal", desc: "A experiência pensada para o jogo.",
            vida_inimigo: 1.0, dano_inimigo: 1.0, recompensa: 1.0, fuga: 0
        },
        {
            nome: "Difícil", desc: "Cada luta é perigosa. Planeje bem cada turno.",
            vida_inimigo: 1.35, dano_inimigo: 1.3, recompensa: 1.0, fuga: -0.15
        }
    ];
    global.dificuldade = 1;
}

function dificuldade() {
    return global.dificuldades[global.dificuldade];
}

// Começa uma aventura nova do zero
function novo_jogo(_nome, _raca, _classe, _cor_cabelo, _tom_pele, _dificuldade, _visual = {}) {   // <<< NOVO: _visual
    global.dificuldade    = _dificuldade;
    global.flags          = {};
    global.viagem         = undefined;   // <<< NOVO
    global.ouro           = 15;
    global.inventario     = [];
    global.retorno        = undefined;
	    global.slot_atual     = -1;    // escolhe o slot na primeira vez que salvar
    global.combate        = undefined;
    global.estado         = ESTADO.EXPLORAR;
    global.bloqueio_input = 5;
    global.capitulo       = 0;
    global.tempo_jogo     = 0;     // segundos
    global.reputacao      = 0;     // -100 (odiado) a 100 (herói)
    global.hora           = 8;     // 0 a 24 (começa de manhã)
    global.dia            = 1;
    global.aprovacao      = {};    // aprovação de cada companheiro
    global.camp_retorno   = undefined;

    // ---------- herói criado pelo jogador ----------
    var _heroi = new Personagem((_nome == "") ? "Herói" : _nome, _raca);
    _heroi.classe     = _classe;
    _heroi.cor_cabelo = _cor_cabelo;
    _heroi.tom_pele   = _tom_pele;
    var _campos = variable_struct_get_names(_visual);   // <<< NOVO: o que foi escolhido na tela de aparência
    for (var i = 0; i < array_length(_campos); i++) _heroi[$ _campos[i]] = _visual[$ _campos[i]];
    var _kit = global.classes[$ _classe].equip;
    for (var i = 0; i < array_length(_kit); i++) _heroi.equipar(_kit[i]);
    _heroi.vigor = _heroi.vigor_max();   // <<< NOVO

    global.grupo = [_heroi];
    global.reserva = [];   // <<< NOVO: companheiros que esperam no acampamento

    // ---------- companheiro inicial (complementa a classe do herói) ----------
    // A outra (Lyra ou Mira) pode ser recrutada na vila.
    var _inicial = (_classe == "mago") ? "mira" : "lyra";   // <<< NOVO: era o Bram, que virou ferreiro
    array_push(global.grupo, companheiro_criar(_inicial));
    flag_set("recrutado_" + _inicial);
    global.aprovacao[$ _inicial] = 10;   // já viajam juntos há alguns dias

    // ---------- mochila inicial ----------
    inv_adicionar("pocao_vida", 3);
    inv_adicionar("erva_curativa", 2);
    inv_adicionar("elmo_ferro");
    inv_adicionar("escudo_madeira");
    inv_adicionar("tunica_linho");
}
