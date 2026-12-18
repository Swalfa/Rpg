// =====================================================================
//  scr_teclado_virtual  —  teclado na tela para digitar com o controle
//  (também funciona com mouse e com as setas do teclado)
//
//  Uso:   tv = new TecladoVirtual("Herói", 12);
//         Step:      var _r = tv.step();   // "ok", "cancelar" ou undefined
//         Draw GUI:  tv.draw(x_centro, y_topo);
//         Texto:     tv.texto
//
//  Controle:  D-pad/analógico movem  ·  A/Cruz digita  ·  B/Círculo apaga
//             Y/Triângulo maiúsc./minúsc.  ·  Start/Options confirma
// =====================================================================

function TecladoVirtual(_texto, _max) constructor {
    texto  = _texto;
    maximo = _max;
    maiusc = true;
    lin    = 0;
    col    = 0;
    espera = 6;     // ignora o botão que abriu o teclado

    // 4 linhas de letras (10 colunas) + 1 linha de comandos
    letras_mai = ["ABCDEFGHIJ", "KLMNOPQRST", "UVWXYZÇÃÕÉ", "ÁÂÊÍÓÔÚÀ-'"];
    letras_min = ["abcdefghij", "klmnopqrst", "uvwxyzçãõé", "áâêíóôúà-'"];
    // linha de comandos: [texto, colunas que ocupa, id]
    comandos = [["Aa", 2, "maiusc"], ["Espaço", 3, "espaco"], ["Apagar", 2, "apagar"], ["OK", 3, "ok"]];

    tecla_w = 34; tecla_h = 28; gap = 4;
    ox = 0; oy = 0;   // posição na tela (definida no draw)

    static colunas = function() { return 10; };
    static linhas  = function() { return 5; };

    // Qual comando fica na coluna c da última linha
    static comando_em = function(_c) {
        var _acc = 0;
        for (var i = 0; i < array_length(comandos); i++) {
            _acc += comandos[i][1];
            if (_c < _acc) return i;
        }
        return array_length(comandos) - 1;
    };
    static comando_col_inicio = function(_i) {
        var _acc = 0;
        for (var k = 0; k < _i; k++) _acc += comandos[k][1];
        return _acc;
    };

    static tecla_rect = function(_l, _c) {
        if (_l < 4) {
            var _x = ox + _c * (tecla_w + gap), _y = oy + _l * (tecla_h + gap);
            return [_x, _y, _x + tecla_w, _y + tecla_h];
        }
        var _i  = comando_em(_c);
        var _c0 = comando_col_inicio(_i);
        var _x  = ox + _c0 * (tecla_w + gap), _y = oy + 4 * (tecla_h + gap);
        return [_x, _y, _x + comandos[_i][1] * (tecla_w + gap) - gap, _y + tecla_h];
    };

    static letra = function(_l, _c) {
        var _fila = maiusc ? letras_mai[_l] : letras_min[_l];
        return string_char_at(_fila, _c + 1);
    };

    static escrever = function(_s) {
        if (string_length(texto) < maximo) texto += _s;
        // depois da 1ª letra, passa para minúsculas (como no celular)
        if (maiusc && string_length(texto) == 1) maiusc = false;
    };

    static apertar = function() {
        if (lin < 4) { escrever(letra(lin, col)); return undefined; }
        switch (comandos[comando_em(col)][2]) {
            case "maiusc": maiusc = !maiusc; break;
            case "espaco": if (texto != "") escrever(" "); break;
            case "apagar": texto = string_delete(texto, string_length(texto), 1); break;
            case "ok":     return "ok";
        }
        return undefined;
    };

    // ---------- STEP ----------
    static step = function() {
        if (espera > 0) { espera--; return undefined; }

        // mouse
        for (var _l = 0; _l < linhas(); _l++) {
            for (var _c = 0; _c < colunas(); _c++) {
                var _r = tecla_rect(_l, _c);
                if (hover_em(_r[0], _r[1], _r[2], _r[3])) {
                    lin = _l; col = _c;
                    if (mouse_check_button_pressed(mb_left)) return apertar();
                }
            }
        }
        if (mouse_check_button_pressed(mb_right)) return "cancelar";

        // navegação (D-pad, analógico ou setas)
        var _dx = TECLA_DIR - TECLA_ESQ;
        var _dy = TECLA_BAIXO - TECLA_CIMA;
        if (_dy != 0) {
            // ao sair/entrar da linha de comandos, mantém a coluna parecida
            lin = ciclo(lin + _dy, linhas());
        }
        if (_dx != 0) {
            if (lin == 4) {
                var _i = ciclo(comando_em(col) + _dx, array_length(comandos));
                col = comando_col_inicio(_i);
            } else {
                col = ciclo(col + _dx, colunas());
            }
        }

        // botões
        if (TECLA_OK) return apertar();
        if (input_pressed("voltar") || keyboard_check_pressed(vk_backspace)) {   // B / Círculo apaga
            if (texto == "") return "cancelar";
            texto = string_delete(texto, string_length(texto), 1);
        }
        if (input_pressed("menu")) maiusc = !maiusc;                           // Y / Triângulo
        if (keyboard_check_pressed(vk_escape)) return "cancelar";
        if (pad_pressed("pausa") || keyboard_check_pressed(vk_enter)) return "ok";      // Start / Options
        return undefined;
    };

    // ---------- DRAW ----------
    static draw = function(_cx, _topo) {
        var _dourado = make_color_rgb(255, 220, 140);
        var _cinza   = make_color_rgb(180, 175, 195);
        var _larg    = colunas() * (tecla_w + gap) - gap;
        ox = _cx - _larg / 2;
        oy = _topo + 56;
        usar_fonte();

        // fundo
        draw_set_alpha(0.6); draw_set_color(c_black);
        draw_rectangle(0, 0, GUI_W, GUI_H, false);
        draw_set_alpha(1);
        desenhar_caixa(ox - 16, _topo, ox + _larg + 16, oy + linhas() * (tecla_h + gap) + 30);

        // campo do nome
        draw_set_halign(fa_center); draw_set_valign(fa_middle);
        draw_set_color(_cinza);
        draw_text(_cx, _topo + 14, "Nome do herói");
        desenhar_caixa(_cx - 120, _topo + 26, _cx + 120, _topo + 48);
        draw_set_color(c_white);
        var _cursor = ((current_time div 400) mod 2 == 0) ? "_" : " ";
        draw_text(_cx, _topo + 37, texto + _cursor);

        // teclas
        for (var _l = 0; _l < linhas(); _l++) {
            for (var _c = 0; _c < colunas(); _c++) {
                if (_l == 4 && _c != comando_col_inicio(comando_em(_c))) continue;   // comando largo: desenha uma vez
                var _r   = tecla_rect(_l, _c);
                var _sel = (_l == lin) && ((_l < 4 && _c == col) || (_l == 4 && comando_em(_c) == comando_em(col)));
                if (_sel) desenhar_caixa(_r[0], _r[1], _r[2], _r[3]);
                else {
                    draw_set_alpha(0.5); draw_set_color(make_color_rgb(45, 38, 60));
                    draw_roundrect_ext(_r[0], _r[1], _r[2], _r[3], 8, 8, false);
                    draw_set_alpha(1);
                }
                var _txt = (_l < 4) ? letra(_l, _c) : comandos[comando_em(_c)][0];
                if (_l == 4 && comandos[comando_em(_c)][2] == "maiusc") _txt = maiusc ? "ABC" : "abc";
                draw_set_color(_sel ? _dourado : c_white);
                draw_text((_r[0] + _r[2]) / 2, (_r[1] + _r[3]) / 2, _txt);
            }
        }

        // dica com os botões certos
        draw_set_color(_cinza);
        var _dica = global.usando_controle
            ? botao_nome("confirmar") + ": digitar   " + botao_nome("voltar") + ": apagar   " +
              botao_nome("menu") + ": maiúsc.   " + botao_nome("pausa") + ": confirmar"
            : "Clique nas letras ou use as setas  -  Enter: confirmar  -  Esc: cancelar";
        draw_text(_cx, oy + linhas() * (tecla_h + gap) + 14, _dica);

        draw_set_halign(fa_left); draw_set_valign(fa_top);
        draw_set_color(c_white);
    };
}
