// =====================================================================
//  scr_config_ui  —  tela de Configurações reutilizável (menu principal e pausa)
//  Uso:   ui = new ConfigUI(x1, y1, x2, y2);
//         Step:     if (ui.step()) { ...o jogador saiu das configurações... }
//         Draw GUI: ui.draw();
//  Funciona com teclado (ações remapeáveis) e com mouse.
// =====================================================================

function ConfigUI(_x1, _y1, _x2, _y2) constructor {
    x1 = _x1; y1 = _y1; x2 = _x2; y2 = _y2;

    abas       = ["Teclado", "Controle", "Áudio", "Gráficos", "Jogo"];
    aba        = 0;
    linha      = 1;          // 0 = barra de abas, 1.. = itens
    col_tecla  = 0;          // 0 = principal, 1 = alternativa
    remap      = false;      // esperando a nova tecla?
    remap_acao = "";
    remap_tipo = "tecla";    // "tecla" (teclado) ou "pad" (controle)
    remap_t    = 0;          // tempo limite para apertar um botão do controle
    espera     = 0;

    // ---------- itens de cada aba ----------
    static item_valor = function(_nome, _valor, _mudar) { return { tipo: "valor", nome: _nome, valor: _valor, mudar: _mudar }; };
    static item_botao = function(_nome, _id)            { return { tipo: "botao", nome: _nome, id: _id }; };

    var _ctrl = [];
    for (var i = 0; i < array_length(global.acoes); i++) {
        array_push(_ctrl, { tipo: "tecla", nome: global.acoes_nome[i], acao: global.acoes[i] });
    }
    array_push(_ctrl, item_botao("Restaurar padrão", "restaurar"), item_botao("Voltar", "voltar"));

    // Aba CONTROLE (Xbox / PlayStation): um botão por ação
    var _pad = [];
    for (var i = 0; i < array_length(global.acoes); i++) {
        array_push(_pad, { tipo: "pad", nome: global.acoes_nome[i], acao: global.acoes[i] });
    }
    array_push(_pad, item_botao("Restaurar padrão", "restaurar"), item_botao("Voltar", "voltar"));

    var _audio = [
        item_valor("Volume geral",
            function() { return string(round(global.config.volume * 100)) + "%"; },
            function(_d) { global.config.volume = clamp(round((global.config.volume + _d * 0.1) * 10) / 10, 0, 1); }),
        item_valor("Música",
            function() { return string(round(global.config.volume_musica * 100)) + "%"; },
            function(_d) { global.config.volume_musica = clamp(round((global.config.volume_musica + _d * 0.1) * 10) / 10, 0, 1); }),
        item_valor("Efeitos sonoros",
            function() { return string(round(global.config.volume_efeitos * 100)) + "%"; },
            function(_d) { global.config.volume_efeitos = clamp(round((global.config.volume_efeitos + _d * 0.1) * 10) / 10, 0, 1); }),
        item_botao("Restaurar padrão", "restaurar"),
        item_botao("Voltar", "voltar")
    ];

    var _graf = [
        item_valor("Tela cheia",
            function() { return global.config.tela_cheia ? "Sim" : "Não"; },
            function(_d) { global.config.tela_cheia = !global.config.tela_cheia; }),
        item_valor("Tamanho da janela",
            function() { return global.config.tela_cheia ? "-" : string(CAM_W * global.config.escala) + "x" + string(CAM_H * global.config.escala); },
            function(_d) { if (!global.config.tela_cheia) global.config.escala = clamp(global.config.escala + _d, 2, 6); }),
        item_valor("VSync",
            function() { return global.config.vsync ? "Ligado" : "Desligado"; },
            function(_d) { global.config.vsync = !global.config.vsync; }),
        item_valor("Brilho",
            function() { return string(round(global.config.brilho * 100)) + "%"; },
            function(_d) { global.config.brilho = clamp(round((global.config.brilho + _d * 0.05) * 20) / 20, 0.5, 1); }),
        item_valor("Cursor do mouse",
            function() { var _n = ["Seta dourada", "Espada"]; return _n[global.config.cursor_estilo]; },
            function(_d) { global.config.cursor_estilo = ciclo(global.config.cursor_estilo + _d, 2); }),
        item_valor("Números de dano",
            function() { return global.config.numeros_dano ? "Mostrar" : "Esconder"; },
            function(_d) { global.config.numeros_dano = !global.config.numeros_dano; }),
        item_botao("Restaurar padrão", "restaurar"),
        item_botao("Voltar", "voltar")
    ];

    var _jogo = [
        item_valor("Velocidade do texto",
            function() { var _n = ["Lenta", "Normal", "Rápida", "Instantânea"]; return _n[global.config.vel_texto]; },
            function(_d) { global.config.vel_texto = clamp(global.config.vel_texto + _d, 0, 3); }),
        item_valor("Lutas no mato",
            function() { var _n = ["Poucas", "Normal", "Muitas"]; return _n[global.config.encontros]; },
            function(_d) { global.config.encontros = clamp(global.config.encontros + _d, 0, 2); }),
        item_valor("Passagem do dia",
            function() { var _n = ["Parada", "Lenta", "Normal", "Rápida"]; return _n[global.config.vel_dia]; },
            function(_d) { global.config.vel_dia = clamp(global.config.vel_dia + _d, 0, 3); }),
        item_botao("Restaurar padrão", "restaurar"),
        item_botao("Voltar", "voltar")
    ];

    itens_aba = [_ctrl, _pad, _audio, _graf, _jogo];

    // ---------- layout (usado pelo Step e pelo Draw, assim o mouse acerta) ----------
    static aba_rect = function(_i) {
        var _w  = (x2 - x1 - 40) / array_length(abas);
        var _ax = x1 + 20 + _i * _w;
        return [_ax + 3, y1 + 8, _ax + _w - 3, y1 + 30];
    };
    // espaçamento se ajusta à altura disponível
    static passo = function() {
        var _n = array_length(itens_aba[aba]);
        var _max = (aba <= 1) ? 20 : 26;
        return min(_max, floor((y2 - y1 - 100) / max(1, _n - 1)));
    };
    static linha_y = function(_i) { return y1 + ((aba <= 1) ? 68 : 60) + _i * passo(); };
    static pad_x   = function() { return x2 - 140; };   // coluna do botão do controle
    static col_x   = function(_s) { return (_s == 0) ? x2 - 200 : x2 - 84; };
    static valor_x1 = function() { return x2 - 220; };
    static valor_x2 = function() { return x2 - 28; };

    static restaurar = function() {
        var _p = config_padrao();
        var _c = global.config;
        switch (aba) {
            case 0: global.teclas = input_padrao(); break;
            case 1: global.pad_mapa = pad_botoes_padrao(); break;
            case 2: _c.volume = _p.volume; _c.volume_musica = _p.volume_musica; _c.volume_efeitos = _p.volume_efeitos; break;
            case 3: _c.tela_cheia = _p.tela_cheia; _c.escala = _p.escala; _c.vsync = _p.vsync;
                    _c.brilho = _p.brilho; _c.numeros_dano = _p.numeros_dano;
                    _c.cursor_estilo = _p.cursor_estilo; break;
            case 4: _c.vel_texto = _p.vel_texto; _c.encontros = _p.encontros; _c.vel_dia = _p.vel_dia; break;
        }
        config_aplicar();
    };

    static sair = function() {
        config_salvar();
        linha = 1;
        return true;
    };

    static comecar_remap = function(_acao, _tipo = "tecla") {
        if (_tipo == "pad" && global.pad == -1) {
            aviso_mostrar("Conecte um controle para trocar os botões.", make_color_rgb(230, 110, 90));
            return;
        }
        remap_acao = _acao;
        remap_tipo = _tipo;
        remap_t    = 300;     // 5 segundos
        remap  = true;
        espera = 2;
    };

    // ---------- STEP: devolve true quando o jogador quer sair ----------
    static step = function() {
        if (espera > 0) { espera--; return false; }

        if (remap) {
            if (remap_tipo == "pad") {
                // controle: o próximo botão apertado vira o botão da ação
                remap_t--;
                if (keyboard_check_pressed(vk_escape) || mouse_check_button_pressed(mb_right) || remap_t <= 0) {
                    remap = false; espera = 2; return false;
                }
                var _b = pad_botao_apertado();
                if (_b != -1) { pad_definir(remap_acao, _b); remap = false; espera = 10; }
                return false;
            }
            if (keyboard_check_pressed(vk_escape) || mouse_check_button_pressed(mb_right) || pad_pressed("voltar")) {
                remap = false; espera = 2; return false;
            }
            if (keyboard_check_pressed(vk_anykey)) {
                input_definir(remap_acao, col_tecla, keyboard_lastkey);
                remap = false; espera = 2;
            }
            return false;
        }

        var _itens = itens_aba[aba];
        var _n     = array_length(_itens);

        // ----- MOUSE -----
        var _mx = mouse_gui_x(), _my = mouse_gui_y();
        var _clique = mouse_check_button_pressed(mb_left);

        for (var i = 0; i < array_length(abas); i++) {
            var _r = aba_rect(i);
            if (mouse_sobre(_r[0], _r[1], _r[2], _r[3])) {
                if (_clique) { aba = i; linha = 0; return false; }
            }
        }
        for (var i = 0; i < _n; i++) {
            var _y = linha_y(i);
            var _meia = passo() / 2;
            if (!mouse_sobre(x1 + 10, _y - _meia, x2 - 10, _y + _meia)) continue;
            if (global.mouse_moveu || _clique) linha = i + 1;
            var _it = _itens[i];
            switch (_it.tipo) {
                case "tecla":
                    for (var s = 0; s < 2; s++) {
                        if (abs(_mx - col_x(s)) <= 54) {
                            if (global.mouse_moveu || _clique) col_tecla = s;
                            if (_clique) { comecar_remap(_it.acao); return false; }
                        }
                    }
                break;
                case "pad":
                    if (_clique) { comecar_remap(_it.acao, "pad"); return false; }
                break;
                case "valor":
                    if (_clique && _mx >= valor_x1()) {
                        _it.mudar((_mx < (valor_x1() + valor_x2()) / 2) ? -1 : 1);
                        config_aplicar();
                    }
                break;
                case "botao":
                    if (_clique) {
                        if (_it.id == "restaurar") restaurar();
                        else return sair();
                    }
                break;
            }
        }

        // ----- TECLADO -----
        linha = ciclo(linha + TECLA_BAIXO - TECLA_CIMA, _n + 1);
        var _d = TECLA_DIR - TECLA_ESQ;

        if (linha == 0) {
            aba = ciclo(aba + _d, array_length(abas));
            if (TECLA_OK) linha = 1;
            if (TECLA_VOLTAR) return sair();
            return false;
        }

        var _sel = _itens[linha - 1];
        switch (_sel.tipo) {
            case "valor":
                if (_d == 0 && TECLA_OK) _d = 1;
                if (_d != 0) { _sel.mudar(_d); config_aplicar(); }
            break;
            case "tecla":
                if (_d != 0) col_tecla = ciclo(col_tecla + _d, 2);
                if (TECLA_OK) { comecar_remap(_sel.acao); return false; }
            break;
            case "pad":
                if (TECLA_OK) { comecar_remap(_sel.acao, "pad"); return false; }
            break;
            case "botao":
                if (TECLA_OK) {
                    if (_sel.id == "restaurar") restaurar();
                    else return sair();
                }
            break;
        }
        if (TECLA_VOLTAR) return sair();
        return false;
    };

    // ---------- DRAW ----------
    static draw = function() {
        var _dourado = make_color_rgb(255, 220, 140);
        var _cinza   = make_color_rgb(180, 175, 195);
        var _ok  = tecla_da_acao("confirmar");
        var _vol = tecla_da_acao("voltar");
        usar_fonte();
        draw_set_valign(fa_middle);

        // abas
        for (var i = 0; i < array_length(abas); i++) {
            var _r = aba_rect(i);
            var _ativa = (i == aba);
            var _hover = mouse_sobre(_r[0], _r[1], _r[2], _r[3]);
            ui_moldura(_ativa ? UI.PLACA : UI.BOTAO, _r[0], _r[1], _r[2], _r[3], 1, (_ativa || _hover) ? c_white : make_color_rgb(190, 180, 205));   // <<< NOVO
            draw_set_halign(fa_center);
            draw_set_color(_ativa ? _dourado : _cinza);
            var _rot = abas[i];
            if (_ativa && linha == 0) _rot = "< " + _rot + " >";
            draw_text((_r[0] + _r[2]) / 2, (_r[1] + _r[3]) / 2, _rot);
        }
        ui_ornamento((x1 + x2) / 2, y1 + 37, x2 - x1 - 30);   // <<< NOVO

        var _itens = itens_aba[aba];
        if (aba == 1) {
            draw_set_halign(fa_left);
            if (global.pad != -1) {
                draw_set_color(make_color_rgb(120, 220, 120));
                draw_text(x1 + 30, y1 + 50, "Controle " + ((global.pad_tipo == "playstation") ? "PlayStation" : "Xbox") + " conectado");
            } else {
                draw_set_color(make_color_rgb(230, 140, 100));
                draw_text(x1 + 30, y1 + 50, "Nenhum controle conectado");
            }
            draw_set_halign(fa_center);
            draw_set_color(_cinza);
            draw_text(pad_x(), y1 + 50, "Botão");
        }
        if (aba == 0) {
            draw_set_halign(fa_center);
            draw_set_color(_cinza);
            draw_text(col_x(0), y1 + 50, "Principal");
            draw_text(col_x(1), y1 + 50, "Alternativa");
        }

        for (var i = 0; i < array_length(_itens); i++) {
            var _it = _itens[i];
            var _y  = linha_y(i);
            var _sl = (linha == i + 1);
            if (_sl) ui_selecao(x1 + 20, _y - passo() / 2, x2 - 20, _y + passo() / 2 - 1);   // <<< NOVO
            draw_set_color(_sl ? _dourado : _cinza);

            switch (_it.tipo) {
                case "valor":
                    draw_set_halign(fa_left);
                    draw_text(x1 + 30, _y, _it.nome);
                    draw_set_halign(fa_center);
                    draw_text((valor_x1() + valor_x2()) / 2, _y, _it.valor());
                    if (_sl) {
                        ui_seta(valor_x1() + 8, _y, -1);
                        ui_seta(valor_x2() - 8, _y, 1);
                    }
                break;

                case "tecla":
                    draw_set_halign(fa_left);
                    draw_text(x1 + 30, _y, _it.nome);
                    draw_set_halign(fa_center);
                    var _teclas = global.teclas[$ _it.acao];
                    for (var s = 0; s < 2; s++) {
                        var _kx  = col_x(s);
                        var _cel = _sl && col_tecla == s;
                        ui_moldura(_cel ? UI.PLACA : UI.BOTAO, _kx - 54, _y - passo() / 2 + 1, _kx + 54, _y + passo() / 2 - 1);   // <<< NOVO
                        draw_set_color(_cel ? _dourado : c_white);
                        draw_text(_kx, _y, (remap && _cel) ? "..." : tecla_nome(_teclas[s]));
                    }
                break;

                case "pad":
                    draw_set_halign(fa_left);
                    draw_text(x1 + 30, _y, _it.nome);
                    draw_set_halign(fa_center);
                    ui_moldura(_sl ? UI.PLACA : UI.BOTAO, pad_x() - 70, _y - passo() / 2 + 1, pad_x() + 70, _y + passo() / 2 - 1);   // <<< NOVO
                    draw_set_color(_sl ? _dourado : c_white);
                    draw_text(pad_x(), _y, (remap && _sl) ? "..." : pad_botao_nome(global.pad_mapa[$ _it.acao][0]));
                break;

                case "botao":
                    draw_set_halign(fa_center);
                    draw_text((x1 + x2) / 2, _y, _it.nome);
                    if (_sl) { var _lb = string_width(_it.nome) / 2 + 14; ui_seta((x1 + x2) / 2 - _lb, _y, 1); ui_seta((x1 + x2) / 2 + _lb, _y, -1); }
                break;
            }
        }

        draw_set_halign(fa_center);
        draw_set_color(_cinza);
        var _dica = "Esq./Dir. ou clique nas setas  -  " + _vol + ": salvar e sair";
        if (aba == 0) _dica = _ok + " ou clique: trocar tecla  -  " + _vol + ": salvar e sair";
        if (aba == 1) _dica = _ok + ": trocar botão  -  o analógico esquerdo sempre anda";
        if (linha == 0) _dica = "Esq./Dir. ou clique: trocar de aba";
        draw_text((x1 + x2) / 2, y2 - 14, _dica);

        if (remap) {
            var _cx = (x1 + x2) / 2, _cy = (y1 + y2) / 2;
            draw_set_alpha(0.5); draw_set_color(c_black);
            draw_rectangle(x1, y1, x2, y2, false);
            draw_set_alpha(1);
            desenhar_caixa(_cx - 170, _cy - 40, _cx + 170, _cy + 40);
            var _i_acao = array_get_index(global.acoes, remap_acao);
            draw_set_color(c_white);
            draw_text(_cx, _cy - 20, (remap_tipo == "pad") ? "Aperte o botão do controle para:" : "Aperte a nova tecla para:");
            draw_set_color(_dourado);
            draw_text(_cx, _cy, global.acoes_nome[_i_acao] + ((remap_tipo == "pad") ? "" : ((col_tecla == 0) ? " (principal)" : " (alternativa)")));
            draw_set_color(_cinza);
            draw_text(_cx, _cy + 20, (remap_tipo == "pad") ? "Cancela sozinho em " + string(ceil(remap_t / 60)) + "s (ou Esc)" : "Esc ou botão direito cancela");
        }

        draw_set_halign(fa_left);
        draw_set_valign(fa_top);
        draw_set_color(c_white);
    };
}
