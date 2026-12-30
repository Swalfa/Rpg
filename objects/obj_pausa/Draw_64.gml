/// obj_pausa — Draw GUI
usar_fonte();
var _dourado = make_color_rgb(255, 220, 140);
var _cinza   = make_color_rgb(180, 175, 195);
var _verde   = make_color_rgb(120, 220, 120);

// fundo: o jogo continua aparecendo, escurecido
ui_escurecer(0.55);   // <<< NOVO
desenhar_caixa(px1, py1, px2, py2);

// ---------------------------------------------------------------------
//  CABEÇALHO: capítulo atual, ouro, tempo de jogo, botão fechar
// ---------------------------------------------------------------------
draw_set_valign(fa_middle);
draw_set_halign(fa_left);
draw_set_color(_dourado);
draw_text(px1 + 16, py1 + 17, capitulo_texto());
draw_set_halign(fa_right);
draw_set_color(_cinza);
var _cab = string(global.ouro) + "      Dia " + string(global.dia) + ", " + ciclo_hora_texto() +
    " (" + ciclo_periodo() + ")    " + dificuldade().nome;
draw_text(fechar_rect[0] - 12, py1 + 17, _cab);
ui_icone(ICONE.OURO, fechar_rect[0] - 32 - string_width(_cab), py1 + 9);   // <<< NOVO

var _fh = mouse_sobre(fechar_rect[0], fechar_rect[1], fechar_rect[2], fechar_rect[3]);
draw_set_color(_fh ? make_color_rgb(240, 110, 110) : _cinza);
draw_set_halign(fa_center);
draw_text((fechar_rect[0] + fechar_rect[2]) / 2, (fechar_rect[1] + fechar_rect[3]) / 2, "X");

// ---------------------------------------------------------------------
//  ABAS
// ---------------------------------------------------------------------
for (var i = 0; i < array_length(abas); i++) {
    var _r = aba_rect(i);
    var _ativa = (i == aba);
    ui_moldura(_ativa ? UI.PLACA : UI.BOTAO, _r[0], _r[1], _r[2], _r[3], 1,   // <<< NOVO
        (_ativa || mouse_sobre(_r[0], _r[1], _r[2], _r[3])) ? c_white : make_color_rgb(190, 180, 205));
    draw_set_halign(fa_center);
    draw_set_color(_ativa ? _dourado : _cinza);
    var _rot = abas[i];
    if (_ativa && foco == "barra") ui_moldura(UI.BRILHO, _r[0] - 3, _r[1] - 3, _r[2] + 3, _r[3] + 3, 0.75 + 0.25 * sin(current_time / 200));   // <<< NOVO
    draw_text((_r[0] + _r[2]) / 2, (_r[1] + _r[3]) / 2, _rot);
}
ui_ornamento(GUI_W / 2, 73, px2 - px1 - 30);   // <<< NOVO

