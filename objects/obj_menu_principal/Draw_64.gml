/// obj_menu_principal — Draw GUI
var _dourado = make_color_rgb(255, 220, 140);
var _cinza   = make_color_rgb(180, 175, 195);
var _t       = tempo;

// =====================================================================
//  CENÁRIO: céu ao entardecer, estrelas, lua, montanhas e castelo
// =====================================================================
// <<< NOVO: o cenário é uma imagem (spr_fundo_menu, 320x180) no dobro do tamanho; só o que se mexe é código
desenhar_canto(spr_fundo_menu, 0, 0, 0, 2);
for (var i = 0; i < array_length(estrelas); i++) {
    var _e = estrelas[i];
    if (_e.y > 110 || point_distance(_e.x, _e.y, 516, 64) < 50) continue;   // nem no pôr do sol, nem na frente da lua
    draw_set_alpha(0.3 + 0.6 * abs(sin(_t / 40 + _e.fase)));
    draw_set_color(c_white);
    draw_rectangle(_e.x, _e.y, _e.x + _e.tam - 1, _e.y + _e.tam - 1, false);
}
draw_set_alpha(1);
// janelas do castelo: um brilho que pulsa, cada uma no seu tempo
gpu_set_blendmode(bm_add);
var _janelas = [[500, 171], [437, 183], [565, 183], [467, 199], [535, 199], [419, 223], [583, 223]];
for (var i = 0; i < array_length(_janelas); i++) {
    draw_set_alpha(0.45 + 0.2 * sin(_t / 25 + i * 1.7));
    draw_circle_color(_janelas[i][0], _janelas[i][1], 13, make_color_rgb(190, 110, 40), c_black, false);
}
gpu_set_blendmode(bm_normal);
draw_set_alpha(1);
// bandeira na torre mais alta
draw_set_color(make_color_rgb(208, 60, 60));
var _ond = sin(_t / 10) * 2;
draw_triangle(502, 88, 502, 100, 522, 94 + _ond, false);
// vaga-lumes na grama
for (var i = 0; i < 14; i++) {
    draw_set_alpha(max(0, sin(_t / 30 + i * 2.3)) * 0.8);
    draw_set_color(make_color_rgb(230, 255, 150));
    draw_circle((i * 137 + sin(_t / 60 + i) * 14) mod GUI_W, 296 + (i * 29) mod 56 + cos(_t / 45 + i) * 5, 1, false);
}
draw_set_alpha(1);

// aventureiros caminhando
var _vao = GUI_W + 360;
for (var i = 0; i < array_length(desfile); i++) {
    var _px = ((_t * 0.6 + i * 52) mod _vao) - 120;
    desenhar_personagem(desfile[i], _px, 282, DIR.DIREITA, _t / 12, 3);
}

// =====================================================================
//  TÍTULO (grande no menu principal, menor nas outras telas)
// =====================================================================
draw_set_halign(fa_center);
draw_set_valign(fa_middle);
var _grande = (tela == "principal");   // <<< NOVO
if (tela == "slots") _grande = false;                    // <<< NOVO: título pequeno na tela de slots
var _ty = _grande ? 64 + sin(_t / 50) * 3 : 28;
if (tela != "creditos") {   // <<< NOVO: nos créditos o título atrapalhava a leitura dos nomes
    usar_fonte_titulo();
    draw_set_color(make_color_rgb(40, 20, 10));
    draw_text(GUI_W / 2 + 3, _ty + 3, NOME_JOGO);
    draw_set_color(_dourado);
    draw_text(GUI_W / 2, _ty, NOME_JOGO);
}
usar_fonte();
if (_grande) ui_ornamento(GUI_W / 2, _ty + 52, 300);   // <<< NOVO
if (_grande) {
    draw_set_color(make_color_rgb(235, 225, 210));
    draw_text(GUI_W / 2, _ty + 34, SUBTITULO_JOGO);
}

var _ok  = tecla_da_acao("confirmar");
var _vol = tecla_da_acao("voltar");

