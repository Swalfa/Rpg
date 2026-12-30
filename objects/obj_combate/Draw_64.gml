/// obj_combate — Draw GUI
// Inimigos no centro, um retrato em cada canto, texto em cima e comandos embaixo.
usar_fonte();
draw_set_valign(fa_top);

var _dourado = make_color_rgb(255, 220, 140);
var _cinza   = make_color_rgb(170, 170, 185);
var _meio    = GUI_W / 2;

// <<< NOVO: tremor da tela: desloca tudo que este evento desenha
if (tremor > 0) {
    var _f = tremor / 22 * 6;
    matrix_set(matrix_world, matrix_build(random_range(-_f, _f), random_range(-_f, _f), 0, 0, 0, 0, 1, 1, 1));
}

// ---------- CENÁRIO ----------
if (is_struct(global.retorno) && sala_escura(global.retorno.sala)) {
    // <<< NOVO: luta dentro da mina: parede de pedra, chão escuro e duas tochas
    for (var _x = 0; _x < GUI_W; _x += 32) {
        for (var _y = 0; _y < 192; _y += 32) draw_sprite_part_ext(spr_tiles_masmorra, 0, ((_x * 3 + _y) mod 160 == 0) ? 96 : 80, 4, 16, 12, _x, _y, 2, 2.67, make_color_rgb(96, 88, 128), 1);
        for (var _y = 192; _y < GUI_H; _y += 32) draw_sprite_part_ext(spr_tiles_masmorra, 0, 16 + ((_x + _y) div 32 mod 3) * 16, 0, 16, 16, _x, _y, 2, 2, make_color_rgb(120, 110, 150), 1);
    }
    gpu_set_blendmode(bm_add);
    for (var i = 0; i < 2; i++) {
        draw_set_alpha(0.35 + 0.03 * sin(current_time / 130 + i));
        draw_circle_color(176 + i * 288, 118, 110, make_color_rgb(200, 110, 50), c_black, false);
    }
    gpu_set_blendmode(bm_normal);
    draw_set_alpha(1);
    for (var i = 0; i < 2; i++) desenhar_canto(spr_tocha, (current_time div 130 + i) mod 3, 160 + i * 288, 104, 2);
} else {
    // o céu acompanha o ciclo de dia e noite
    var _ceu = ciclo_cores_ceu();
    draw_rectangle_color(0, 0, GUI_W, 190, _ceu[0], _ceu[0], _ceu[1], _ceu[1], false);
    // <<< NOVO: o chão também escurece à noite
    var _grama1 = ciclo_tingir(make_color_rgb(70, 95, 60)), _grama2 = ciclo_tingir(make_color_rgb(50, 70, 45));
    draw_rectangle_color(0, 190, GUI_W, GUI_H,
        _grama1, _grama1, _grama2, _grama2, false);
    draw_set_color(ciclo_tingir(make_color_rgb(60, 80, 50)));
    draw_ellipse(_meio - 200, 196, _meio + 200, 262, false);
}

// quem está sendo mirado (teclado) e quem está embaixo do mouse
var _alvos = (estado == "alvo") ? alvos_validos() : [];
var _alvo_atual = (array_length(_alvos) > 0) ? _alvos[ciclo(alvo_sel, array_length(_alvos))] : undefined;
var _todos = (estado == "alvo" && alvo_lado == "inimigos");     // <<< NOVO: habilidade que pega todos
var _pulso = 0.6 + 0.3 * sin(current_time / 150);