// ---------------------------------------------------------------------
//  CONTEÚDO
// ---------------------------------------------------------------------
switch (aba) {

    // =================================================================
    case 0: // PERSONAGEM
        // lista do grupo
        for (var i = 0; i < array_length(global.grupo); i++) {
            var _p = global.grupo[i];
            var _r = membro_rect(i);
            var _s = (i == membro);
            if (_s) desenhar_caixa(_r[0], _r[1], _r[2], _r[3]);
            else ui_moldura(UI.BOTAO, _r[0], _r[1], _r[2], _r[3], mouse_sobre(_r[0], _r[1], _r[2], _r[3]) ? 1 : 0.75);   // <<< NOVO
            desenhar_personagem(_p, _r[0] + 6, _r[1] + 3, DIR.BAIXO, 0, 2, 16);   // <<< NOVO: busto
            draw_set_halign(fa_left);
            draw_set_color(_s ? _dourado : c_white);
            draw_text(_r[0] + 44, _r[1] + 11, _p.nome);
            draw_set_color(_cinza);
            draw_text(_r[0] + 44, _r[1] + 27, "Nv " + string(_p.nivel));
            ui_barra(_r[0] + 86, _r[1] + 24, _r[2] - 8, _r[1] + 30,
                _p.vida / _p.stat("vida_max") * 100, UI_VIDA1, UI_VIDA2);
        }

        var _p   = global.grupo[membro];
        var _rac = global.racas[$ _p.raca];

        // boneco grande
        desenhar_caixa(204, 86, 352, cy2);
        ui_pedestal(278, 224, 52);   // <<< NOVO
        var _giros = [DIR.BAIXO, DIR.ESQUERDA, DIR.CIMA, DIR.DIREITA];
        desenhar_personagem(_p, 278 - 40, 148, _giros[(tempo div 90) mod 4], tempo / 20, 5);   // <<< NOVO
        draw_set_halign(fa_center);
        draw_set_color(_dourado);
        draw_text(278, 252, _p.nome);
        draw_set_color(_cinza);
        var _cl = (_p.classe != "" && variable_struct_exists(global.classes, _p.classe)) ? " " + global.classes[$ _p.classe].nome : "";
        draw_text(278, 272, _rac.nome + _cl);
        if (_p.comp != "") {
            // companheiro: mostra o nível de laço
            var _ap = aprovacao(_p.comp);
            draw_set_color(laco_cor(_ap));
            draw_text(278, 294, "Laço: " + laco_nome(_ap));
            ui_barra(222, 306, 334, 312, (_ap + 100) / 2, make_color_rgb(200, 60, 60), make_color_rgb(255, 160, 200));
            draw_set_color(_cinza);
            draw_text(278, 322, "Aprovação: " + string(_ap));
        } else {
            draw_text_ext(278, 304, _rac.desc, 14, 136);
        }

        // status
        desenhar_caixa(362, 86, cx2, cy2);
        var _sx = 376;
        draw_set_halign(fa_left);
        draw_set_color(_dourado);
        draw_text(_sx, 102, "Nível " + string(_p.nivel));
        draw_set_color(_cinza);
        ui_icone(ICONE.XP, _sx + 82, 94);         // <<< NOVO
        ui_barra(_sx + 104, 98, cx2 - 16, 106, _p.xp / _p.xp_proximo() * 100, make_color_rgb(80, 120, 220), make_color_rgb(120, 170, 255));
        ui_icone(ICONE.CORACAO, _sx + 82, 114);   // <<< NOVO
        ui_barra(_sx + 104, 118, cx2 - 70, 126, _p.vida / _p.stat("vida_max") * 100, UI_VIDA1, UI_VIDA2);
        draw_set_color(c_white);
        draw_set_halign(fa_right);
        draw_text(cx2 - 16, 122, string(_p.vida) + "/" + string(_p.stat("vida_max")));

        var _st = [["Ataque", "ataque", ICONE.ESPADA], ["Defesa", "defesa", ICONE.ESCUDO], ["Magia", "magia", ICONE.MAGIA], ["Agilidade", "agilidade", ICONE.BOTA]];
        for (var i = 0; i < 4; i++) {
            var _colx = _sx + (i mod 2) * 116;
            var _liny = 148 + (i div 2) * 18;
            draw_set_halign(fa_left);
            draw_set_color(_cinza);
            ui_icone(_st[i][2], _colx, _liny - 8);   // <<< NOVO
            draw_text(_colx + 20, _liny, _st[i][0]);
            draw_set_halign(fa_right);
            draw_set_color(c_white);
            draw_text((i mod 2 == 0) ? _colx + 100 : cx2 - 16, _liny, string(_p.stat(_st[i][1])));   // <<< NOVO: "Agilidade" encostava no número
        }
        draw_set_halign(fa_left);
        draw_set_color(_dourado);
        ui_secao(_sx, 185, cx2 - 14, "Habilidades   (Vigor " + string(_p.vigor) + "/" + string(_p.vigor_max()) + ")");   // <<< NOVO
        draw_set_color(c_white);
        texto_ajustado(_sx, 200, habilidades_texto(_p), cx2 - 14 - _sx);   // <<< NOVO

        draw_set_color(_dourado);
        ui_secao(_sx, 218, cx2 - 14, "Equipamento");
        var _ic_slot = [ICONE.ELMO, ICONE.ARMADURA, ICONE.ESPADA, ICONE.ESCUDO, ICONE.ANEL];   // <<< NOVO
        var _nomes_slot = ["Cabeça", "Corpo", "Arma", "Escudo", "Acessório"];
        for (var s = 0; s < SLOT.TOTAL; s++) {
            var _id = _p.equipado[s];
            draw_set_color(_cinza);
            ui_icone(_ic_slot[s], _sx, 225 + s * 15);
            draw_text(_sx + 20, 233 + s * 15, _nomes_slot[s]);
            draw_set_color((_id == undefined) ? make_color_rgb(110, 110, 125) : c_white);
            texto_ajustado(_sx + 100, 233 + s * 15, (_id == undefined) ? "-" : global.itens[$ _id].nome, cx2 - 114 - _sx);
        }
        draw_set_color(_cinza);
        if (_p.comp != "") {
            var _cd = global.companheiros[$ _p.comp];
            texto_ajustado(_sx, cy2 - 25, "Gosta: " + _cd.gosta, cx2 - 14 - _sx);
            texto_ajustado(_sx, cy2 - 11, "Não gosta: " + _cd.nao_gosta, cx2 - 14 - _sx);
        } else {
            texto_ajustado(_sx, cy2 - 13, "Troque os itens com " + tecla_da_acao("menu") + " durante o jogo", cx2 - 14 - _sx);
        }
    break;

    // =================================================================
    case 1: // MAPA — tudo no scr_mapa   // <<< NOVO
        mapa_desenhar(cx1, 78, tempo, !mapa_pronto);
        mapa_pronto = true;      // a folha é pintada uma vez só, quando a aba abre
    break;

    // =================================================================
    case 2: // HISTÓRIA
        for (var i = 0; i < array_length(global.capitulos); i++) {
            var _r = hist_rect(i);
            var _desc = (i <= global.capitulo);
            var _s = (i == hist_sel);
            ui_moldura(_s ? UI.PLACA : UI.BOTAO, _r[0], _r[1], _r[2], _r[3], _s ? 1 : 0.7);   // <<< NOVO
            draw_set_halign(fa_left);
            var _cor = _cinza;
            if (i == global.capitulo) _cor = _dourado;
            else if (!_desc) _cor = make_color_rgb(100, 100, 115);
            draw_set_color(_cor);
            var _tit = _desc ? global.capitulos[i].titulo : "???";
            draw_text(_r[0] + 10, (_r[1] + _r[3]) / 2, "Cap. " + string(i + 1) + "  " + _tit);
            if (i < global.capitulo) {
                ui_icone(ICONE.CERTO, _r[2] - 24, (_r[1] + _r[3]) / 2 - 8);   // <<< NOVO
            }
        }

        // reputação na vila
        draw_set_halign(fa_left);
        draw_set_color(_cinza);
        ui_secao(36, 232, 252, "Reputação na vila");   // <<< NOVO
        draw_set_color(reputacao_cor());
        draw_text(36, 252, reputacao_nome() + "  (" + string(global.reputacao) + ")");
        ui_barra(36, 266, 252, 274, (global.reputacao + 100) / 2, make_color_rgb(200, 60, 60), make_color_rgb(255, 220, 120));
        draw_set_color(make_color_rgb(140, 135, 155));
        draw_text(36, 292, "Suas escolhas mudam como");
        draw_text(36, 308, "a vila trata você.");

        var _cap = global.capitulos[hist_sel];
        desenhar_caixa(266, 86, cx2, cy2);
        draw_set_halign(fa_left);
        draw_set_color(_cinza);
        draw_text(282, 102, "Capítulo " + string(hist_sel + 1));
        usar_fonte_titulo();
        draw_set_color(_dourado);
        draw_text_transformed(282, 126, _cap.titulo, 0.65, 0.65, 0);
        usar_fonte();
        draw_set_valign(fa_top);
        draw_set_color(c_white);
        draw_text_ext(282, 150, _cap.desc, 17, cx2 - 300);
        var _ty = 150 + string_height_ext(_cap.desc, 17, cx2 - 300) + 18;
        if (hist_sel == global.capitulo) {
            draw_set_color(_dourado);
            ui_icone(ICONE.ROLO, 280, _ty);           // <<< NOVO
            draw_text(302, _ty, "Objetivo atual");
            draw_set_color(c_white);
            draw_text_ext(282, _ty + 20, _cap.objetivo, 17, cx2 - 300);
        } else {
            draw_set_color(_verde);
            ui_icone(ICONE.CERTO, 280, _ty);          // <<< NOVO
            draw_text(302, _ty, "Capítulo concluído");
        }
        draw_set_valign(fa_middle);
    break;

    // =================================================================
    case 3: // CONFIGURAÇÕES
        cfg_ui.draw();
        draw_set_valign(fa_middle);
        if (foco == "barra") {
            draw_set_halign(fa_center);
            draw_set_color(_cinza);
        }
    break;

    // =================================================================
    case 4: // SISTEMA
        for (var i = 0; i < array_length(sis_opcoes); i++) {
            var _r = sis_rect(i);
            var _s = (i == sis_sel && foco == "conteudo");
            if (_s) desenhar_caixa(_r[0], _r[1], _r[2], _r[3]);
            else ui_moldura(UI.BOTAO, _r[0], _r[1], _r[2], _r[3]);   // <<< NOVO
            var _ic_sis = [ICONE.ESPADA, no_acampamento() ? ICONE.MAPA : ICONE.BARRACA, ICONE.PENA, ICONE.LIVRO, ICONE.PORTA];
            ui_icone(_ic_sis[i], _r[0] + 12, (_r[1] + _r[3]) / 2 - 8, 1, _s ? c_white : make_color_rgb(190, 185, 200));
            draw_set_halign(fa_center);
            draw_set_color(_s ? _dourado : _cinza);
            draw_text(GUI_W / 2, (_r[1] + _r[3]) / 2, sis_opcoes[i]);
        }
        draw_set_halign(fa_center);
        if (msg_t > 0) {
            draw_set_alpha(min(1, msg_t / 30));
            draw_set_color(_verde);
            draw_text(GUI_W / 2, 296, mensagem);                                  // <<< NOVO (296)
            draw_set_alpha(1);
        }
        draw_set_color(_cinza);
        draw_text(GUI_W / 2, 336 - 8, "Tempo de jogo: " + tempo_texto(global.tempo_jogo));
        draw_text(GUI_W / 2, 314, (resumo != "") ? "Save atual: " + resumo : "Este jogo ainda não foi salvo.");   // <<< NOVO
    break;
}

