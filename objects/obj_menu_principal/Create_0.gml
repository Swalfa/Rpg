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
cores_cabelo = [undefined,
    make_color_rgb(30, 25, 25),  make_color_rgb(95, 60, 35),  make_color_rgb(230, 205, 120),
    make_color_rgb(175, 60, 30), make_color_rgb(225, 225, 230), make_color_rgb(70, 90, 175),
    make_color_rgb(60, 140, 80)];
nomes_cabelo = ["Padrão da raça", "Preto", "Castanho", "Loiro", "Ruivo", "Branco", "Azul", "Verde"];
nomes_pele   = ["Mais clara", "Padrão", "Mais escura"];
linhas_criar = ["Nome", "Raça", "Classe", "Cabelo", "Tom de pele", "Continuar", "Voltar"];

criar = { nome: "", raca: 0, classe: 0, cabelo: 0, pele: 1 };
linha_criar = 0;
teclado_v   = undefined;   // teclado virtual (quando está jogando no controle)
dif_sel     = 1;
preview     = undefined;

atualizar_preview = function() {
    var _cl = global.lista_classes[criar.classe];
    preview = new Personagem((criar.nome == "") ? "Herói" : criar.nome, lista_racas[criar.raca]);
    preview.classe     = _cl;
    preview.cor_cabelo = cores_cabelo[criar.cabelo];
    preview.tom_pele   = criar.pele - 1;
    var _kit = global.classes[$ _cl].equip;
    for (var i = 0; i < array_length(_kit); i++) preview.equipar(_kit[i]);
};

comecar_aventura = function() {
    novo_jogo(criar.nome, lista_racas[criar.raca], global.lista_classes[criar.classe],
              cores_cabelo[criar.cabelo], criar.pele - 1, dif_sel);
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
    "#Criação, design e programação",
    "Seu nome aqui",
    "",
    "#Roteiro e diálogos",
    "Seu nome aqui",
    "",
    "#Arte",
    "Seu nome aqui",
    "",
    "#Música e sons",
    "Seu nome aqui",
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
    for (var j = 0; j < array_length(_equip[i]); j++) _p.equipar(_equip[i][j]);
    array_push(desfile, _p);
}
