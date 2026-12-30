/// obj_menu_principal — Create
global.estado = ESTADO.MENU;

// Telas: principal | slots | config | creditos | criar | nome | dificuldade   <<< NOVO
tela    = "principal";
sel     = 0;

// "Continuar" (save mais recente) e "Carregar jogo" só aparecem se existir algum save   <<< NOVO
resumo_save  = "";
slot_recente = -1;
slot_novo    = -1;              // slot vazio escolhido para a jornada nova (-1 = decide ao salvar)   <<< NOVO
slots_ui     = undefined;       // tela de slots (criada ao abrir "Carregar jogo")
montar_opcoes = function() {
    opcoes = ["Novo jogo", "Configurações", "Créditos", "Sair"];
    slot_recente = save_mais_recente();
    resumo_save  = save_resumo(slot_recente);
    if (resumo_save != "") {
        array_insert(opcoes, 0, "Continuar");
        array_insert(opcoes, 2, "Carregar jogo");
    }
    sel = clamp(sel, 0, array_length(opcoes) - 1);
};
montar_opcoes();
tempo   = 0;
fade    = 1;             // começa preto e clareia
saindo  = false;
destino = -1;            // sala para onde ir (-1 = fechar o jogo)
espera  = 0;             // frames ignorando teclas (ao trocar de tela)

// =====================================================================
//  CONFIGURAÇÕES (componente compartilhado com o menu de pausa)
// =====================================================================
cfg_ui = new ConfigUI(50, 56, GUI_W - 50, 352);

// =====================================================================
//  CRIAÇÃO DE PERSONAGEM
// =====================================================================
lista_racas  = ["humano", "elfo", "anao", "orc", "tiefling", "halfling"];
// <<< NOVO: a aparência inteira vem de uma tabela (visual_opcoes, no scr_aparencia)
visual_tab   = visual_opcoes();
visual_i     = array_create(array_length(visual_tab), 0);   // opção escolhida em cada linha
linha_visual = 0;
linhas_criar = ["Nome", "Raça", "Classe", "Mudar aparência", "Sortear aparência", "Continuar", "Voltar"];

criar = { nome: "", raca: 0, classe: 0 };
linha_criar = 0;
teclado_v   = undefined;   // teclado virtual (quando está jogando no controle)
dif_sel     = 1;
preview     = undefined;

atualizar_preview = function() {
    var _cl = global.lista_classes[criar.classe];
    preview = new Personagem((criar.nome == "") ? "Herói" : criar.nome, lista_racas[criar.raca]);
    preview.classe     = _cl;
    for (var i = 0; i < array_length(visual_tab); i++)                              // <<< NOVO
        preview[$ visual_tab[i].campo] = visual_tab[i].val[visual_i[i]];
    var _kit = global.classes[$ _cl].equip;
    for (var i = 0; i < array_length(_kit); i++) preview.equipar(_kit[i]);
};

comecar_aventura = function() {
    var _visual = {};                                                               // <<< NOVO
    for (var i = 0; i < array_length(visual_tab); i++) _visual[$ visual_tab[i].campo] = visual_tab[i].val[visual_i[i]];
    novo_jogo(criar.nome, lista_racas[criar.raca], global.lista_classes[criar.classe],
              preview.cor_cabelo, preview.tom_pele, dif_sel, _visual);
    global.slot_atual = slot_novo;   // <<< NOVO: o jogo já nasce ligado ao slot escolhido
    saindo  = true;
    destino = asset_get_index("rm_vila");
};

// =====================================================================
//  CRÉDITOS  ("#" = título de seção, "" = espaço)
// =====================================================================
creditos = [
    "#" + NOME_JOGO,
    SUBTITULO_JOGO,
    "",
    "#Criação",
    "PEDRO ALUÍSIO FALEIRO RODRIGUES",
    "ARTHUR TERRA DE CAMPOS",
    "SÁVIO FURLAN PESSOA RAGONEZI",
    "",
    "#Programação",
    "PEDRO ALUÍSIO FALEIRO RODRIGUES",
    "ARTHUR TERRA DE CAMPOS",
    "",
    "#Roteiro e diálogos",
    "PEDRO ALUÍSIO FALEIRO RODRIGUES",
    "ARTHUR TERRA DE CAMPOS",
    "SÁVIO FURLAN PESSOA RAGONEZI",
    "",
    "#Arte",
    "SÁVIO FURLAN PESSOA RAGONEZI",
    "FELIPE FRIGO FLORENTINO",
    "",
    "#Agradecimentos",
    "Família e amigos",
    "Todos que testaram o jogo",
    "",
    "#Ferramentas",
    "Feito com GameMaker",
    "Fontes DejaVu (Bitstream Vera)",
    "",
    "",
    "#Obrigado por jogar!"
];
creditos_y = GUI_H;

// =====================================================================
//  CENÁRIO
// =====================================================================
estrelas = [];
for (var i = 0; i < 70; i++) {
    array_push(estrelas, { x: irandom(GUI_W), y: irandom(170), fase: random(2 * pi), tam: choose(1, 1, 1, 2) });
}

// Aventureiros que desfilam no rodapé (uma de cada raça)
desfile = [];
var _equip = [
    ["cota_malha", "espada_ferro", "escudo_madeira"],
    ["manto_arcano", "cajado_carvalho"],
    ["elmo_ferro", "cota_malha", "machado_guerra"],
    ["tunica_linho", "machado_guerra"],
    ["manto_arcano", "amuleto_lua"],
    ["capuz_couro", "tunica_linho", "adaga"]
];
for (var i = 0; i < array_length(lista_racas); i++) {
    var _p = new Personagem("", lista_racas[i]);
    _p.classe = global.lista_classes[i mod array_length(global.lista_classes)];   // <<< NOVO: a classe dá a roupa
    for (var j = 0; j < array_length(_equip[i]); j++) _p.equipar(_equip[i][j]);
    array_push(desfile, _p);
}