// ---------- INIMIGOS ----------
draw_set_halign(fa_center);
for (var i = 0; i < array_length(inimigos); i++) {
    var _e = inimigos[i];
    if (!_e.vivo() && _e.flash <= 0) continue;

    // <<< NOVO: sombra no chão
    draw_set_alpha(0.3);
    draw_set_color(SOMBRA_COR);
    draw_ellipse(_e.pos_x - _e.tam * 0.38, _e.pos_y - 7, _e.pos_x + _e.tam * 0.38, _e.pos_y + 4, false);
    draw_set_alpha(1);

    // anel no chão: alvo ou mouse em cima
    if ((_e == hover_combatente || _e == _alvo_atual || (_todos && _e.vivo())) && estado != "fim") {
        draw_set_alpha(_pulso);
        draw_set_color(_dourado);
        draw_ellipse(_e.pos_x - _e.tam * 0.45, _e.pos_y - 9, _e.pos_x + _e.tam * 0.45, _e.pos_y + 5, true);
        draw_set_alpha(1);
    }

    if (!(_e.flash > 0 && (_e.flash div 2) mod 2 == 0)) {        // pisca ao levar dano
        // Caído usa a mesma imagem: quem avisa é o texto "CAÍDO" embaixo da vida.   // <<< NOVO
        var _frente = (_e == atual && (estado == "pensando" || estado == "mensagem")) ? 8 : 0;   // avança ao agir
        // <<< NOVO: a teia continua do alto do sprite até o topo da tela
        if (_e.dados[$ "fio"] ?? false) {
            var _topo = _e.pos_y + _frente - _e.tam, _px = _e.tam / 64;   // _px = 1 pixel do desenho
            draw_set_color(c_white);
            draw_line_width(_e.pos_x - 6.5 * _px, _topo, _e.pos_x - 14 * _px, 0, _px * 2);
            draw_line_width(_e.pos_x + 3 * _px,   _topo, _e.pos_x + 11 * _px, 0, _px * 2);
        }
        desenhar_inimigo_grande(_e.dados, _e.pos_x, _e.pos_y + _frente, _e.tam);
    }

    if (_e.vivo()) {
        ui_barra(_e.pos_x - 34, _e.pos_y + 8, _e.pos_x + 34, _e.pos_y + 13,
            _e.vida / _e.stat("vida_max") * 100, UI_VIDA1, UI_VIDA2);
        // <<< NOVO: bolinhas ao lado da vida: verde = veneno, laranja = defesa quebrada
        if (_e.veneno > 0) { draw_set_color(make_color_rgb(130, 220, 80)); draw_circle(_e.pos_x - 41, _e.pos_y + 10, 3, false); }
        if (_e.quebra > 0) { draw_set_color(make_color_rgb(250, 150, 60)); draw_circle(_e.pos_x + 41, _e.pos_y + 10, 3, false); }
        if (_e.caido) {
            draw_set_color(c_black);   draw_text(_e.pos_x + 1, _e.pos_y + 15, "CAÍDO");
            draw_set_color(_dourado);  draw_text(_e.pos_x, _e.pos_y + 14, "CAÍDO");
        }
    }
}

// ---------- GRUPO (um quadro em cada canto) ----------
for (var i = 0; i < array_length(grupo); i++) {
    var _p = grupo[i];
    var _a = _p.area;
    desenhar_caixa(_a[0], _a[1], _a[2], _a[3]);

    // retrato: apagado se saiu da luta, piscando se levou dano
    draw_set_alpha(_p.vivo() ? (_p.caido ? 0.55 : 1) : 0.25);
    if (!(_p.flash > 0 && (_p.flash div 2) mod 2 == 0)) desenhar_retrato(_p, _a[0] + 18, _a[1] + 6, _a[2] - 18, _a[1] + 82);
    draw_set_alpha(1);

    // nome e vida
    draw_set_halign(fa_left);
    draw_set_color(_p == atual ? _dourado : c_white);
    draw_text(_a[0] + 8, _a[1] + 82, _p.nome);
    draw_set_halign(fa_right);
    draw_set_color(_cinza);
    draw_text(_a[2] - 8, _a[1] + 82, string(_p.vida));
    ui_barra(_a[0] + 8, _a[1] + 98, _a[2] - 8, _a[1] + 102, _p.vida / _p.stat("vida_max") * 100, UI_VIDA1, UI_VIDA2);
    // <<< NOVO: barra de Vigor (azul)
    ui_barra(_a[0] + 8, _a[1] + 104, _a[2] - 8, _a[1] + 107, _p.vigor / _p.vigor_max() * 100, make_color_rgb(70, 120, 230), make_color_rgb(90, 180, 255));

    // <<< NOVO: bolinha verde no canto do quadro = envenenado (o mesmo sinal dos inimigos)
    if (_p.veneno > 0 && _p.vivo()) { draw_set_color(make_color_rgb(130, 220, 80)); draw_circle(_a[2] - 10, _a[1] + 10, 4, false); }

    // etiqueta de situação
    var _sit = "";
    if (!_p.vivo())         _sit = "FORA";
    else if (_p.caido)      _sit = "CAÍDO";
    else if (_p.defendendo) _sit = "DEFESA";
    else if (_p.provocando > 0) _sit = "PROVOCA";   // <<< NOVO
    if (_sit != "") {
        draw_set_halign(fa_center);
        draw_set_color(c_black);   draw_text(_p.pos_x + 1, _a[1] + 5, _sit);
        draw_set_color(_dourado);  draw_text(_p.pos_x, _a[1] + 4, _sit);
    }

    // moldura brilhando: é a vez dele, ou ele é o alvo
    if ((_p == atual || _p == _alvo_atual) && estado != "fim") {
        ui_moldura(UI.BRILHO, _a[0] - 4, _a[1] - 4, _a[2] + 4, _a[3] + 4, (_p == _alvo_atual) ? _pulso : 0.85 + 0.15 * sin(current_time / 200));   // <<< NOVO
    }
}