// rodapé de ajuda
draw_set_halign(fa_center);
draw_set_color(make_color_rgb(140, 135, 155));
if (aba != 3) {
    var _rod = (foco == "barra")
        ? "Esq./Dir., clique ou rodinha: trocar aba  -  Esc: voltar ao jogo"
        : "Esc: voltar às abas  -  " + tecla_nome(global.teclas.pausa[1]) + ": voltar ao jogo";
    draw_text(GUI_W / 2, GUI_H - 19, _rod);
}

// ---------------------------------------------------------------------
//  Janela "sair para o menu?"
// ---------------------------------------------------------------------
if (confirmando) {
    ui_escurecer(0.6);
    desenhar_caixa(GUI_W / 2 - 170, 112, GUI_W / 2 + 170, 284);
    draw_set_halign(fa_center);
    draw_set_color(_dourado);
    draw_text(GUI_W / 2, 134, "Voltar ao menu principal?");
    draw_set_color(_cinza);
    draw_text(GUI_W / 2, 156, "O progresso não salvo será perdido.");
    for (var i = 0; i < array_length(conf_opcoes); i++) {
        var _r = conf_rect(i);
        var _s = (i == conf_sel);
        ui_moldura(_s ? UI.PLACA : UI.BOTAO, _r[0], _r[1], _r[2], _r[3]);   // <<< NOVO
        draw_set_color(_s ? _dourado : _cinza);
        draw_text(GUI_W / 2, (_r[1] + _r[3]) / 2, conf_opcoes[i]);
    }
}

// tela de slots (salvar / carregar) por cima de tudo                              <<< NOVO
if (slots_ui != undefined) slots_ui.draw();

// fade ao sair
if (fade > 0) {
    draw_set_alpha(fade); draw_set_color(c_black);
    draw_rectangle(0, 0, GUI_W, GUI_H, false);
    draw_set_alpha(1);
}

draw_set_halign(fa_left);
draw_set_valign(fa_top);
draw_set_color(c_white);
