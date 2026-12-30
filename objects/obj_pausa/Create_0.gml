/// obj_pausa — Create
// Menu de pausa (abre com Esc/P durante a exploração).
// Abas: Personagem | Mapa | História | Configurações | Sistema
global.estado = ESTADO.MENU;
capitulo_atualizar();

abas   = ["Personagem", "Mapa", "História", "Configurações", "Sistema"];
aba    = 0;
foco   = "barra";     // "barra" (escolhendo a aba) ou "conteudo"
espera = 2;
tempo  = 0;
mapa_pronto = false;   // <<< NOVO: o mapa da sala já foi pintado nesta pausa?

// ---------- layout ----------
px1 = 16;  py1 = 10;  px2 = GUI_W - 16;  py2 = GUI_H - 10;   // painel
cx1 = 24;  cy1 = 80;  cx2 = GUI_W - 24;  cy2 = GUI_H - 26;   // área de conteúdo
fechar_rect = [px2 - 28, py1 + 6, px2 - 6, py1 + 28];

aba_rect = function(_i) {
    var _w  = (px2 - px1 - 28) / array_length(abas);
    var _ax = px1 + 14 + _i * _w;
    return [_ax + 2, 42, _ax + _w - 2, 66];
};

// ---------- Personagem ----------
membro = 0;
membro_rect = function(_i) { return [32, 90 + _i * 44, 194, 128 + _i * 44]; };

// ---------- História ----------
hist_sel = global.capitulo;
hist_rect = function(_i) { return [32, 92 + _i * 30, 256, 116 + _i * 30]; };

// ---------- Configurações ----------
cfg_ui = new ConfigUI(cx1, cy1, cx2, cy2);

// ---------- Sistema ----------
sis_opcoes = ["Continuar jogo", no_acampamento() ? "Voltar à aventura" : "Ir ao acampamento",
              "Salvar jogo", "Carregar jogo", "Sair para o menu principal"];          // <<< NOVO: "Carregar jogo"
sis_sel    = 0;
sis_rect   = function(_i) { return [GUI_W / 2 - 150, 100 + _i * 38, GUI_W / 2 + 150, 130 + _i * 38]; };   // <<< NOVO: 5 botões
mensagem   = "";
msg_t      = 0;
resumo     = save_resumo(global.slot_atual);                                         // <<< NOVO

// ---------- slots de save ----------                                               <<< NOVO
slots_ui      = undefined;   // tela de slots aberta por cima da pausa
sair_depois   = false;       // "Salvar e sair": depois de salvar, vai para o menu
carregar_slot = -1;          // slot a carregar quando a tela escurecer

confirmando = false;   // janela "sair sem salvar?"
conf_opcoes = ["Salvar e sair", "Sair sem salvar", "Cancelar"];
conf_sel    = 0;
conf_rect   = function(_i) { return [GUI_W / 2 - 110, 186 + _i * 30, GUI_W / 2 + 110, 210 + _i * 30]; };

saindo = false;        // indo para o menu principal (ou carregando um save)
fade   = 0;

// ---------- ações ----------
fechar = function() {
    config_salvar();          // guarda o que foi mudado nas Configurações
    instance_destroy();
    global.estado = ESTADO.EXPLORAR;
    global.bloqueio_input = 5;
};

// grava no slot em uso (usado pelo "Salvar e sair" quando o jogo já tem slot)        <<< NOVO
salvar = function() {
    if (salvar_jogo(global.slot_atual)) {
        mensagem = "Jogo salvo no Slot " + string(global.slot_atual + 1) + "!";
        resumo   = save_resumo(global.slot_atual);
    } else {
        mensagem = "Não foi possível salvar.";
    }
    msg_t = 150;
};

// abre a tela de slots ("salvar" ou "carregar")                                      <<< NOVO
abrir_slots = function(_modo, _sair = false) {
    slots_ui    = new SlotsUI(_modo);
    sair_depois = _sair;
};

sair_para_menu = function() {
    saindo = true;
};

escolher_sistema = function(_i) {
    switch (sis_opcoes[_i]) {
        case "Continuar jogo":             fechar(); break;
        case "Ir ao acampamento":          fechar(); acampamento_ir(); break;
        case "Voltar à aventura":          fechar(); acampamento_sair(); break;
        case "Salvar jogo":                abrir_slots("salvar"); break;       // <<< NOVO
        case "Carregar jogo":              abrir_slots("carregar"); break;     // <<< NOVO
        case "Sair para o menu principal": confirmando = true; conf_sel = 0; break;
    }
};

escolher_confirmacao = function(_i) {
    switch (_i) {
        case 0:   // salvar e sair                                                    <<< NOVO
            confirmando = false;
            if (global.slot_atual >= 0) { salvar(); sair_para_menu(); }
            else abrir_slots("salvar", true);      // primeira vez: escolhe o slot
        break;
        case 1: sair_para_menu(); break;
        case 2: confirmando = false; break;
    }
};

ir_para_aba = function(_i) {
    aba = _i;
    if (aba == 3) { foco = "conteudo"; cfg_ui.linha = 1; }
    else foco = "barra";
};
