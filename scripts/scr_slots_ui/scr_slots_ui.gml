// =====================================================================
//  scr_slots_ui  —  tela de slots de save (usada no menu principal e na pausa)
//  Uso:   ui = new SlotsUI("salvar");   ou   new SlotsUI("carregar");
//         Step:     var _r = ui.step();
//                   "voltar"   -> o jogador fechou a tela
//                   "salvo"    -> salvou no slot ui.escolhido
//                   "carregar" -> quer carregar o slot ui.escolhido (quem chamou faz o carregar_jogo)
//         Draw GUI: ui.draw();
//  Teclado, mouse e controle. Apagar: Delete, botão Y/Triângulo ou o "X" do slot.
// =====================================================================

function SlotsUI(_modo) constructor {
    modo      = _modo;                     // "salvar" ou "carregar"
    x1 = 70;  y1 = 44;  x2 = GUI_W - 70;  y2 = GUI_H - 22;
    sel       = 0;
    escolhido = -1;
    espera    = 2;
    tempo     = 0;
    mensagem  = "";
    msg_t     = 0;
    pergunta  = undefined;                 // janela de confirmação: { texto, acao, slot, sel }

    // ---------- layout ----------
    alt_card = min(52, (y2 - y1 - 96 - (SAVE_SLOTS - 1) * 6) / SAVE_SLOTS);
    card_rect   = function(_i) { var _y = y1 + 40 + _i * (alt_card + 6); return [x1 + 14, _y, x2 - 14, _y + alt_card]; };
    lixo_rect   = function(_i) { var _r = card_rect(_i); return [_r[2] - 22, _r[1] + 4, _r[2] - 4, _r[1] + 22]; };
    voltar_rect = function()   { var _r = card_rect(SAVE_SLOTS - 1); return [GUI_W / 2 - 70, _r[3] + 10, GUI_W / 2 + 70, _r[3] + 34]; };
    perg_rect   = function(_i) { return [GUI_W / 2 - 115 + _i * 120, 200, GUI_W / 2 - 5 + _i * 120, 224]; };

    // ---------- dados ----------
    infos = [];
    atualizar = function() {
        infos = [];
        for (var i = 0; i < SAVE_SLOTS; i++) array_push(infos, save_info(i));
    };
    atualizar();

    // começa no slot em uso (ou no mais recente, para carregar)
    sel = (modo == "salvar") ? max(0, global.slot_atual) : max(0, save_mais_recente());

    avisar = function(_txt) { mensagem = _txt; msg_t = 120; };

    // ---------- ações ----------
    acionar = function(_i) {
        if (_i == SAVE_SLOTS) return "voltar";
        var _ocupado = (infos[_i] != undefined);
        if (modo == "carregar") {
            if (!_ocupado) { avisar("Este slot está vazio."); return ""; }
            escolhido = _i;
            return "carregar";
        }
        // salvar
        if (_ocupado && _i != global.slot_atual) {
            pergunta = { texto: "Sobrescrever o Slot " + string(_i + 1) + "?", acao: "sobrescrever", slot: _i, sel: 1 };
            return "";
        }
        return gravar(_i);
    };

    gravar = function(_i) {
        if (salvar_jogo(_i)) { escolhido = _i; atualizar(); avisar("Jogo salvo no Slot " + string(_i + 1) + "!"); return "salvo"; }
        avisar("Não foi possível salvar.");
        return "";
    };

    pedir_apagar = function(_i) {
        if (_i >= SAVE_SLOTS || infos[_i] == undefined) return;
        pergunta = { texto: "Apagar o save do Slot " + string(_i + 1) + "?", acao: "apagar", slot: _i, sel: 1 };
    };

    responder = function(_sim) {
        var _p = pergunta;
        pergunta = undefined;
        espera = 2;
        if (!_sim) return "";
        if (_p.acao == "apagar") { apagar_save(_p.slot); atualizar(); avisar("Save apagado."); return ""; }
        if (_p.acao == "sobrescrever") return gravar(_p.slot);
        return "";
    };

    // =================================================================
    step = function() {
        tempo++;
        if (msg_t > 0) msg_t--;
        if (espera > 0) { espera--; return ""; }
        var _clique  = mouse_check_button_pressed(mb_left);
        var _voltar  = TECLA_VOLTAR || mouse_check_button_pressed(mb_right);

        // ----- janela de confirmação (Sim / Não) -----
        if (pergunta != undefined) {
            for (var i = 0; i < 2; i++) {
                var _r = perg_rect(i);
                if (hover_em(_r[0], _r[1], _r[2], _r[3])) {
                    pergunta.sel = i;
                    if (_clique) return responder(i == 0);
                }
            }
            if (TECLA_ESQ || TECLA_DIR) pergunta.sel = 1 - pergunta.sel;
            if (TECLA_OK) return responder(pergunta.sel == 0);
            if (_voltar)  { pergunta = undefined; espera = 2; }
            return "";
        }

        // ----- mouse -----
        for (var i = 0; i < SAVE_SLOTS; i++) {
            if (infos[i] != undefined) {
                var _l = lixo_rect(i);
                if (clique_em(_l[0], _l[1], _l[2], _l[3])) { sel = i; pedir_apagar(i); return ""; }
            }
            var _r = card_rect(i);
            if (hover_em(_r[0], _r[1], _r[2], _r[3])) {
                sel = i;
                if (_clique) return acionar(i);
            }
        }
        var _v = voltar_rect();
        if (hover_em(_v[0], _v[1], _v[2], _v[3])) {
            sel = SAVE_SLOTS;
            if (_clique) return "voltar";
        }

        // ----- teclado / controle -----
        sel = ciclo(sel + TECLA_BAIXO - TECLA_CIMA, SAVE_SLOTS + 1);
        if (TECLA_OK) return acionar(sel);
        if (keyboard_check_pressed(vk_delete) || (global.pad != -1 && gamepad_button_check_pressed(global.pad, gp_face4))) pedir_apagar(sel);
        if (_voltar) return "voltar";
        return "";
    };

    // =================================================================
    draw = function() {
        var _dourado = make_color_rgb(255, 220, 140);
        var _cinza   = make_color_rgb(180, 175, 195);
        var _escuro  = make_color_rgb(120, 115, 135);

        draw_set_alpha(0.55); draw_set_color(c_black);
        draw_rectangle(0, 0, GUI_W, GUI_H, false);
        draw_set_alpha(1);
        desenhar_caixa(x1, y1, x2, y2);

        draw_set_halign(fa_center); draw_set_valign(fa_middle);
        draw_set_color(_dourado);
        draw_text(GUI_W / 2, y1 + 20, (modo == "salvar") ? "Salvar jogo - escolha um slot" : "Carregar jogo - escolha um slot");

        for (var i = 0; i < SAVE_SLOTS; i++) {
            var _r   = card_rect(i);
            var _s   = (i == sel);
            var _inf = infos[i];
            var _cy  = (_r[1] + _r[3]) / 2;

            // fundo do card
            if (_s) desenhar_caixa(_r[0], _r[1], _r[2], _r[3]);
            else {
                draw_set_alpha(0.4); draw_set_color(c_black);
                draw_roundrect_ext(_r[0], _r[1], _r[2], _r[3], 10, 10, false);
                draw_set_alpha(1);
            }

            // número do slot
            draw_set_halign(fa_center);
            var _atual = (i == global.slot_atual && modo == "salvar" && _inf != undefined);
            draw_set_color(_s ? _dourado : _cinza);
            draw_text(_r[0] + 26, _atual ? _cy - 6 : _cy, string(i + 1));

            if (_inf == undefined) {
                draw_set_color(_escuro);
                draw_text((_r[0] + _r[2]) / 2, _cy, (modo == "salvar") ? "- Vazio (novo save) -" : "- Vazio -");
                continue;
            }

            // bonequinho do herói (16x16 em escala 2)
            var _esc = (alt_card >= 44) ? 2 : 1.5;
            desenhar_personagem(_inf.heroi, _r[0] + 46, _cy - 8 * _esc, DIR.BAIXO, _s ? tempo / 10 : 0, _esc);

            // textos: 3 linhas à esquerda e 3 à direita
            var _tx = _r[0] + 46 + 16 * _esc + 12;
            draw_set_halign(fa_left);
            draw_set_color(_s ? _dourado : c_white);
            draw_text(_tx, _cy - 14, _inf.nome);
            draw_set_color(_cinza);
            draw_text(_tx, _cy,      _inf.descricao);
            draw_text(_tx, _cy + 14, _inf.capitulo);

            draw_set_halign(fa_right);
            draw_text(_r[2] - 30, _cy - 14, _inf.local);
            draw_text(_r[2] - 30, _cy,      _inf.tempo + "  -  " + _inf.dificuldade);
            draw_set_color(_escuro);
            draw_text(_r[2] - 30, _cy + 14, _inf.data);

            // etiqueta do slot em uso
            if (_atual) {
                draw_set_halign(fa_center);
                draw_set_color(make_color_rgb(150, 220, 150));
                draw_text(_r[0] + 26, _cy + 14, "atual");
            }

            // botão apagar
            var _l = lixo_rect(i);
            var _hl = mouse_sobre(_l[0], _l[1], _l[2], _l[3]);
            draw_set_color(_hl ? make_color_rgb(220, 80, 70) : _escuro);
            draw_line_width(_l[0] + 5, _l[1] + 5, _l[2] - 5, _l[3] - 5, 2);
            draw_line_width(_l[2] - 5, _l[1] + 5, _l[0] + 5, _l[3] - 5, 2);
        }

        // botão Voltar
        var _v = voltar_rect();
        var _sv = (sel == SAVE_SLOTS);
        if (_sv) desenhar_caixa(_v[0], _v[1], _v[2], _v[3]);
        draw_set_halign(fa_center);
        draw_set_color(_sv ? _dourado : _cinza);
        draw_text(GUI_W / 2, (_v[1] + _v[3]) / 2, "Voltar");

        // mensagem
        if (msg_t > 0) {
            draw_set_alpha(min(1, msg_t / 30));
            draw_set_color(make_color_rgb(150, 220, 150));
            draw_text(GUI_W / 2, (_v[3] + y2) / 2 + 1, mensagem);
            draw_set_alpha(1);
        }

        // dica
        draw_set_color(_escuro);
        var _del = global.usando_controle ? ((global.pad_tipo == "playstation") ? "Triângulo" : "Y") : "Delete";
        draw_text(GUI_W / 2, GUI_H - 10, tecla_da_acao("confirmar") + " ou clique: escolher  -  " + _del + " ou X: apagar  -  Esc: voltar");

        // ----- confirmação -----
        if (pergunta != undefined) {
            draw_set_alpha(0.5); draw_set_color(c_black);
            draw_rectangle(0, 0, GUI_W, GUI_H, false);
            draw_set_alpha(1);
            desenhar_caixa(GUI_W / 2 - 150, 140, GUI_W / 2 + 150, 240);
            draw_set_color(_dourado);
            draw_text(GUI_W / 2, 162, pergunta.texto);
            draw_set_color(_cinza);
            draw_text(GUI_W / 2, 182, "Isso não pode ser desfeito.");
            var _ops = ["Sim", "Não"];
            for (var i = 0; i < 2; i++) {
                var _r = perg_rect(i);
                var _s = (i == pergunta.sel);
                if (_s) desenhar_caixa(_r[0], _r[1], _r[2], _r[3]);
                draw_set_color(_s ? _dourado : _cinza);
                draw_text((_r[0] + _r[2]) / 2, (_r[1] + _r[3]) / 2, _ops[i]);
            }
        }

        draw_set_halign(fa_left); draw_set_valign(fa_top); draw_set_color(c_white);
    };
}