// ---------- TEXTO DA LUTA (a caixa cresce conforme o texto) ----------
draw_set_halign(fa_left);
var _texto = mensagem;
if (estado == "habilidade") _texto = "Habilidades de " + atual.nome + "     Vigor " + string(atual.vigor) + "/" + string(atual.vigor_max());   // <<< NOVO
var _alt = max(28, string_height_ext(_texto, 18, 352) + 12);
ui_moldura(UI.PLACA, 132, 8, 508, 8 + _alt);   // <<< NOVO
draw_set_color(c_white);
draw_text_ext(144, 14, _texto, 18, 352);

// ---------- SETA E DICA DO ALVO ----------
draw_set_halign(fa_center);
for (var i = 0; i < array_length(_alvos); i++) {                 // <<< NOVO: uma seta, ou uma em cada se pega todos
    var _al = _alvos[i];
    if (_al.lado != "inimigo" || (!_todos && _al != _alvo_atual)) continue;
    var _bx = _al.pos_x;
    var _by = _al.pos_y - _al.tam * (_al.caido ? 0.9 : 1) - 14 + sin(current_time / 120) * 3;
    draw_set_color(_dourado);
    draw_set_color(make_color_rgb(12, 8, 18));
    draw_triangle(_bx - 11, _by - 2, _bx + 11, _by - 2, _bx, _by + 13, false);   // <<< NOVO: contorno
    draw_set_color(_dourado);
    draw_triangle(_bx - 8, _by, _bx + 8, _by, _bx, _by + 10, false);
    ui_losango(_bx, _by + 3, 2.5, make_color_rgb(208, 72, 60));
}

// números de dano / cura
for (var i = 0; i < array_length(numeros); i++) {
    var _n = numeros[i];
    draw_set_alpha(min(1, _n.t / 15));
    draw_set_color(c_black);
    draw_text(_n.x + 1, _n.y + 1, _n.txt);
    draw_set_color(_n.cor);
    draw_text(_n.x, _n.y, _n.txt);
}
draw_set_alpha(1);

// ---------- PAINEL DE BAIXO ----------
if (estado == "menu" || estado == "conjunto" || estado == "item" || estado == "habilidade" || estado == "alvo" || estado == "fim") desenhar_caixa(132, 266, 508, 352);
draw_set_halign(fa_left);
var _dica = "";

