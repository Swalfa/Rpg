/// obj_combate — Draw GUI
// Inimigos no centro, um retrato em cada canto, texto em cima e comandos embaixo.
usar_fonte();
draw_set_valign(fa_top);

var _dourado = make_color_rgb(255, 220, 140);
var _cinza   = make_color_rgb(170, 170, 185);
var _meio    = GUI_W / 2;

// ---------- CENÁRIO ----------
// o céu acompanha o ciclo de dia e noite
var _ceu = ciclo_cores_ceu();
draw_rectangle_color(0, 0, GUI_W, 190, _ceu[0], _ceu[0], _ceu[1], _ceu[1], false);
// <<< NOVO: o chão também escurece à noite
var _grama1 = ciclo_tingir(make_color_rgb(70, 95, 60)), _grama2 = ciclo_tingir(make_color_rgb(50, 70, 45));
draw_rectangle_color(0, 190, GUI_W, GUI_H,
    _grama1, _grama1, _grama2, _grama2, false);
draw_set_color(ciclo_tingir(make_color_rgb(60, 80, 50)));
draw_ellipse(_meio - 200, 196, _meio + 200, 262, false);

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
        draw_healthbar(_e.pos_x - 34, _e.pos_y + 8, _e.pos_x + 34, _e.pos_y + 13,
            _e.vida / _e.stat("vida_max") * 100, c_black, c_red, c_lime, 0, true, true);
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
    if (!(_p.flash > 0 && (_p.flash div 2) mod 2 == 0)) desenhar_retrato(_p, _a[0] + 18, _a[1] + 2, _a[2] - 18, _a[1] + 82);
    draw_set_alpha(1);

    // nome e vida
    draw_set_halign(fa_left);
    draw_set_color(_p == atual ? _dourado : c_white);
    draw_text(_a[0] + 8, _a[1] + 82, _p.nome);
    draw_set_halign(fa_right);
    draw_set_color(_cinza);
    draw_text(_a[2] - 8, _a[1] + 82, string(_p.vida));
    draw_healthbar(_a[0] + 8, _a[1] + 98, _a[2] - 8, _a[1] + 102, _p.vida / _p.stat("vida_max") * 100,
        c_black, c_red, c_lime, 0, true, true);
    // <<< NOVO: barra de Vigor (azul)
    draw_healthbar(_a[0] + 8, _a[1] + 104, _a[2] - 8, _a[1] + 107, _p.vigor / _p.vigor_max() * 100,
        c_black, make_color_rgb(70, 120, 230), make_color_rgb(90, 180, 255), 0, true, true);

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
        draw_set_alpha((_p == _alvo_atual) ? _pulso : 1);
        draw_set_color(_dourado);
        draw_roundrect_ext(_a[0] - 2, _a[1] - 2, _a[2] + 2, _a[3] + 2, 14, 14, true);
        draw_roundrect_ext(_a[0] - 1, _a[1] - 1, _a[2] + 1, _a[3] + 1, 14, 14, true);
        draw_set_alpha(1);
    }
}

// ---------- TEXTO DA LUTA (a caixa cresce conforme o texto) ----------
draw_set_halign(fa_left);
var _texto = mensagem;
if (estado == "habilidade") _texto = "Habilidades de " + atual.nome + "     Vigor " + string(atual.vigor) + "/" + string(atual.vigor_max());   // <<< NOVO
var _alt = max(28, string_height_ext(_texto, 18, 352) + 12);
desenhar_caixa(132, 8, 508, 8 + _alt);
draw_text_ext(144, 14, _texto, 18, 352);

// ---------- SETA E DICA DO ALVO ----------
draw_set_halign(fa_center);
for (var i = 0; i < array_length(_alvos); i++) {                 // <<< NOVO: uma seta, ou uma em cada se pega todos
    var _al = _alvos[i];
    if (_al.lado != "inimigo" || (!_todos && _al != _alvo_atual)) continue;
    var _bx = _al.pos_x;
    var _by = _al.pos_y - _al.tam * (_al.caido ? 0.9 : 1) - 14 + sin(current_time / 120) * 3;
    draw_set_color(_dourado);
    draw_triangle(_bx - 8, _by, _bx + 8, _by, _bx, _by + 10, false);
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
if (estado == "menu" || estado == "item" || estado == "habilidade" || estado == "alvo" || estado == "fim") desenhar_caixa(132, 266, 508, 352);
draw_set_halign(fa_left);
var _dica = "";

if (estado == "menu") {
    for (var i = 0; i < array_length(menu_opcoes); i++) {
        var _r = comando_rect(i), _sel = (i == menu_sel);
        var _txt = menu_opcoes[i];
        if (_sel) {
            draw_set_alpha(0.18); draw_set_color(_dourado);
            draw_rectangle(_r[0], _r[1], _r[2], _r[3], false);
            draw_set_alpha(1);
        }
        draw_set_color(_sel ? _dourado : _cinza);
        draw_text(_r[0] + 20, _r[1] + 1, _txt);
        if (_sel) draw_text(_r[0] + 6, _r[1] + 1, ">");
    }
    switch (menu_sel) {
        case 0: _dica = "Golpe de " + golpe_nome(atual.tipo_ataque()); break;
        case 1: _dica = "Escolher uma habilidade   (Vigor " + string(atual.vigor) + "/" + string(atual.vigor_max()) + ")";   // <<< NOVO
        break;
        case 2: _dica = "Usar algo da mochila"; break;
        case 3: _dica = "Metade do dano e não pode ser derrubado"; break;
        case 4: _dica = cfg.pode_fugir ? "Tentar escapar da luta" : "Não há como fugir desta luta"; break;
    }
} else if (estado == "habilidade") {
    // <<< NOVO: nome à esquerda, custo em Vigor à direita; apagada se não der para usar
    var _azul = make_color_rgb(120, 190, 255);
    var _pagh = (hab_sel div 6) * 6;
    for (var i = _pagh; i < min(_pagh + 6, array_length(hab_lista)); i++) {
        var _r = item_rect(i), _sel = (i == hab_sel);
        var _hb = global.habilidades[$ hab_lista[i]];
        var _pode = (habilidade_impedida(_hb) == "");
        if (_sel) {
            draw_set_alpha(0.18); draw_set_color(_dourado);
            draw_rectangle(_r[0], _r[1], _r[2], _r[3], false);
            draw_set_alpha(1);
        }
        draw_set_alpha(_pode ? 1 : 0.45);
        draw_set_color(_sel ? _dourado : _cinza);
        if (_sel) draw_text(_r[0] + 5, _r[1] + 1, ">");
        texto_ajustado(_r[0] + 17, _r[1] + 1, _hb.nome, 134);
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
        draw_set_color(_sel ? _dourado : _cinza);
        draw_text(_r[0] + 20, _r[1] + 1, global.itens[$ _id].nome + " x" + string(inv_contar(_id)));
        if (_sel) draw_text(_r[0] + 6, _r[1] + 1, ">");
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
    desenhar_caixa(_tx, _ty, _tx + _tw, _ty + _th);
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
