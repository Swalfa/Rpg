/// obj_pausa — Step
tempo++;
if (msg_t > 0) msg_t--;

// Saindo: escurece e vai para o menu principal (ou carrega um save)          <<< NOVO
if (saindo) {
    fade = min(1, fade + 0.05);
    if (fade >= 1) {
        // carregando um save: prepara tudo e vai para a sala do save
        if (carregar_slot >= 0 && carregar_jogo(carregar_slot)) {
            global.estado = ESTADO.EXPLORAR;
            global.bloqueio_input = 5;
            var _sala = global.retorno.sala;
            if (_sala == room) room_restart(); else room_goto(_sala);
            exit;
        }
        global.estado = ESTADO.MENU;
        room_goto(asset_get_index("rm_menu"));
    }
    exit;
}

if (espera > 0) { espera--; exit; }

// ---------------------------------------------------------------------
//  Tela de slots (salvar / carregar) por cima de tudo                        <<< NOVO
// ---------------------------------------------------------------------
if (slots_ui != undefined) {
    var _res = slots_ui.step();
    if (_res == "salvo") {
        mensagem = "Jogo salvo no Slot " + string(slots_ui.escolhido + 1) + "!";
        msg_t    = 150;
        resumo   = save_resumo(global.slot_atual);
        slots_ui = undefined;
        espera   = 2;
        if (sair_depois) sair_para_menu();
    } else if (_res == "carregar") {
        carregar_slot = slots_ui.escolhido;
        slots_ui = undefined;
        saindo   = true;                  // escurece e carrega
    } else if (_res == "voltar") {
        slots_ui = undefined;
        espera   = 2;
        resumo   = save_resumo(global.slot_atual);   // o slot atual pode ter sido apagado
    }
    exit;
}

var _clique = mouse_check_button_pressed(mb_left);

// ---------------------------------------------------------------------
//  Janela de confirmação "sair para o menu"
// ---------------------------------------------------------------------
if (confirmando) {
    for (var i = 0; i < array_length(conf_opcoes); i++) {
        var _r = conf_rect(i);
        if (hover_em(_r[0], _r[1], _r[2], _r[3])) {
            conf_sel = i;
            if (_clique) { escolher_confirmacao(i); exit; }
        }
    }
    conf_sel = ciclo(conf_sel + TECLA_BAIXO - TECLA_CIMA, array_length(conf_opcoes));
    if (TECLA_OK) escolher_confirmacao(conf_sel);
    else if (TECLA_VOLTAR || mouse_check_button_pressed(mb_right)) confirmando = false;
    exit;
}

// Esc volta um nível (conteúdo -> abas -> fecha a pausa).
// A tecla de pausa (P) fecha direto, de qualquer lugar.
var _remapeando = (aba == 3 && cfg_ui.remap);
if (!_remapeando && TECLA_PAUSA && !keyboard_check_pressed(vk_escape)) { fechar(); exit; }
if (!_remapeando && clique_em(fechar_rect[0], fechar_rect[1], fechar_rect[2], fechar_rect[3])) { fechar(); exit; }

// ---------------------------------------------------------------------
//  Abas com o mouse
// ---------------------------------------------------------------------
if (!_remapeando) {
    for (var i = 0; i < array_length(abas); i++) {
        var _r = aba_rect(i);
        if (clique_em(_r[0], _r[1], _r[2], _r[3])) { ir_para_aba(i); exit; }
    }
    // rodinha do mouse também troca de aba
    var _roda = mouse_wheel_down() - mouse_wheel_up();
    if (_roda != 0 && mouse_sobre(px1, 36, px2, 72)) { ir_para_aba(ciclo(aba + _roda, array_length(abas))); exit; }
}

// ---------------------------------------------------------------------
//  Barra de abas (teclado)
// ---------------------------------------------------------------------
if (foco == "barra") {
    var _d = TECLA_DIR - TECLA_ESQ;
    if (_d != 0) aba = ciclo(aba + _d, array_length(abas));
    if (TECLA_VOLTAR || mouse_check_button_pressed(mb_right)) { fechar(); exit; }
    if ((TECLA_BAIXO || TECLA_OK) && aba != 1) {     // a aba Mapa não tem nada para selecionar
        foco = "conteudo";
        if (aba == 3) cfg_ui.linha = 1;
        exit;
    }
}

// ---------------------------------------------------------------------
//  Conteúdo de cada aba
// ---------------------------------------------------------------------
switch (aba) {
    // ----------------------------- PERSONAGEM ------------------------
    case 0:
        for (var i = 0; i < array_length(global.grupo); i++) {
            var _r = membro_rect(i);
            if (clique_em(_r[0], _r[1], _r[2], _r[3])) { membro = i; foco = "conteudo"; }
        }
        if (foco == "conteudo") {
            membro = ciclo(membro + TECLA_BAIXO - TECLA_CIMA, array_length(global.grupo));
            if (TECLA_VOLTAR || mouse_check_button_pressed(mb_right)) foco = "barra";
        }
    break;

    // ----------------------------- HISTÓRIA --------------------------
    case 2:
        for (var i = 0; i <= global.capitulo; i++) {
            var _r = hist_rect(i);
            if (hover_em(_r[0], _r[1], _r[2], _r[3])) { hist_sel = i; if (_clique) foco = "conteudo"; }
        }
        if (foco == "conteudo") {
            hist_sel = clamp(hist_sel + TECLA_BAIXO - TECLA_CIMA, 0, global.capitulo);
            if (TECLA_VOLTAR || mouse_check_button_pressed(mb_right)) foco = "barra";
        }
    break;

    // ----------------------------- CONFIGURAÇÕES ---------------------
    case 3:
        if (foco == "barra" && _clique && mouse_sobre(cx1, cy1, cx2, cy2)) foco = "conteudo";
        if (foco == "conteudo" && cfg_ui.step()) foco = "barra";
    break;

    // ----------------------------- SISTEMA ---------------------------
    case 4:
        for (var i = 0; i < array_length(sis_opcoes); i++) {
            var _r = sis_rect(i);
            if (hover_em(_r[0], _r[1], _r[2], _r[3])) {
                sis_sel = i;
                foco = "conteudo";
                if (_clique) { escolher_sistema(i); exit; }
            }
        }
        if (foco == "conteudo") {
            sis_sel = ciclo(sis_sel + TECLA_BAIXO - TECLA_CIMA, array_length(sis_opcoes));
            if (TECLA_OK) escolher_sistema(sis_sel);
            else if (TECLA_VOLTAR || mouse_check_button_pressed(mb_right)) foco = "barra";
        }
    break;
}