if (estado == "menu") {
    for (var i = 0; i < array_length(menu_opcoes); i++) {
        var _r = comando_rect(i), _sel = (i == menu_sel);
        var _txt = menu_opcoes[i];
        if (_sel) {
            ui_selecao(_r[0], _r[1], _r[2], _r[3]);   // <<< NOVO
        }
        draw_set_color(_sel ? _dourado : _cinza);
        var _ic = [ICONE.ESPADA, ICONE.HABILIDADE, ICONE.MOCHILA, ICONE.ESCUDO, ICONE.BOTA];   // <<< NOVO
        ui_icone(_ic[i], _r[0] + 20, _r[1] + 1);
        draw_text(_r[0] + 42, _r[1] + 1, _txt);
        if (_sel) ui_cursor(_r[0] + 7, _r[1] + 1);
    }
    switch (menu_sel) {
        case 0: _dica = "Golpe de " + golpe_nome(atual.tipo_ataque()); break;
        case 1: _dica = "Escolher uma habilidade   (Vigor " + string(atual.vigor) + "/" + string(atual.vigor_max()) + ")";   // <<< NOVO
        break;
        case 2: _dica = "Usar algo da mochila"; break;
        case 3: _dica = "Metade do dano e não pode ser derrubado"; break;
        case 4: _dica = cfg.pode_fugir ? "Tentar escapar da luta" : "Não há como fugir desta luta"; break;
    }
} else if (estado == "conjunto") {
    // <<< NOVO: a escolha do Ataque em Conjunto
    for (var i = 0; i < 2; i++) {
        var _r = comando_rect(i), _sel = (i == conjunto_sel);
        if (_sel) {
            ui_selecao(_r[0], _r[1], _r[2], _r[3], (i == 0) ? make_color_rgb(255, 90, 60) : _dourado);   // <<< NOVO
        }
        draw_set_color(_sel ? _dourado : _cinza);
        texto_ajustado(_r[0] + 20, _r[1] + 1, conjunto_opcoes[i], 146);
        if (_sel) ui_cursor(_r[0] + 7, _r[1] + 1);
    }
    _dica = (conjunto_sel == 0) ? "Todos batem juntos em todos. Depois, os inimigos se levantam"
                                : atual.nome + " joga de novo e os inimigos continuam caídos";
} else if (estado == "habilidade") {
    // <<< NOVO: nome à esquerda, custo em Vigor à direita; apagada se não der para usar
    var _azul = make_color_rgb(120, 190, 255);
    var _pagh = (hab_sel div 6) * 6;
    for (var i = _pagh; i < min(_pagh + 6, array_length(hab_lista)); i++) {
        var _r = item_rect(i), _sel = (i == hab_sel);
        var _hb = global.habilidades[$ hab_lista[i]];
        var _pode = (habilidade_impedida(_hb) == "");
        if (_sel) {
            ui_selecao(_r[0], _r[1], _r[2], _r[3]);   // <<< NOVO
        }
        draw_set_alpha(_pode ? 1 : 0.45);
        draw_set_color(_sel ? _dourado : _cinza);
        if (_sel) ui_cursor(_r[0] + 7, _r[1] + 1);
        texto_ajustado(_r[0] + 19, _r[1] + 1, _hb.nome, 118);
        ui_icone(ICONE.VIGOR, _r[2] - 34, _r[1] + 1);   // <<< NOVO
        draw_set_halign(fa_right);
        draw_set_color(_azul);
        draw_text(_r[2] - 5, _r[1] + 1, string(_hb.custo));
        draw_set_halign(fa_left);
        draw_set_alpha(1);
    }
    var _hs = global.habilidades[$ hab_lista[hab_sel]];
    var _ht = habilidade_golpe(atual, _hs);
    _dica = habilidade_impedida(_hs);
    if (_dica == "") _dica = ((_ht == "") ? "" : golpe_nome(_ht) + ": ") + _hs.desc;
} else if (estado == "item") {
    var _pag = (item_sel div 6) * 6;
    for (var i = _pag; i < min(_pag + 6, array_length(item_lista)); i++) {
        var _r = item_rect(i), _sel = (i == item_sel), _id = item_lista[i];
        if (_sel) { ui_selecao(_r[0], _r[1], _r[2], _r[3]); ui_cursor(_r[0] + 7, _r[1] + 1); }   // <<< NOVO
        draw_set_color(_sel ? _dourado : _cinza);
        var _ico = item_icone(_id);                                     // <<< NOVO
        desenhar_canto(_ico[0], _ico[1], _r[0] + 20, _r[1] + 1);
        texto_ajustado(_r[0] + 42, _r[1] + 1, global.itens[$ _id].nome + " x" + string(inv_contar(_id)), 126);
    }
    _dica = global.itens[$ item_lista[item_sel]].desc;
} else if (_todos) {
    // <<< NOVO: a habilidade pega todo mundo
    var _tt = tipo_pendente();
    draw_set_color(c_white);
    draw_text(150, 273, global.habilidades[$ hab_escolhida].nome + ": todos os inimigos");
    draw_set_color(global.tipos_golpe[$ _tt].cor);
    draw_text(150, 292, "Golpe de " + golpe_nome(_tt));
    _dica = "[" + tecla_da_acao("confirmar") + "] confirma    [Esc] volta";
} else if (_alvo_atual != undefined) {
    // <<< NOVO: antes de confirmar, mostra o que já se sabe sobre o alvo
    draw_set_color(c_white);
    draw_text(150, 273, _alvo_atual.nome + "   " + string(_alvo_atual.vida) + "/" + string(_alvo_atual.stat("vida_max")) + situacao_texto(_alvo_atual));
    draw_set_color(_cinza);
    draw_text(150, 292, "Fraqueza: " + golpe_fraquezas_texto(_alvo_atual));
    var _tg = tipo_pendente();
    if (_tg != "") {
        var _efeito = "efeito desconhecido";
        if (golpe_conhecido(_alvo_atual, _tg)) {
            var _rel = golpe_relacao(_alvo_atual, _tg);
            _efeito = (_rel == 1) ? "FRAQUEZA!" : ((_rel == -1) ? "resiste" : "dano normal");
        }
        draw_set_color(global.tipos_golpe[$ _tg].cor);
        draw_text(150, 311, golpe_nome(_tg) + ": " + _efeito);
    }
    _dica = "[" + tecla_da_acao("confirmar") + "] confirma    [Esc] volta";
}
draw_set_color(_cinza);
texto_ajustado(150, 332, _dica, 346);   // <<< NOVO: encolhe se não couber

