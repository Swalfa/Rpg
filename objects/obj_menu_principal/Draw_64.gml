/// obj_menu_principal — Draw GUI
var _dourado = make_color_rgb(255, 220, 140);
var _cinza   = make_color_rgb(180, 175, 195);
var _t       = tempo;

// =====================================================================
//  CENÁRIO: céu ao entardecer, estrelas, lua, montanhas e castelo
// =====================================================================
draw_rectangle_color(0, 0, GUI_W, 230,
    make_color_rgb(20, 18, 48), make_color_rgb(20, 18, 48),
    make_color_rgb(150, 70, 80), make_color_rgb(150, 70, 80), false);

for (var i = 0; i < array_length(estrelas); i++) {
    var _e = estrelas[i];
    draw_set_alpha(0.4 + 0.6 * abs(sin(_t / 40 + _e.fase)));
    draw_set_color(c_white);
    draw_rectangle(_e.x, _e.y, _e.x + _e.tam - 1, _e.y + _e.tam - 1, false);
}
draw_set_alpha(1);

// lua
draw_set_color(make_color_rgb(250, 240, 200));
draw_circle(520, 60, 26, false);
draw_set_color(make_color_rgb(225, 215, 175));
draw_circle(512, 54, 5, false);
draw_circle(530, 70, 3, false);

// montanhas ao fundo
draw_set_color(make_color_rgb(55, 40, 75));
draw_triangle(-40, 260, 120, 120, 280, 260, false);
draw_triangle(160, 260, 330, 105, 500, 260, false);
draw_triangle(400, 260, 560, 140, 720, 260, false);
draw_set_color(make_color_rgb(230, 225, 240));   // neve nos picos
draw_triangle(120, 120, 104, 140, 136, 140, false);
draw_triangle(330, 105, 312, 126, 348, 126, false);

// colina com castelo
draw_set_color(make_color_rgb(30, 28, 45));
draw_ellipse(360, 205, 700, 330, false);
var _cx = 500, _cy = 205;
draw_rectangle(_cx - 50, _cy - 30, _cx + 50, _cy + 10, false);           // muralha
draw_rectangle(_cx - 62, _cy - 60, _cx - 40, _cy + 10, false);           // torre esq.
draw_rectangle(_cx + 40, _cy - 60, _cx + 62, _cy + 10, false);           // torre dir.
draw_rectangle(_cx - 12, _cy - 80, _cx + 12, _cy - 20, false);           // torre central
for (var i = 0; i < 5; i++) {                                            // ameias
    draw_rectangle(_cx - 50 + i * 22, _cy - 36, _cx - 42 + i * 22, _cy - 30, false);
}
draw_triangle(_cx - 66, _cy - 60, _cx - 36, _cy - 60, _cx - 51, _cy - 82, false);
draw_triangle(_cx + 36, _cy - 60, _cx + 66, _cy - 60, _cx + 51, _cy - 82, false);
draw_triangle(_cx - 16, _cy - 80, _cx + 16, _cy - 80, _cx, _cy - 104, false);
// janelas acesas piscando
draw_set_color(make_color_rgb(255, 200, 90));
draw_set_alpha(0.7 + 0.3 * sin(_t / 25));
draw_rectangle(_cx - 4, _cy - 62, _cx + 3, _cy - 54, false);
draw_rectangle(_cx - 54, _cy - 46, _cx - 48, _cy - 40, false);
draw_rectangle(_cx + 48, _cy - 46, _cx + 54, _cy - 40, false);
draw_set_alpha(1);
// bandeira
draw_set_color(make_color_rgb(190, 50, 50));
var _ond = sin(_t / 10) * 2;
draw_triangle(_cx, _cy - 116, _cx, _cy - 106, _cx + 14, _cy - 111 + _ond, false);
draw_set_color(make_color_rgb(30, 28, 45));
draw_line(_cx, _cy - 104, _cx, _cy - 118);

