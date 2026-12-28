/// obj_menu_principal — Step
tempo++;

// Saindo: escurece a tela e depois troca de sala / fecha o jogo
if (saindo) {
    fade = min(1, fade + 0.035);
    if (fade >= 1) {
        if (destino == -1) {
            game_end();
        } else {
            global.estado = ESTADO.EXPLORAR;
            global.bloqueio_input = 5;
            room_goto(destino);
        }
    }
    exit;
}
fade = max(0, fade - 0.03);

if (espera > 0) {
    espera--;
    if (tela == "nome") keyboard_string = criar.nome;   // descarta a tecla que abriu a digitação
    exit;
}

var _clique = mouse_check_button_pressed(mb_left);

switch (tela) {
    // =================================================================
    case "principal":
        var _escolher = TECLA_OK;
        for (var i = 0; i < array_length(opcoes); i++) {
            var _y = 148 + i * 26;
            if (hover_em(GUI_W / 2 - 95, _y - 12, GUI_W / 2 + 95, _y + 12)) {
                sel = i;
                if (_clique) _escolher = true;
            }
        }
        sel = ciclo(sel + TECLA_BAIXO - TECLA_CIMA, array_length(opcoes));
        if (TECLA_VOLTAR) sel = array_length(opcoes) - 1;   // Esc leva o cursor até "Sair"

        if (_escolher) {
            switch (opcoes[sel]) {
                case "Continuar":                                   // <<< NOVO: carrega o save mais recente
                    if (carregar_jogo(slot_recente)) {
                        saindo  = true;
                        destino = global.retorno.sala;
                    }
                break;
                case "Carregar jogo":                               // <<< NOVO: abre a lista de slots
                    slots_ui = new SlotsUI("carregar", true);
                    tela = "slots";
                break;
                case "Novo jogo":
                    slot_novo = -1;                                 // <<< NOVO
                    tela = "criar";
                    linha_criar = 0;
                    atualizar_preview();
                break;
                case "Configurações":
                    tela = "config";
                    cfg_ui.linha = 1;
                break;
                case "Créditos":
                    tela = "creditos";
                    creditos_y = GUI_H;
                break;
                case "Sair":
                    saindo  = true;
                    destino = -1;
                break;
            }
        }
    break;

    // =================================================================
    case "slots":                                                   // <<< NOVO: tela de slots
        var _r = slots_ui.step();
        if (_r == "carregar") {
            if (carregar_jogo(slots_ui.escolhido)) {
                saindo  = true;
                destino = global.retorno.sala;
            } else slots_ui.avisar("Não foi possível carregar este save.");
        } else if (_r == "novo") {                                  // <<< NOVO: slot vazio = jornada nova
            slot_novo   = slots_ui.escolhido;
            tela        = "criar";
            linha_criar = 0;
            espera      = 2;
            montar_opcoes();
            atualizar_preview();
        } else if (_r == "voltar") {
            tela = "principal";
            montar_opcoes();        // atualiza a lista (pode ter apagado saves)
            espera = 2;
        }
    break;

    // =================================================================
    case "config":
        if (cfg_ui.step()) tela = "principal";
    break;

    // =================================================================
    case "criar":
        var _dc  = TECLA_DIR - TECLA_ESQ;
        var _ok  = TECLA_OK;

        // mouse: passar por cima seleciona; clicar nas setas muda o valor
        for (var i = 0; i < array_length(linhas_criar); i++) {
            var _y = 74 + i * 22;
            if (hover_em(244, _y - 11, 600, _y + 11)) {
                linha_criar = i;
                if (_clique) {
                    var _rot = linhas_criar[i];
                    if (_rot == "Nome" || _rot == "Continuar" || _rot == "Voltar") _ok = true;
                    else if (mouse_gui_x() >= 440) _dc = (mouse_gui_x() < 515) ? -1 : 1;
                }
            }
        }
        // clicar no boneco também gira a raça
        if (clique_em(40, 56, 230, 300)) { linha_criar = 1; _dc = 1; }

        linha_criar = ciclo(linha_criar + TECLA_BAIXO - TECLA_CIMA, array_length(linhas_criar));
        var _mudou = false;
        switch (linhas_criar[linha_criar]) {
            case "Nome":
                if (_ok) {
                    if (global.usando_controle) {
                        // no controle: abre o teclado virtual
                        teclado_v = new TecladoVirtual(criar.nome, 12);
                        tela = "teclado";
                    } else {
                        tela = "nome"; espera = 2;
                    }
                }
            break;
            case "Raça":
                if (_dc != 0) { criar.raca = ciclo(criar.raca + _dc, array_length(lista_racas)); _mudou = true; }
            break;
            case "Classe":
                if (_dc != 0) { criar.classe = ciclo(criar.classe + _dc, array_length(global.lista_classes)); _mudou = true; }
            break;
            case "Cabelo":
                if (_dc != 0) { criar.cabelo = ciclo(criar.cabelo + _dc, array_length(cores_cabelo)); _mudou = true; }
            break;
            case "Tom de pele":
                if (_dc != 0) { criar.pele = clamp(criar.pele + _dc, 0, 2); _mudou = true; }
            break;
            case "Continuar":
                if (_ok) { tela = "dificuldade"; dif_sel = 1; espera = 2; }
            break;
            case "Voltar":
                if (_ok) tela = "principal";
            break;
        }
        if (_mudou) atualizar_preview();
        if (tela == "criar" && (TECLA_VOLTAR || mouse_check_button_pressed(mb_right))) tela = "principal";
    break;

    // =================================================================
    case "nome":   // digitando o nome (Enter ou clique confirma, Esc cancela)
        keyboard_string = string_copy(keyboard_string, 1, 12);
        criar.nome = keyboard_string;
        if (keyboard_check_pressed(vk_enter) || keyboard_check_pressed(vk_escape) || _clique
            || pad_pressed("confirmar") || pad_pressed("voltar")) {
            criar.nome = string_trim(criar.nome);
            atualizar_preview();
            tela   = "criar";
            espera = 2;
        }
    break;

    // =================================================================
    case "teclado":   // teclado virtual na tela (controle / mouse)
        var _res = teclado_v.step();
        if (_res == "ok") {
            criar.nome = string_trim(teclado_v.texto);
            atualizar_preview();
            tela = "criar"; espera = 6;
        } else if (_res == "cancelar") {
            tela = "criar"; espera = 6;
        }
    break;

    // =================================================================
    case "dificuldade":
        var _comecar = TECLA_OK;
        for (var i = 0; i < array_length(global.dificuldades); i++) {
            var _x1 = 35 + i * 195;
            if (hover_em(_x1, 80, _x1 + 180, 300)) {
                dif_sel = i;
                if (_clique) _comecar = true;
            }
        }
        if (clique_em(GUI_W / 2 - 200, 316, GUI_W / 2 + 200, 344)) _comecar = true;
        dif_sel = ciclo(dif_sel + TECLA_DIR - TECLA_ESQ, array_length(global.dificuldades));

        if (_comecar) comecar_aventura();
        else if (TECLA_VOLTAR || mouse_check_button_pressed(mb_right)) tela = "criar";
    break;

    // =================================================================
    case "creditos":
        creditos_y -= (input_check("confirmar") || mouse_check_button(mb_left)) ? 3 : 0.6;
        var _altura = array_length(creditos) * 22;
        if (TECLA_VOLTAR || mouse_check_button_pressed(mb_right) || creditos_y < -_altura) tela = "principal";
    break;
}