// aviso grande de turno extra
if (estado == "mensagem" && turno_extra) {
    draw_set_halign(fa_center);
    if (global.fonte_titulo != -1) draw_set_font(global.fonte_titulo);
    var _yt = 284 + sin(current_time / 100) * 2;
    ui_faixa(278, 332, make_color_rgb(40, 12, 24), 0.85, 480);   // <<< NOVO
    ui_faixa(278, 279, _dourado, 0.9, 480);
    ui_faixa(331, 332, _dourado, 0.9, 480);
    draw_set_color(c_black);   draw_text(_meio + 2, _yt + 2, "TURNO EXTRA!");
    draw_set_color((atual.lado == "grupo") ? _dourado : make_color_rgb(235, 90, 80));
    draw_text(_meio, _yt, "TURNO EXTRA!");
    usar_fonte();
    draw_set_halign(fa_left);
}

// dica ao passar o mouse sobre alguém
if (hover_combatente != undefined && estado == "menu") {
    var _hc = hover_combatente;
    var _l1 = _hc.nome + "   " + string(_hc.vida) + "/" + string(_hc.stat("vida_max")) + situacao_texto(_hc);
    var _l2 = "Fraqueza: " + golpe_fraquezas_texto(_hc);
    var _l3 = (_hc.lado == "inimigo") ? "Clique para atacar" : "";
    var _tw = max(string_width(_l1), string_width(_l2), string_width(_l3)) + 20;
    var _th = (_l3 == "") ? 42 : 60;
    var _tx = clamp(mouse_gui_x() + 14, 4, GUI_W - _tw - 4);
    var _ty = clamp(mouse_gui_y() - _th - 8, 4, GUI_H - _th - 4);
    ui_moldura(UI.PLACA, _tx, _ty, _tx + _tw, _ty + _th);   // <<< NOVO
    draw_set_color(c_white);   draw_text(_tx + 10, _ty + 5, _l1);
    draw_set_color(_cinza);    draw_text(_tx + 10, _ty + 23, _l2);
    draw_set_color(_dourado);  draw_text(_tx + 10, _ty + 41, _l3);
}

if (estado == "fim" && (current_time div 400) mod 2 == 0) {
    draw_set_color(_dourado);
    draw_set_halign(fa_center);
    draw_text(_meio, 300, "[" + tecla_da_acao("confirmar") + "] continuar");
}
draw_set_halign(fa_left);
draw_set_color(c_white);

