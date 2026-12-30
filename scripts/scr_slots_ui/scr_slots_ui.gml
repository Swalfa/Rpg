// =====================================================================
//  scr_slots_ui  —  tela de slots (menu principal e pausa), no estilo Hollow Knight   // <<< NOVO
//  Uso:   ui = new SlotsUI("salvar");           pausa
//         ui = new SlotsUI("carregar");         pausa
//         ui = new SlotsUI("carregar", true);   menu: slot vazio começa uma jornada nova
//         Step:     var _r = ui.step();
//                   "voltar"   -> o jogador fechou a tela
//                   "salvo"    -> salvou no slot ui.escolhido
//                   "carregar" -> quer carregar o slot ui.escolhido (quem chamou faz o carregar_jogo)
//                   "novo"     -> quer começar um jogo novo no slot ui.escolhido
//         Draw GUI: ui.draw();
//  Cada faixa mostra o lugar onde o jogo foi salvo, na hora do dia do save.
//  Ao lado fica "Apagar" (seta para a direita, Delete, Y/Triângulo ou mouse).
//  A confirmação aparece dentro da própria faixa.
// =====================================================================

global.sup_slot = -1;   // imagem onde cada faixa é desenhada (as 4 usam a mesma, uma por vez)

function SlotsUI(_modo, _pode_novo = false) constructor {
    modo      = _modo;                     // "salvar" ou "carregar"
    pode_novo = _pode_novo;
    sel       = 0;                         // 0..SAVE_SLOTS-1 = faixas, SAVE_SLOTS = Voltar
    coluna    = 0;                         // 0 = a faixa, 1 = o "Apagar" dela
    escolhido = -1;
    espera    = 2;
    tempo     = 0;
    mensagem  = "";
    msg_t     = 0;
    pergunta  = undefined;                 // confirmação: { texto, acao, slot, sel }  (sel 0 = Sim, 1 = Não)
    brilho    = array_create(SAVE_SLOTS, 0);   // 0 = apagada, 1 = selecionada (muda aos poucos)

    // ---------- layout ----------
    larg = 430;
    alt  = min(56, 256 / SAVE_SLOTS - 8);
    card_rect   = function(_i) { var _y = 58 + _i * (alt + 8); return [76, _y, 76 + larg, _y + alt]; };
    lixo_rect   = function(_i) { var _r = card_rect(_i); return [_r[2] + 22, _r[1] + 14, _r[2] + 92, _r[3] - 14]; };
    voltar_rect = function()   { return [GUI_W / 2 - 60, 314, GUI_W / 2 + 60, 334]; };
    perg_rect   = function(_i) { var _r = card_rect(pergunta.slot); var _x = _r[2] - 158 + _i * 78; return [_x, _r[1] + 14, _x + 70, _r[3] - 14]; };

    // ---------- dados ----------
    infos = [];
    atualizar = function() {
        infos = [];
        for (var i = 0; i < SAVE_SLOTS; i++) array_push(infos, save_info(i));
    };
    atualizar();
    ocupado = function(_i) { return _i < SAVE_SLOTS && save_existe(_i); };   // vale também para save danificado

    // começa no slot em uso (ou no mais recente, para carregar)
    sel = (modo == "salvar") ? max(0, global.slot_atual) : max(0, save_mais_recente());

    avisar = function(_txt) { mensagem = _txt; msg_t = 120; };

    // ---------- ações ----------
    acionar = function(_i) {
        if (_i == SAVE_SLOTS) return "voltar";
        if (modo == "carregar") {
            if (infos[_i] != undefined) { escolhido = _i; return "carregar"; }
            if (ocupado(_i)) { avisar("Este save está danificado."); return ""; }
            if (pode_novo)   { escolhido = _i; return "novo"; }
            avisar("Este slot está vazio.");
            return "";
        }
        // salvar
        if (ocupado(_i) && _i != global.slot_atual) {
            pergunta = { texto: "Salvar por cima?", acao: "sobrescrever", slot: _i, sel: 1 };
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
        if (!ocupado(_i)) return;
        pergunta = { texto: "Apagar esta jornada?", acao: "apagar", slot: _i, sel: 1 };
    };

    responder = function(_sim) {
        var _p = pergunta;
        pergunta = undefined;
        coluna = 0;
        espera = 2;
        if (!_sim) return "";
        if (_p.acao == "apagar") { apagar_save(_p.slot); atualizar(); avisar("Jornada apagada."); return ""; }
        if (_p.acao == "sobrescrever") return gravar(_p.slot);
        return "";
    };

    // =================================================================
    step = function() {
        tempo++;
        if (msg_t > 0) msg_t--;
        for (var i = 0; i < SAVE_SLOTS; i++) brilho[i] = lerp(brilho[i], i == sel, 0.2);
        if (espera > 0) { espera--; return ""; }
        var _clique  = mouse_check_button_pressed(mb_left);
        var _voltar  = TECLA_VOLTAR || mouse_check_button_pressed(mb_right);

        // ----- confirmação (Sim / Não) -----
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
            if (_voltar)  return responder(false);
            return "";
        }

        // ----- mouse -----
        for (var i = 0; i < SAVE_SLOTS; i++) {
            var _l = lixo_rect(i);
            if (ocupado(i) && hover_em(_l[0], _l[1], _l[2], _l[3])) {
                sel = i; coluna = 1;
                if (_clique) { pedir_apagar(i); return ""; }
            }
            var _r = card_rect(i);
            if (hover_em(_r[0], _r[1], _r[2], _r[3])) {
                sel = i; coluna = 0;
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
        if (TECLA_DIR) coluna = 1;
        if (TECLA_ESQ) coluna = 0;
        if (!ocupado(sel)) coluna = 0;                 // slot vazio e Voltar não têm "Apagar"
        if (TECLA_OK) {
            if (coluna == 1) { pedir_apagar(sel); return ""; }
            return acionar(sel);
        }
        if (keyboard_check_pressed(vk_delete) || (global.pad != -1 && gamepad_button_check_pressed(global.pad, gp_face4))) pedir_apagar(sel);
        if (_voltar) return "voltar";
        return "";
    };

    // =================================================================
    //  DESENHO
    // =================================================================

    // Texto na fonte de título, encolhido para o tamanho pedido
    titulo = function(_x, _y, _txt, _esc, _larg = 999) {
        usar_fonte_titulo();
        _esc = min(_esc, _larg / max(1, string_width(_txt)));
        draw_text_transformed(_x, _y, _txt, _esc, _esc, 0);
        usar_fonte();
    };

    // Losango com um traço que some para o lado. _lado: -1 esquerda, 1 direita
    enfeite = function(_x, _y, _lado, _tam, _cor, _alfa) {
        draw_set_alpha(_alfa);
        draw_set_color(_cor);
        draw_triangle(_x - 4, _y, _x + 4, _y, _x, _y - 5, false);
        draw_triangle(_x - 4, _y, _x + 4, _y, _x, _y + 5, false);
        draw_primitive_begin(pr_trianglestrip);
        draw_vertex_color(_x + _lado * 6, _y - 1, _cor, _alfa);
        draw_vertex_color(_x + _lado * 6, _y + 1, _cor, _alfa);
        draw_vertex_color(_x + _lado * _tam, _y - 0.5, _cor, 0);
        draw_vertex_color(_x + _lado * _tam, _y + 0.5, _cor, 0);
        draw_primitive_end();
        draw_set_alpha(1);
    };

    // Retângulo preto que vai de uma força (_a1, à esquerda) até outra (_a2, à direita)
    escurecer = function(_x1, _y1, _x2, _y2, _a1, _a2) {
        draw_primitive_begin(pr_trianglestrip);
        draw_vertex_color(_x1, _y1, c_black, _a1);
        draw_vertex_color(_x1, _y2, c_black, _a1);
        draw_vertex_color(_x2, _y1, c_black, _a2);
        draw_vertex_color(_x2, _y2, c_black, _a2);
        draw_primitive_end();
    };

    // O lugar onde o jogo foi salvo, com a luz da hora do save
    cenario = function(_inf) {
        var _chao = alt - 12;
        var _hora = global.hora;
        global.hora = (_inf.sala == "rm_acampamento") ? 23 : _inf.hora;   // o acampamento é sempre noite
        var _ceu = ciclo_cores_ceu(), _luz = ciclo_luz_hora();
        global.hora = _hora;                                              // devolve a hora do jogo
        var _noite = (_luz.escuro > 0.3);
        draw_set_alpha(1);

        if (_inf.sala == "rm_casa_vila" || _inf.sala == "rm_farmacia") {
            for (var _x = 0; _x < larg; _x += 16) {
                draw_sprite_part(spr_tiles_interior, 0, 80, 0, 16, 16, _x, _chao - 16);   // <<< NOVO: parede de baixo e de cima
                for (var _y = _chao - 32; _y > -16; _y -= 16) draw_sprite_part(spr_tiles_interior, 0, 96, 0, 16, 16, _x, _y);
                draw_sprite_part(spr_tiles_interior, 0, 16 + ((_x div 16) mod 2) * 16, 0, 16, 16, _x, _chao);
            }
            if (_inf.sala == "rm_farmacia") {   // <<< NOVO
                desenhar_canto(spr_movel_estante_frascos, 0, 142, _chao - 38);
                desenhar_canto(spr_movel_gaveteiro, 0, 306, _chao - 36);
                desenhar_canto(spr_movel_cesto_ervas, 0, 344, _chao - 14);
                return;
            }
            desenhar_canto(spr_movel_lareira, (tempo div 8) mod 3, 306, _chao - 42);   // <<< NOVO
            desenhar_canto(spr_movel_vaso, 0, 344, _chao - 24);
            desenhar_canto(spr_movel_estante, 0, 142, _chao - 38);
            return;
        }

        if (string_pos("rm_masmorra", _inf.sala) == 1) {   // <<< NOVO: as duas salas da mina
            for (var _x = 0; _x < larg; _x += 16) {
                for (var _y = _chao - 16; _y > -16; _y -= 16) draw_sprite_part(spr_tiles_masmorra, 0, ((_x + _y) mod 48 == 0) ? 96 : 80, 0, 16, 16, _x, _y);
                draw_sprite_part(spr_tiles_masmorra, 0, 16 + ((_x div 16) mod 3) * 16, 0, 16, 16, _x, _chao);
            }
            desenhar_canto(spr_tocha, (tempo div 8) mod 3, 150, _chao - 30);
            desenhar_canto(spr_tocha, (tempo div 8) mod 3, 350, _chao - 30);
            desenhar_canto(spr_veio, 0, 312, _chao - 12);
            return;
        }
        if (_inf.sala == "rm_forja") {   // <<< NOVO
            for (var _x = 0; _x < larg; _x += 16) {
                draw_sprite_part(spr_tiles_interior, 0, 48, 80, 16, 16, _x, _chao - 16);   // <<< NOVO: parede de baixo e de cima
                for (var _y = _chao - 32; _y > -16; _y -= 16) draw_sprite_part(spr_tiles_interior, 0, 32, 80, 16, 16, _x, _y);
                draw_sprite_part(spr_tiles_interior, 0, 48 + ((_x div 16) mod 2) * 16, 0, 16, 16, _x, _chao);
            }
            desenhar_canto(spr_suporte_armas, 0, 150, _chao - 26);
            desenhar_canto(spr_fornalha, (tempo div 8) mod 3, 292, _chao - 52);
            desenhar_canto(spr_bigorna, 0, 344, _chao - 12);
            return;
        }

        draw_rectangle_color(0, 0, larg, _chao, _ceu[0], _ceu[0], _ceu[1], _ceu[1], false);
        if (_noite) {
            draw_set_color(c_white);
            for (var i = 0; i < 26; i++) {
                draw_set_alpha(0.35 + 0.3 * sin(tempo / 40 + i));
                draw_rectangle((i * 97) mod larg, (i * 31) mod 26, (i * 97) mod larg + 1, (i * 31) mod 26 + 1, false);
            }
            draw_set_alpha(1);
        }
        // morros ao longe
        draw_set_color(merge_color(_ceu[1], make_color_rgb(30, 50, 50), 0.6));
        for (var i = 0; i < 6; i++) draw_ellipse(i * 90 - 40, _chao - 22 - (i mod 3) * 6, i * 90 + 90, _chao + 30, false);
        for (var _x = 0; _x < larg; _x += 16) desenhar_canto(spr_grama, 0, _x, _chao - 2);

        if (_inf.sala == "rm_acampamento") {
            // <<< NOVO: a praia. Mar atrás, reflexo da lua, areia na frente
            draw_rectangle_color(0, _chao - 24, larg, _chao, make_color_rgb(43, 123, 168), make_color_rgb(43, 123, 168), make_color_rgb(98, 192, 204), make_color_rgb(98, 192, 204), false);
            draw_set_color(make_color_rgb(255, 250, 220));
            for (var i = 0; i < 6; i++) {
                var _rl = 5 + i * 2 + 3 * sin(tempo / 25 + i * 2);
                draw_rectangle(230 - _rl, _chao - 23 + i * 4, 230 + _rl, _chao - 23 + i * 4, false);
            }
            draw_set_color(make_color_rgb(228, 203, 148));
            draw_rectangle(0, _chao - 1, larg, alt, false);
            draw_set_color(make_color_rgb(244, 251, 248));
            draw_rectangle(0, _chao - 2, larg, _chao - 1, false);
            desenhar_canto(spr_coqueiro, 0, 100, _chao - 42);
            desenhar_canto(spr_coqueiro, 1, 376, _chao - 42);
            desenhar_canto(spr_barraca_acampamento, 0, 136, _chao - 34);
            desenhar_canto(spr_barraca_acampamento, 1, 324, _chao - 34);
        } else if (_inf.sala == "rm_vila2") {   // <<< NOVO
            desenhar_canto(spr_casa_verde, _noite, 126, _chao - 60);
            desenhar_canto(spr_poco, 0, 206, _chao - 36);
            desenhar_canto(spr_barraca, 0, 282, _chao - 32);
            desenhar_canto(spr_casa_azul, _noite, 322, _chao - 60);
            desenhar_canto(spr_arvore, 0, 404 - 8, _chao - 35);
        } else if (_inf.sala == "rm_vila") {
            desenhar_canto(spr_arvore, 0, 118 - 8, _chao - 35);
            desenhar_canto(spr_forja, _noite, 134, _chao - 60);
            desenhar_canto(spr_casa,  _noite, 300, _chao - 60);
            desenhar_canto(spr_arvore, 1, 382 - 8, _chao - 35);
            desenhar_canto(spr_arvore, 0, 400 - 8, _chao - 35);
        } else {
            for (var i = 0; i < 8; i++) desenhar_canto(spr_arvore, i mod 2, 20 + i * 55 - 8, _chao - 35);
        }

        // luz da hora: multiplica o desenho, igual ao mapa
        gpu_set_blendmode_ext(bm_dest_colour, bm_zero);
        draw_set_color(merge_color(_luz.cor, c_white, 0.25));
        draw_rectangle(0, 0, larg, alt, false);
        gpu_set_blendmode(bm_normal);

        if (_inf.sala == "rm_acampamento") {
            desenhar_canto(spr_fogueira, (tempo div 8) mod 4, 296, _chao - 12);
            gpu_set_blendmode(bm_add);
            draw_set_alpha(0.5);
            draw_circle_color(304, _chao - 5, 46 + sin(tempo / 8) * 2, make_color_rgb(190, 100, 40), c_black, false);
            gpu_set_blendmode(bm_normal);
            draw_set_alpha(1);
        }
    };

    // Uma faixa inteira (as posições são contadas do canto dela)
    faixa = function(_i) {
        var _inf = infos[_i], _s = brilho[_i], _cy = alt / 2;
        var _dourado = make_color_rgb(255, 224, 160), _claro = make_color_rgb(225, 220, 235);

        if (_inf == undefined) {
            draw_set_halign(fa_center);
            draw_set_color(merge_color(make_color_rgb(110, 105, 125), _dourado, _s));
            var _txt = ocupado(_i) ? "Save danificado" : ((modo == "salvar" || pode_novo) ? "Nova jornada" : "Vazio");
            titulo(larg / 2, _cy, _txt, 0.5);
            return;
        }

        cenario(_inf);
        // o grupo em pé no cenário, andando quando a faixa está selecionada
        for (var i = array_length(_inf.grupo) - 1; i >= 0; i--) {
            desenhar_personagem(_inf.grupo[i], 194 + i * 20, alt - 38, DIR.BAIXO, (_i == sel) ? tempo / 10 : 0, 2);
        }
        // bordas escuras: o cenário some para os lados e os textos ficam legíveis
        escurecer(0, 0, 160, alt, 0.92, 0.82);  escurecer(160, 0, 215, alt, 0.82, 0);
        escurecer(262, 0, 310, alt, 0, 0.78);   escurecer(310, 0, larg, alt, 0.78, 0.92);
        draw_set_alpha(0.45 * (1 - _s));        // as outras faixas ficam mais apagadas
        draw_set_color(c_black);
        draw_rectangle(0, 0, larg, alt, false);
        draw_set_alpha(1);

        if (pergunta != undefined && pergunta.slot == _i) return;   // a confirmação ocupa o lugar dos textos

        // esquerda: quem é
        draw_set_halign(fa_left);
        draw_set_color(merge_color(_claro, _dourado, _s));
        titulo(44, _cy - 10, _inf.nome, 0.5, 150);
        draw_set_color(_claro);
        texto_ajustado(44, _cy + 11, _inf.descricao, 150);

        // direita: onde está e quanto da história já fez
        draw_set_halign(fa_right);
        draw_set_color(_claro);
        titulo(larg - 12, _cy - 10, _inf.local, 0.38, 130);
        draw_set_color(_dourado);
        draw_text(larg - 12, _cy + 11, string(_inf.progresso) + "%");
        draw_set_color(_claro);
        draw_text(larg - 52, _cy + 11, _inf.tempo);
    };

    draw = function() {
        var _dourado = make_color_rgb(255, 224, 160);
        var _cinza   = make_color_rgb(170, 165, 185);
        var _escuro  = make_color_rgb(115, 110, 130);
        var _verm    = make_color_rgb(235, 110, 95);

        // fundo: quase preto, com poeira de luz subindo devagar
        draw_set_alpha(1); draw_set_color(make_color_rgb(8, 7, 14));
        draw_rectangle(0, 0, GUI_W, GUI_H, false);
        ui_estampa(0, 0, GUI_W, GUI_H, 0.7);   // <<< NOVO
        ui_degrade(0, 0, GUI_W, GUI_H / 2, make_color_rgb(70, 44, 96), 0.35, 0.35, 0, 0);
        draw_set_color(_dourado);
        for (var i = 0; i < 24; i++) {
            draw_set_alpha(0.12 + 0.1 * sin(tempo / 50 + i * 2));
            var _px = (i * 173) mod GUI_W + sin(tempo / 90 + i) * 10;
            var _py = GUI_H - ((i * 67 + tempo * (0.15 + (i mod 4) * 0.05)) mod GUI_H);
            draw_circle(_px, _py, 1 + (i mod 3) * 0.5, false);
        }
        draw_set_alpha(1);

        // título
        draw_set_halign(fa_center); draw_set_valign(fa_middle);
        draw_set_color(_dourado);
        titulo(GUI_W / 2, 24, (modo == "salvar") ? "Salvar jornada" : "Escolha sua jornada", 0.7);
        enfeite(GUI_W / 2, 45, -1, 150, _dourado, 0.8);
        enfeite(GUI_W / 2, 45,  1, 150, _dourado, 0.8);

        for (var i = 0; i < SAVE_SLOTS; i++) {
            var _r = card_rect(i), _s = brilho[i], _cy = (_r[1] + _r[3]) / 2;
            var _entra = clamp((tempo - i * 5) / 18, 0, 1);      // as faixas aparecem uma depois da outra
            if (_entra <= 0) continue;

            // desenha a faixa numa imagem à parte: assim nada vaza para fora dela
            if (!surface_exists(global.sup_slot)) global.sup_slot = surface_create(larg * 2, 128);
            surface_set_target(global.sup_slot);
            draw_clear(make_color_rgb(14, 12, 20));
            matrix_set(matrix_world, matrix_build(0, 0, 0, 0, 0, 0, 2, 2, 1));   // o dobro do tamanho: texto nítido
            draw_set_valign(fa_middle);
            faixa(i);
            matrix_set(matrix_world, matrix_build_identity());
            surface_reset_target();
            draw_surface_part_ext(global.sup_slot, 0, 0, larg * 2, alt * 2, _r[0], _r[1], 0.5, 0.5, c_white, _entra);

            // filetes em cima e embaixo
            ui_moldura(UI.FILETE, _r[0] - 3, _r[1] - 3, _r[2] + 3, _r[3] + 3, _entra, merge_color(make_color_rgb(96, 88, 116), c_white, _s));   // <<< NOVO: moldura
            draw_set_alpha(_entra * (0.35 + 0.65 * _s));
            draw_set_color(merge_color(_escuro, _dourado, _s));

            // número, e a marca do slot em uso
            draw_set_halign(fa_center);
            titulo(_r[0] + 22, _cy, string(i + 1), 0.55);
            draw_set_alpha(1);

            // enfeites dos lados da faixa selecionada
            if (_s > 0.05 && coluna == 0) {
                var _b = 14 + sin(tempo / 18) * 2;
                enfeite(_r[0] - _b, _cy, -1, 40, _dourado, _s * _entra);
                if (!ocupado(i)) enfeite(_r[2] + _b, _cy, 1, 40, _dourado, _s * _entra);
            }

            // Apagar
            if (ocupado(i) && pergunta == undefined) {
                var _l = lixo_rect(i), _q = (sel == i && coluna == 1);
                draw_set_alpha(_entra * (_q ? 1 : 0.35 + 0.35 * _s));
                draw_set_color(_q ? _verm : _cinza);
                draw_text((_l[0] + _l[2]) / 2, _cy, "Apagar");
                draw_set_alpha(1);
                if (_q) { enfeite(_l[0] - 2, _cy, -1, 14, _verm, 1); enfeite(_l[2] + 2, _cy, 1, 14, _verm, 1); }
            }
        }

        // confirmação dentro da faixa
        if (pergunta != undefined) {
            var _r = card_rect(pergunta.slot), _cy = (_r[1] + _r[3]) / 2;
            var _cor = (pergunta.acao == "apagar") ? _verm : _dourado;
            draw_set_alpha(0.8); draw_set_color(c_black);
            draw_rectangle(_r[0] + 40, _r[1] + 1, _r[2], _r[3] - 1, false);
            draw_set_alpha(1);
            draw_set_halign(fa_left);
            draw_set_color(_cor);
            titulo(_r[0] + 48, _cy - 9, pergunta.texto, 0.5, 210);
            draw_set_color(_cinza);
            draw_text(_r[0] + 48, _cy + 13, "Isso não pode ser desfeito.");
            draw_set_halign(fa_center);
            var _ops = ["Sim", "Não"];
            for (var i = 0; i < 2; i++) {
                var _p = perg_rect(i), _q = (i == pergunta.sel), _mx = (_p[0] + _p[2]) / 2;
                draw_set_color(_q ? _cor : _cinza);
                titulo(_mx, _cy, _ops[i], 0.5);
                if (_q) { enfeite(_mx - 30, _cy, -1, 14, _cor, 1); enfeite(_mx + 30, _cy, 1, 14, _cor, 1); }
            }
        }

        // Voltar
        var _v = voltar_rect(), _sv = (sel == SAVE_SLOTS), _vy = (_v[1] + _v[3]) / 2;
        draw_set_halign(fa_center);
        draw_set_color(_sv ? _dourado : _cinza);
        titulo(GUI_W / 2, _vy, "Voltar", 0.45);
        if (_sv) { enfeite(GUI_W / 2 - 44, _vy, -1, 40, _dourado, 1); enfeite(GUI_W / 2 + 44, _vy, 1, 40, _dourado, 1); }

        // rodapé: mensagem, detalhes do slot selecionado ou dica
        var _rodape = tecla_da_acao("confirmar") + ": escolher   -   Esc: voltar";
        draw_set_color(_escuro);
        if (msg_t > 0) {
            _rodape = mensagem;
            draw_set_color(make_color_rgb(150, 220, 150));
            draw_set_alpha(min(1, msg_t / 30));
        } else if (sel < SAVE_SLOTS && infos[sel] != undefined) {
            var _f = infos[sel];
            _rodape = _f.capitulo + "   -   " + _f.dificuldade + "   -   Salvo em " + _f.data;
            if (sel == global.slot_atual && modo == "salvar") _rodape = "Slot em uso   -   " + _rodape;
        }
        texto_ajustado(GUI_W / 2, 348, _rodape, GUI_W - 40);

        draw_set_alpha(1);
        draw_set_halign(fa_left); draw_set_valign(fa_top); draw_set_color(c_white);
    };
}