// =====================================================================
//  PAINÉIS
// =====================================================================
switch (tela) {
    // -----------------------------------------------------------------
    case "principal":
        var _n = array_length(opcoes);
        desenhar_caixa(GUI_W / 2 - 95, 128, GUI_W / 2 + 95, 142 + _n * 26);   // <<< NOVO (26)
        for (var i = 0; i < _n; i++) {
            var _y = 148 + i * 26;                                            // <<< NOVO (26)
            var _escolhido = (i == sel);
            if (_escolhido) {                                                 // <<< NOVO: placa e setas
                ui_moldura(UI.PLACA, GUI_W / 2 - 82, _y - 12, GUI_W / 2 + 82, _y + 12);
                ui_seta(GUI_W / 2 - 71, _y, 1);
                ui_seta(GUI_W / 2 + 71, _y, -1);
            }
            draw_set_color(_escolhido ? _dourado : _cinza);
            draw_text(GUI_W / 2, _y, opcoes[i]);
        }
        draw_set_halign(fa_left);
        draw_set_color(_cinza);
        draw_text(10, GUI_H - 12, VERSAO_JOGO);
        draw_set_halign(fa_right);
        draw_text(GUI_W - 10, GUI_H - 12, _ok + " ou clique: confirmar");
        if (opcoes[sel] == "Continuar" && resumo_save != "") {
            draw_set_halign(fa_center);
            var _ry = 158 + _n * 26;                                          // <<< NOVO: logo abaixo da caixa
            var _rw = string_width(resumo_save) / 2 + 16;
            ui_moldura(UI.PLACA, GUI_W / 2 - _rw, _ry - 11, GUI_W / 2 + _rw, _ry + 11);   // <<< NOVO
            draw_set_color(_dourado);
            draw_text(GUI_W / 2, _ry, resumo_save);
        }
    break;

    // -----------------------------------------------------------------
    case "slots":                                                             // <<< NOVO
        slots_ui.draw();
        draw_set_halign(fa_center);
        draw_set_valign(fa_middle);
    break;

    // -----------------------------------------------------------------
    case "config":
        desenhar_caixa(50, 56, GUI_W - 50, 352);
        cfg_ui.draw();
        draw_set_halign(fa_center);
        draw_set_valign(fa_middle);
    break;

    // -----------------------------------------------------------------
    case "criar":
    case "aparencia":   // <<< NOVO
    case "nome":
    case "teclado":
        // prévia do personagem
        desenhar_caixa(40, 56, 230, 300);
        ui_pedestal(135, 212, 62);                                            // <<< NOVO
        var _giros = [DIR.BAIXO, DIR.ESQUERDA, DIR.CIMA, DIR.DIREITA];
        desenhar_personagem(preview, 135 - 48, 118, _giros[(_t div 90) mod 4], _t / 20, 6);   // <<< NOVO
        draw_set_halign(fa_center);
        draw_set_color(_dourado);
        draw_text(135, 246, preview.nome);
        draw_set_color(_cinza);
        draw_text(135, 268, global.racas[$ preview.raca].nome + " " + global.classes[$ preview.classe].nome);

        // <<< NOVO: tela "Mudar aparência": a tabela inteira, de cima a baixo
        if (tela == "aparencia") {
            desenhar_caixa(244, 56, 600, 352);
            var _nv = array_length(visual_tab);
            for (var i = 0; i < _nv + 2; i++) {
                var _y = 70 + i * 19, _s = (i == linha_visual);
                if (_s) ui_selecao(252, _y - 9, 592, _y + 9);
                draw_set_color(_s ? _dourado : _cinza);
                if (i >= _nv) {
                    var _b = (i == _nv) ? "Sortear tudo" : "Pronto";
                    draw_set_halign(fa_center);
                    draw_text(422, _y, _b);
                    if (_s) { ui_seta(356, _y, 1); ui_seta(488, _y, -1); }
                    continue;
                }
                var _t2 = visual_tab[i];
                draw_set_halign(fa_left);
                draw_text(262, _y, _t2.rot);
                draw_set_halign(fa_center);
                draw_text(500, _y, _t2.nomes[visual_i[i]]);
                if (_s) { ui_seta(416, _y, -1); ui_seta(584, _y, 1); }
                if (_t2.cor) {                                   // quadradinho com a cor
                    var _qx = 500 - string_width(_t2.nomes[visual_i[i]]) / 2 - 16;
                    draw_set_color(visual_cor(preview, _t2.campo));
                    draw_rectangle(_qx, _y - 5, _qx + 10, _y + 5, false);
                    draw_set_color(c_white);
                    draw_rectangle(_qx, _y - 5, _qx + 10, _y + 5, true);
                }
            }
            desenhar_caixa(40, 308, 230, 352);
            draw_set_halign(fa_center);
            draw_set_color(_cinza);
            texto_ajustado(135, 322, "Esq./Dir. ou setas: mudar", 172);
            draw_text(135, 338, "Esc: pronto");
            break;
        }

        // opções
        desenhar_caixa(244, 56, 600, 232);
        for (var i = 0; i < array_length(linhas_criar); i++) {
            var _rot = linhas_criar[i];
            var _y = 74 + i * 22;
            var _s = (i == linha_criar);
            if (_s) ui_selecao(252, _y - 10, 592, _y + 10);                   // <<< NOVO
            draw_set_color(_s ? _dourado : _cinza);

            if (_rot != "Nome" && _rot != "Raça" && _rot != "Classe") {   // <<< NOVO: botões
                draw_set_halign(fa_center);
                draw_text(422, _y, _rot);
                var _lb = string_width(_rot) / 2 + 14;   // <<< NOVO
                if (_s) { ui_seta(422 - _lb, _y, 1); ui_seta(422 + _lb, _y, -1); }
                continue;
            }
            draw_set_halign(fa_left);
            draw_text(262, _y, _rot);

            var _v = "";
            switch (_rot) {
                case "Nome":
                    if (tela == "nome") _v = criar.nome + (((_t div 20) mod 2 == 0) ? "_" : " ");
                    else _v = (criar.nome == "") ? "(Herói)" : criar.nome;
                break;
                case "Raça":        _v = global.racas[$ lista_racas[criar.raca]].nome; break;
                case "Classe":      _v = global.classes[$ global.lista_classes[criar.classe]].nome; break;
            }
            draw_set_halign(fa_center);
            draw_text(515, _y, _v);
            if (_s && _rot != "Nome") {
                ui_seta(448, _y, -1);
                ui_seta(582, _y, 1);
            }

        }

        // informações da raça, classe e status
        desenhar_caixa(244, 240, 600, 352);
        draw_set_halign(fa_left);
        draw_set_valign(fa_top);
        var _r  = global.racas[$ preview.raca];
        var _cl = global.classes[$ preview.classe];
        var _iy = 248;
        var _l1 = _r.nome + " - " + _r.desc;
        draw_set_color(c_white);
        draw_text_ext(258, _iy, _l1, 15, 328);
        _iy += string_height_ext(_l1, 15, 328) + 3;
        draw_set_color(_dourado);
        texto_ajustado(258, _iy, "Habilidades: " + habilidades_texto(preview), 328);   // <<< NOVO
        _iy += 18;
        var _l2 = _cl.nome + " - " + _cl.desc;
        draw_set_color(c_white);
        draw_text_ext(258, _iy, _l2, 15, 328);
        draw_set_color(make_color_rgb(150, 220, 150));
        draw_text(258, 330, "Vida " + string(preview.stat("vida_max")) +
                            "   Atq " + string(preview.stat("ataque")) +
                            "   Def " + string(preview.stat("defesa")) +
                            "   Mag " + string(preview.stat("magia")) +
                            "   Agi " + string(preview.stat("agilidade")));
        draw_set_valign(fa_middle);

        // dica
        desenhar_caixa(40, 308, 230, 352);
        draw_set_halign(fa_center);
        draw_set_color(_cinza);
        if (tela == "nome") {
            draw_text(135, 322, "Digite o nome");
            draw_text(135, 338, "Enter: confirmar");
        } else {
            texto_ajustado(135, 322, "Esq./Dir. ou setas: mudar", 172);
            draw_text(135, 338, _ok + ": escolher");
        }
    break;

    // -----------------------------------------------------------------
    case "dificuldade":
        draw_set_halign(fa_center);
        draw_set_color(c_white);
        draw_text(GUI_W / 2, 66, "Escolha a dificuldade");
        var _qtd = array_length(global.dificuldades);
        for (var i = 0; i < _qtd; i++) {
            var _d   = global.dificuldades[i];
            var _s   = (i == dif_sel);
            var _x1  = 35 + i * 195;
            var _y1  = 86 - (_s ? 6 : 0);
            desenhar_caixa(_x1, _y1, _x1 + 180, _y1 + 214);
            if (_s) {
                ui_moldura(UI.BRILHO, _x1 - 5, _y1 - 5, _x1 + 185, _y1 + 219);   // <<< NOVO
            }
            draw_set_valign(fa_top);
            draw_set_halign(fa_center);
            draw_set_color(_s ? _dourado : _cinza);
            draw_text(_x1 + 90, _y1 + 12, _d.nome);
            ui_ornamento(_x1 + 90, _y1 + 32, 150);                            // <<< NOVO
            draw_set_color(c_white);
            draw_text_ext(_x1 + 90, _y1 + 40, _d.desc, 16, 156);

            draw_set_halign(fa_left);
            draw_set_color(_cinza);
            var _ly = _y1 + 112;
            var _fuga = (_d.fuga > 0) ? "mais fácil" : ((_d.fuga < 0) ? "mais difícil" : "normal");
            draw_text(_x1 + 14, _ly,      "Vida inimiga: "  + string(round(_d.vida_inimigo * 100)) + "%");
            draw_text(_x1 + 14, _ly + 20, "Dano inimigo: "  + string(round(_d.dano_inimigo * 100)) + "%");
            draw_text(_x1 + 14, _ly + 40, "XP e ouro: "     + string(round(_d.recompensa * 100)) + "%");
            draw_text(_x1 + 14, _ly + 60, "Fugir: " + _fuga);
            draw_set_valign(fa_middle);
        }
        desenhar_caixa(GUI_W / 2 - 200, 316, GUI_W / 2 + 200, 344);
        draw_set_halign(fa_center);
        draw_set_color(_cinza);
        draw_text(GUI_W / 2, 330, _ok + " ou clique: começar a aventura  -  " + _vol + ": voltar");
    break;

    // -----------------------------------------------------------------
    case "creditos":
        draw_set_alpha(0.75);
        draw_set_color(c_black);
        draw_rectangle(0, 0, GUI_W, GUI_H, false);
        draw_set_alpha(1);
        draw_set_halign(fa_center);
        for (var i = 0; i < array_length(creditos); i++) {
            var _y = creditos_y + i * 22;
            if (_y < -20 || _y > GUI_H + 20) continue;
            // <<< NOVO: aparece aos poucos embaixo (antes do aviso) e some aos poucos em cima
            draw_set_alpha(clamp((GUI_H - 32 - _y) / 30, 0, 1) * clamp(_y / 30, 0, 1));
            var _linha = creditos[i];
            if (string_char_at(_linha, 1) == "#") {
                draw_set_color(_dourado);
                draw_text(GUI_W / 2, _y, string_delete(_linha, 1, 1));
            } else {
                draw_set_color(c_white);
                draw_text(GUI_W / 2, _y, _linha);
            }
        }
        draw_set_alpha(1);   // <<< NOVO
        draw_set_color(_cinza);
        draw_text(GUI_W / 2, GUI_H - 12, "Segure " + _ok + " ou o mouse para acelerar  -  " + _vol + " para voltar");
    break;
}

// teclado virtual por cima de tudo
if (tela == "teclado" && teclado_v != undefined) teclado_v.draw(GUI_W / 2, 70);

// fade de entrada/saída
if (fade > 0) {
    draw_set_alpha(fade);
    draw_set_color(c_black);
    draw_rectangle(0, 0, GUI_W, GUI_H, false);
    draw_set_alpha(1);
}

draw_set_halign(fa_left);
draw_set_valign(fa_top);
draw_set_color(c_white);