// ---------- ANIMAÇÃO DO ATAQUE EM CONJUNTO ----------   // <<< NOVO
if (estado == "conjunto_anim") {
    var _nq = array_length(conjunto_quem);
    var _verm = make_color_rgb(170, 24, 36);

    if (conjunto_t < CONJUNTO_GOLPE) {
        // 1) faixas inclinadas entram uma por vez, cada uma com um retrato
        draw_set_alpha(min(0.8, conjunto_t / 10));
        draw_set_color(c_black);
        draw_rectangle(0, 0, GUI_W, GUI_H, false);
        draw_set_alpha(1);
        var _lf = GUI_W / _nq;                                          // largura de cada faixa
        for (var i = 0; i < _nq; i++) {
            var _e = clamp((conjunto_t - i * 6) / 10, 0, 1);
            if (_e <= 0) continue;
            _e = 1 - power(1 - _e, 3);                                  // entra rápido e freia
            var _dy = (1 - _e) * GUI_H * ((i mod 2 == 0) ? -1 : 1);     // uma de cima, outra de baixo
            var _x1 = i * _lf, _x2 = _x1 + _lf, _inc = 26;
            draw_set_color((i mod 2 == 0) ? _verm : make_color_rgb(34, 26, 46));
            draw_primitive_begin(pr_trianglestrip);
            draw_vertex(_x1 + _inc, 70 + _dy);  draw_vertex(_x2 + _inc - 4, 70 + _dy);
            draw_vertex(_x1 - _inc, 290 + _dy); draw_vertex(_x2 - _inc - 4, 290 + _dy);
            draw_primitive_end();
            var _tam = min(_lf - 36, 144), _cx = (_x1 + _x2) / 2;
            desenhar_retrato(conjunto_quem[i], _cx - _tam / 2, 180 - _tam / 2 + _dy, _cx + _tam / 2, 180 + _tam / 2 + _dy);
        }
        // 2) o título aparece quando todos chegaram
        var _tt = clamp((conjunto_t - _nq * 6 - 6) / 8, 0, 1);
        if (_tt > 0) {
            usar_fonte_titulo();
            draw_set_halign(fa_center);
            draw_set_valign(fa_middle);
            var _s = lerp(1.6, 0.8, _tt);
            draw_set_alpha(_tt);
            draw_set_color(c_black);  draw_text_transformed(_meio + 3, 323, "ATAQUE EM CONJUNTO!", _s, _s, 0);
            draw_set_color(_dourado); draw_text_transformed(_meio, 320, "ATAQUE EM CONJUNTO!", _s, _s, 0);
            draw_set_alpha(1);
            draw_set_valign(fa_top);
            usar_fonte();
        }
    } else {
        // 3) clarão e cortes cruzando os inimigos
        var _k = (conjunto_t - CONJUNTO_GOLPE) / (CONJUNTO_FIM - CONJUNTO_GOLPE);
        draw_set_alpha(max(0, 0.75 - _k * 3));
        draw_set_color(c_white);
        draw_rectangle(-10, -10, GUI_W + 10, GUI_H + 10, false);
        draw_set_alpha(1 - _k);
        for (var i = 0; i < _nq * 2; i++) {
            var _ang = 25 + i * 137, _cy = 170 + ((i * 53) mod 60) - 30, _cx2 = _meio + ((i * 97) mod 160) - 80;
            var _comp = 260 * min(1, _k * 5 + 0.3);
            draw_set_color((i mod 2 == 0) ? c_white : make_color_rgb(255, 150, 110));
            draw_line_width(_cx2 - lengthdir_x(_comp, _ang), _cy - lengthdir_y(_comp, _ang), _cx2 + lengthdir_x(_comp, _ang), _cy + lengthdir_y(_comp, _ang), 5 * (1 - _k));
        }
        draw_set_alpha(1);
    }
}

// fim do tremor: volta ao normal para não mexer nas outras telas   // <<< NOVO
matrix_set(matrix_world, matrix_build_identity());
draw_set_halign(fa_left);
draw_set_color(c_white);