// chão
draw_set_color(make_color_rgb(45, 70, 45));
draw_rectangle(0, 300, GUI_W, GUI_H, false);
draw_set_color(make_color_rgb(140, 110, 70));
draw_rectangle(0, 318, GUI_W, 336, false);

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
var _grande = (tela == "principal" || tela == "creditos");
if (tela == "slots") _grande = false;                    // <<< NOVO: título pequeno na tela de slots
var _ty = _grande ? 64 + sin(_t / 50) * 3 : 28;
usar_fonte_titulo();
draw_set_color(make_color_rgb(40, 20, 10));
draw_text(GUI_W / 2 + 3, _ty + 3, NOME_JOGO);
draw_set_color(_dourado);
draw_text(GUI_W / 2, _ty, NOME_JOGO);
usar_fonte();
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
            draw_set_color(_escolhido ? _dourado : _cinza);
            draw_text(GUI_W / 2, _y, opcoes[i]);
            if (_escolhido) {
                var _off = 70 + sin(_t / 8) * 3;
                draw_text(GUI_W / 2 - _off, _y, ">");
                draw_text(GUI_W / 2 + _off, _y, "<");
            }
        }
        draw_set_halign(fa_left);
        draw_set_color(_cinza);
        draw_text(10, GUI_H - 12, VERSAO_JOGO);
        draw_set_halign(fa_right);
        draw_text(GUI_W - 10, GUI_H - 12, _ok + " ou clique: confirmar");
        if (opcoes[sel] == "Continuar" && resumo_save != "") {
            draw_set_halign(fa_center);
            var _ry = 158 + _n * 26;                                          // <<< NOVO: logo abaixo da caixa
            draw_set_color(c_black);
            draw_text(GUI_W / 2 + 1, _ry + 1, resumo_save);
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
    case "nome":
    case "teclado":
        // prévia do personagem
        desenhar_caixa(40, 56, 230, 300);
        draw_set_color(make_color_rgb(20, 16, 28));
        draw_ellipse(75, 206, 195, 226, false);
        var _giros = [DIR.BAIXO, DIR.ESQUERDA, DIR.CIMA, DIR.DIREITA];
        desenhar_personagem(preview, 135 - 72, 70, _giros[(_t div 90) mod 4], _t / 20, 9);
        draw_set_halign(fa_center);
        draw_set_color(_dourado);
        draw_text(135, 246, preview.nome);
        draw_set_color(_cinza);
        draw_text(135, 268, global.racas[$ preview.raca].nome + " " + global.classes[$ preview.classe].nome);

        // opções
        desenhar_caixa(244, 56, 600, 232);
        for (var i = 0; i < array_length(linhas_criar); i++) {
            var _rot = linhas_criar[i];
            var _y = 74 + i * 22;
            var _s = (i == linha_criar);
            draw_set_color(_s ? _dourado : _cinza);

            if (_rot == "Continuar" || _rot == "Voltar") {
                draw_set_halign(fa_center);
                draw_text(422, _y, _s ? "> " + _rot + " <" : _rot);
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
                case "Cabelo":      _v = nomes_cabelo[criar.cabelo]; break;
                case "Tom de pele": _v = nomes_pele[criar.pele]; break;
            }
            draw_set_halign(fa_center);
            draw_text(515, _y, _v);
            if (_s && _rot != "Nome") {
                draw_text(448, _y, "<");
                draw_text(582, _y, ">");
            }

            // amostra de cor do cabelo
            if (_rot == "Cabelo") {
                var _cor = cores_cabelo[criar.cabelo] ?? global.racas[$ lista_racas[criar.raca]].cor_cabelo;
                var _sx = 515 - string_width(_v) / 2 - 18;
                draw_set_color(_cor);
                draw_rectangle(_sx, _y - 5, _sx + 10, _y + 5, false);
                draw_set_color(c_white);
                draw_rectangle(_sx, _y - 5, _sx + 10, _y + 5, true);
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
            draw_text(135, 322, "Esq./Dir. ou setas: mudar");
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
                draw_set_color(_dourado);
                draw_roundrect_ext(_x1 - 2, _y1 - 2, _x1 + 182, _y1 + 216, 14, 14, true);
            }
            draw_set_valign(fa_top);
            draw_set_halign(fa_center);
            draw_set_color(_s ? _dourado : _cinza);
            draw_text(_x1 + 90, _y1 + 14, _d.nome);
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
            var _linha = creditos[i];
            if (string_char_at(_linha, 1) == "#") {
                draw_set_color(_dourado);
                draw_text(GUI_W / 2, _y, string_delete(_linha, 1, 1));
            } else {
                draw_set_color(c_white);
                draw_text(GUI_W / 2, _y, _linha);
            }
        }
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