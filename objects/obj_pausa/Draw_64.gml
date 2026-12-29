/// obj_pausa — Draw GUI
usar_fonte();
var _dourado = make_color_rgb(255, 220, 140);
var _cinza   = make_color_rgb(180, 175, 195);
var _verde   = make_color_rgb(120, 220, 120);
var _ok      = tecla_da_acao("confirmar");
var _vol     = tecla_da_acao("voltar");

// fundo: o jogo continua aparecendo, escurecido
draw_set_alpha(0.55);
draw_set_color(c_black);
draw_rectangle(0, 0, GUI_W, GUI_H, false);
draw_set_alpha(1);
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
draw_text(fechar_rect[0] - 12, py1 + 17,
    "Ouro: " + string(global.ouro) + "    Dia " + string(global.dia) + ", " + ciclo_hora_texto() +
    " (" + ciclo_periodo() + ")    " + dificuldade().nome);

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
    if (_ativa) desenhar_caixa(_r[0], _r[1], _r[2], _r[3]);
    else if (mouse_sobre(_r[0], _r[1], _r[2], _r[3])) {
        draw_set_alpha(0.25); draw_set_color(_dourado);
        draw_roundrect_ext(_r[0], _r[1], _r[2], _r[3], 10, 10, false);
        draw_set_alpha(1);
    }
    draw_set_halign(fa_center);
    draw_set_color(_ativa ? _dourado : _cinza);
    var _rot = abas[i];
    if (_ativa && foco == "barra") _rot = "< " + _rot + " >";
    draw_text((_r[0] + _r[2]) / 2, (_r[1] + _r[3]) / 2, _rot);
}
draw_set_color(make_color_rgb(214, 182, 120));
draw_line(px1 + 12, 74, px2 - 12, 74);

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
            else if (mouse_sobre(_r[0], _r[1], _r[2], _r[3])) {
                draw_set_alpha(0.2); draw_set_color(_dourado);
                draw_roundrect_ext(_r[0], _r[1], _r[2], _r[3], 10, 10, false);
                draw_set_alpha(1);
            }
            desenhar_personagem(_p, _r[0] + 6, _r[1] + 3, DIR.BAIXO, 0, 2);
            draw_set_halign(fa_left);
            draw_set_color(_s ? _dourado : c_white);
            draw_text(_r[0] + 44, _r[1] + 11, _p.nome);
            draw_set_color(_cinza);
            draw_text(_r[0] + 44, _r[1] + 27, "Nv " + string(_p.nivel));
            draw_healthbar(_r[0] + 86, _r[1] + 24, _r[2] - 8, _r[1] + 30,
                _p.vida / _p.stat("vida_max") * 100, c_black, c_red, c_lime, 0, true, true);
        }

        var _p   = global.grupo[membro];
        var _rac = global.racas[$ _p.raca];

        // boneco grande
        desenhar_caixa(204, 86, 352, cy2);
        var _giros = [DIR.BAIXO, DIR.ESQUERDA, DIR.CIMA, DIR.DIREITA];
        desenhar_personagem(_p, 278 - 64, 100, _giros[(tempo div 90) mod 4], tempo / 20, 8);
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
            draw_healthbar(222, 306, 334, 312, (_ap + 100) / 2, c_black,
                make_color_rgb(200, 60, 60), make_color_rgb(255, 160, 200), 0, true, true);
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
        draw_text(_sx + 80, 102, "XP");
        draw_healthbar(_sx + 104, 98, cx2 - 16, 106, _p.xp / _p.xp_proximo() * 100,
            c_black, make_color_rgb(80, 120, 220), make_color_rgb(120, 170, 255), 0, true, true);
        draw_text(_sx + 80, 122, "Vida");
        draw_healthbar(_sx + 104, 118, cx2 - 70, 126, _p.vida / _p.stat("vida_max") * 100,
            c_black, c_red, c_lime, 0, true, true);
        draw_set_color(c_white);
        draw_set_halign(fa_right);
        draw_text(cx2 - 16, 122, string(_p.vida) + "/" + string(_p.stat("vida_max")));

        var _st = [["Ataque", "ataque"], ["Defesa", "defesa"], ["Magia", "magia"], ["Agilidade", "agilidade"]];
        for (var i = 0; i < 4; i++) {
            var _colx = _sx + (i mod 2) * 116;
            var _liny = 148 + (i div 2) * 18;
            draw_set_halign(fa_left);
            draw_set_color(_cinza);
            draw_text(_colx, _liny, _st[i][0]);
            draw_set_halign(fa_right);
            draw_set_color(c_white);
            draw_text(_colx + 100, _liny, string(_p.stat(_st[i][1])));
        }
        draw_set_halign(fa_left);
        draw_set_color(_dourado);
        draw_text(_sx, 185, "Habilidades   (Vigor " + string(_p.vigor) + "/" + string(_p.vigor_max()) + ")");   // <<< NOVO
        draw_set_color(c_white);
        texto_ajustado(_sx, 200, habilidades_texto(_p), cx2 - 14 - _sx);   // <<< NOVO

        draw_set_color(_dourado);
        draw_text(_sx, 218, "Equipamento");
        var _nomes_slot = ["Cabeça", "Corpo", "Arma", "Escudo", "Acessório"];
        for (var s = 0; s < SLOT.TOTAL; s++) {
            var _id = _p.equipado[s];
            draw_set_color(_cinza);
            draw_text(_sx, 234 + s * 16, _nomes_slot[s]);
            draw_set_color((_id == undefined) ? make_color_rgb(110, 110, 125) : c_white);
            draw_text(_sx + 90, 234 + s * 16, (_id == undefined) ? "-" : global.itens[$ _id].nome);
        }
        draw_set_color(_cinza);
        if (_p.comp != "") {
            var _cd = global.companheiros[$ _p.comp];
            draw_text(_sx, cy2 - 26, "Gosta: " + _cd.gosta);
            draw_text(_sx, cy2 - 10, "Não gosta: " + _cd.nao_gosta);
        } else {
            draw_text(_sx, cy2 - 12, "Troque os itens com " + tecla_da_acao("menu") + " durante o jogo");
        }
    break;

    // =================================================================
    case 1: // MAPA — um mapa de papel em cima de uma mesa de madeira, com bússola
        // ---------------- MESA ----------------
        var _tx1 = cx1, _ty1 = 78, _tx2 = cx2, _ty2 = cy2;
        var _tabuas = [make_color_rgb(112, 72, 42), make_color_rgb(100, 63, 36), make_color_rgb(120, 78, 46)];
        for (var _py = _ty1; _py < _ty2; _py += 18) {
            var _ti = ((_py - _ty1) div 18);
            draw_set_color(_tabuas[_ti mod 3]);
            draw_rectangle(_tx1, _py, _tx2, min(_py + 17, _ty2), false);
            // veios da madeira
            draw_set_color(merge_color(_tabuas[_ti mod 3], c_black, 0.18));
            for (var k = 0; k < 3; k++) {
                var _gx = _tx1 + ((_ti * 97 + k * 181) mod (_tx2 - _tx1 - 80));
                draw_line(_gx, _py + 5 + k * 4, _gx + 50 + k * 20, _py + 5 + k * 4);
            }
            // fresta entre as tábuas e pregos
            draw_set_color(make_color_rgb(60, 36, 18));
            draw_line(_tx1, _py + 17, _tx2, _py + 17);
            draw_set_color(make_color_rgb(150, 140, 120));
            draw_rectangle(_tx1 + 8, _py + 8, _tx1 + 9, _py + 9, false);
            draw_rectangle(_tx2 - 9, _py + 8, _tx2 - 8, _py + 9, false);
        }

        // ---------------- PAPEL ----------------
        var _p1x = 66, _p1y = 88, _p2x = GUI_W - 66, _p2y = cy2 - 8;
        var _papel = make_color_rgb(232, 214, 168);
        var _tinta = make_color_rgb(80, 52, 28);
        // sombra na mesa
        draw_set_alpha(0.35); draw_set_color(c_black);
        draw_rectangle(_p1x + 5, _p1y + 6, _p2x + 5, _p2y + 6, false);
        draw_set_alpha(1);
        // folha
        draw_set_color(_papel);
        draw_rectangle(_p1x, _p1y, _p2x, _p2y, false);
        // bordas envelhecidas
        for (var i = 0; i < 7; i++) {
            draw_set_alpha(0.16 * (1 - i / 7));
            draw_set_color(make_color_rgb(140, 95, 45));
            draw_rectangle(_p1x + i, _p1y + i, _p2x - i, _p2y - i, true);
        }
        // mancha de caneca no canto
        draw_set_alpha(0.12); draw_set_color(make_color_rgb(120, 80, 40));
        draw_circle(_p1x + 70, _p2y - 34, 16, true);
        draw_circle(_p1x + 70, _p2y - 34, 15, true);
        draw_set_alpha(1);
        // canto dobrado (embaixo, à direita)
        draw_set_color(_tabuas[0]);
        draw_triangle(_p2x - 20, _p2y + 1, _p2x + 1, _p2y - 20, _p2x + 1, _p2y + 1, false);
        draw_set_color(make_color_rgb(205, 185, 140));
        draw_triangle(_p2x - 20, _p2y, _p2x, _p2y - 20, _p2x - 20, _p2y - 20, false);
        draw_set_color(make_color_rgb(150, 120, 80));
        draw_line(_p2x - 20, _p2y, _p2x, _p2y - 20);

        // título escrito à mão
        draw_set_halign(fa_center);
        usar_fonte_titulo();
        draw_set_color(_tinta);
        draw_text_transformed(GUI_W / 2, _p1y + 18, nome_sala(room), 0.5, 0.5, 0);
        usar_fonte();

        // ---------------- MAPA DESENHADO NO PAPEL ----------------
        var _aw = (_p2x - _p1x) - 150, _ah = (_p2y - _p1y) - 78;
        var _esc = min(_aw / room_width, _ah / room_height);
        var _mw = room_width * _esc, _mh = room_height * _esc;
        var _ox = GUI_W / 2 - _mw / 2, _oy = _p1y + 36 + (_ah - _mh) / 2;
        var _t = TILE * _esc;

        draw_set_color(make_color_rgb(214, 196, 148));
        draw_rectangle(_ox, _oy, _ox + _mw, _oy + _mh, false);
        // <<< NOVO: paredes feitas com tiles (casas, masmorra e o muro da vila)
        var _lay = layer_get_id("Colisao"), _tm = (_lay == -1) ? -1 : layer_tilemap_get_id(_lay);
        if (_tm != -1) {
            draw_set_color(make_color_rgb(125, 110, 95));
            for (var _tx = 0; _tx < room_width div TILE; _tx++) for (var _ty = 0; _ty < room_height div TILE; _ty++) {
                if (tilemap_get(_tm, _tx, _ty) > 0) draw_rectangle(_ox + _tx * _t, _oy + _ty * _t, _ox + (_tx + 1) * _t, _oy + (_ty + 1) * _t, false);
            }
        }
        // <<< NOVO: ruas, praças e lagos vêm das camadas de tiles (ts_vila)
        var _camadas = [["Estrada", make_color_rgb(178, 140, 92)], ["Calcada", make_color_rgb(150, 146, 152)], ["Colisao", make_color_rgb(70, 146, 190)]];
        for (var c = 0; c < 3; c++) {
            draw_set_color(_camadas[c][1]);
            for (var _tx = 0; _tx < room_width; _tx += TILE) for (var _ty = 0; _ty < room_height; _ty += TILE) {
                var _tl = tile_em(_camadas[c][0], _tx + TILE / 2, _ty + TILE / 2);
                if (_tl <= 0 || (c == 2 && (!sala_ao_ar_livre() || _tl < 80 || _tl > 95))) continue;   // na Colisao, só os tiles de água
                draw_rectangle(_ox + _tx * _esc, _oy + _ty * _esc, _ox + _tx * _esc + _t, _oy + _ty * _esc + _t, false);
            }
        }
        with (obj_caminho) { draw_set_color(make_color_rgb(178, 140, 92)); draw_rectangle(_ox + x * _esc, _oy + y * _esc, _ox + x * _esc + _t, _oy + y * _esc + _t, false); }
        with (obj_mato)    { draw_set_color(make_color_rgb(150, 165, 105)); draw_rectangle(_ox + x * _esc, _oy + y * _esc, _ox + x * _esc + _t, _oy + y * _esc + _t, false); }
        with (obj_parede) {
            var _cx0 = _ox + x * _esc, _cy0 = _oy + y * _esc;
            if (object_index == obj_arvore) {
                draw_set_color(make_color_rgb(95, 120, 70));
                draw_circle(_cx0 + _t / 2, _cy0 + _t / 2, _t / 2, false);
            } else {
                var _c = make_color_rgb(125, 110, 95);
                if (object_index == obj_casa)    _c = make_color_rgb(150, 105, 65);
                if (object_index == obj_telhado) _c = make_color_rgb(165, 80, 55);
                if (object_index == obj_tenda)   _c = make_color_rgb(190, 165, 120);
                draw_set_color(_c);
                draw_rectangle(_cx0, _cy0, _cx0 + _t, _cy0 + _t, false);
            }
        }
        // moldura a tinta
        draw_set_color(_tinta);
        draw_rectangle(_ox - 2, _oy - 2, _ox + _mw + 2, _oy + _mh + 2, true);
        draw_rectangle(_ox - 4, _oy - 4, _ox + _mw + 4, _oy + _mh + 4, true);

        // NPCs, inimigos e jogador (o nome aparece ao passar o mouse)
        var _dica_mapa = "";
        with (obj_npc) {
            var _mx = _ox + (x + TILE / 2) * _esc, _my = _oy + (y + TILE / 2) * _esc;
            draw_set_color(_tinta);
            draw_circle(_mx, _my, 5, false);
            draw_set_color(make_color_rgb(240, 200, 70));
            draw_circle(_mx, _my, 3.5, false);
            if (point_distance(mouse_gui_x(), mouse_gui_y(), _mx, _my) < 7) _dica_mapa = nome;
        }
        with (obj_inimigo_mapa) {
            var _mx = _ox + (x + TILE / 2) * _esc, _my = _oy + (y + TILE / 2) * _esc;
            draw_set_color(make_color_rgb(170, 30, 30));      // um "X" vermelho de tinta
            draw_line_width(_mx - 4, _my - 4, _mx + 4, _my + 4, 2);
            draw_line_width(_mx - 4, _my + 4, _mx + 4, _my - 4, 2);
            if (point_distance(mouse_gui_x(), mouse_gui_y(), _mx, _my) < 7) _dica_mapa = "Perigo: " + visual.nome;
        }
        if (instance_exists(obj_player)) {
            var _px = _ox + (obj_player.x + TILE / 2) * _esc, _py2 = _oy + (obj_player.y + TILE / 2) * _esc;
            var _pul = 5 + sin(tempo / 8) * 1.5;
            draw_set_color(_tinta);
            draw_circle(_px, _py2, _pul + 1, false);
            draw_set_color(make_color_rgb(70, 140, 255));
            draw_circle(_px, _py2, _pul - 1, false);
            if (point_distance(mouse_gui_x(), mouse_gui_y(), _px, _py2) < 8) _dica_mapa = "Você está aqui";
        }

        // legenda escrita no pé da folha
        var _leg = [[make_color_rgb(70, 140, 255), "Você"], [make_color_rgb(240, 200, 70), "Pessoas"],
                    [make_color_rgb(170, 30, 30), "Perigo"], [make_color_rgb(150, 165, 105), "Mato"],
                    [make_color_rgb(150, 105, 65), "Casas"]];
        var _lx = GUI_W / 2 - 215;
        draw_set_halign(fa_left);
        for (var i = 0; i < array_length(_leg); i++) {
            draw_set_color(_leg[i][0]);
            draw_circle(_lx + 6, _p2y - 15, 4, false);
            draw_set_color(_tinta);
            draw_text(_lx + 15, _p2y - 15, _leg[i][1]);
            _lx += 88;
        }

        // ---------------- BÚSSOLA (canto superior esquerdo do papel) ----------------
        var _bx = _p1x + 38, _by = _p1y + 40, _br = 28;
        draw_set_alpha(0.35); draw_set_color(c_black);
        draw_circle(_bx + 3, _by + 4, _br, false);
        draw_set_alpha(1);
        draw_set_color(make_color_rgb(150, 110, 45));          // aro de latão
        draw_circle(_bx, _by, _br, false);
        draw_set_color(make_color_rgb(200, 160, 70));
        draw_circle(_bx, _by, _br - 2, false);
        draw_set_color(make_color_rgb(240, 228, 195));         // mostrador
        draw_circle(_bx, _by, _br - 5, false);
        draw_set_color(_tinta);
        draw_circle(_bx, _by, _br - 5, true);
        for (var a = 0; a < 360; a += 45) {                    // marcações
            var _r1 = (a mod 90 == 0) ? _br - 11 : _br - 8;
            draw_line(_bx + lengthdir_x(_r1, a), _by + lengthdir_y(_r1, a), _bx + lengthdir_x(_br - 5, a), _by + lengthdir_y(_br - 5, a));
        }
        draw_set_halign(fa_center);
        draw_set_valign(fa_middle);
        draw_text_transformed(_bx, _by - _br + 12, "N", 0.75, 0.75, 0);
        draw_text_transformed(_bx, _by + _br - 12, "S", 0.75, 0.75, 0);
        draw_text_transformed(_bx + _br - 12, _by, "L", 0.75, 0.75, 0);
        draw_text_transformed(_bx - _br + 12, _by, "O", 0.75, 0.75, 0);
        // agulha (balança de leve, como uma bússola de verdade)
        var _ang = 90 + sin(tempo / 25) * 5;
        var _nx = _bx + lengthdir_x(14, _ang), _ny = _by + lengthdir_y(14, _ang);
        var _agx = _bx - lengthdir_x(14, _ang), _agy = _by - lengthdir_y(14, _ang);
        var _lx1 = _bx + lengthdir_x(3, _ang + 90), _ly1 = _by + lengthdir_y(3, _ang + 90);
        var _lx2 = _bx + lengthdir_x(3, _ang - 90), _ly2 = _by + lengthdir_y(3, _ang - 90);
        draw_set_color(make_color_rgb(200, 40, 40));
        draw_triangle(_nx, _ny, _lx1, _ly1, _lx2, _ly2, false);
        draw_set_color(make_color_rgb(70, 70, 80));
        draw_triangle(_agx, _agy, _lx1, _ly1, _lx2, _ly2, false);
        draw_set_color(make_color_rgb(200, 160, 70));
        draw_circle(_bx, _by, 2, false);

        // selo de cera (canto superior direito)
        draw_set_color(make_color_rgb(150, 25, 30));
        draw_circle(_p2x - 26, _p1y + 24, 11, false);
        draw_set_color(make_color_rgb(185, 45, 45));
        draw_circle(_p2x - 27, _p1y + 23, 8, false);
        draw_set_color(make_color_rgb(120, 20, 25));
        draw_text_transformed(_p2x - 27, _p1y + 23, "P", 0.8, 0.8, 0);

        // dica ao passar o mouse
        if (_dica_mapa != "") {
            var _tw = string_width(_dica_mapa) + 16;
            var _tx = clamp(mouse_gui_x() + 10, cx1, cx2 - _tw);
            desenhar_caixa(_tx, mouse_gui_y() - 26, _tx + _tw, mouse_gui_y() - 6);
            draw_set_color(c_white);
            draw_text(_tx + _tw / 2, mouse_gui_y() - 16, _dica_mapa);
        }
    break;

    // =================================================================
    case 2: // HISTÓRIA
        for (var i = 0; i < array_length(global.capitulos); i++) {
            var _r = hist_rect(i);
            var _desc = (i <= global.capitulo);
            var _s = (i == hist_sel);
            if (_s) desenhar_caixa(_r[0], _r[1], _r[2], _r[3]);
            draw_set_halign(fa_left);
            var _cor = _cinza;
            if (i == global.capitulo) _cor = _dourado;
            else if (!_desc) _cor = make_color_rgb(100, 100, 115);
            draw_set_color(_cor);
            var _tit = _desc ? global.capitulos[i].titulo : "???";
            draw_text(_r[0] + 10, (_r[1] + _r[3]) / 2, "Cap. " + string(i + 1) + "  " + _tit);
            if (i < global.capitulo) {
                draw_set_halign(fa_right);
                draw_set_color(_verde);
                draw_text(_r[2] - 8, (_r[1] + _r[3]) / 2, "ok");
            }
        }

        // reputação na vila
        draw_set_halign(fa_left);
        draw_set_color(_cinza);
        draw_text(36, 232, "Reputação na vila");
        draw_set_color(reputacao_cor());
        draw_text(36, 252, reputacao_nome() + "  (" + string(global.reputacao) + ")");
        draw_healthbar(36, 266, 252, 274, (global.reputacao + 100) / 2, c_black,
            make_color_rgb(200, 60, 60), make_color_rgb(255, 220, 120), 0, true, true);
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
            draw_text(282, _ty, "Objetivo atual:");
            draw_set_color(c_white);
            draw_text_ext(282, _ty + 20, _cap.objetivo, 17, cx2 - 300);
        } else {
            draw_set_color(_verde);
            draw_text(282, _ty, "Capítulo concluído");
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
            else {
                draw_set_alpha(0.35); draw_set_color(c_black);
                draw_roundrect_ext(_r[0], _r[1], _r[2], _r[3], 12, 12, false);
                draw_set_alpha(1);
            }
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
    draw_set_alpha(0.6); draw_set_color(c_black);
    draw_rectangle(0, 0, GUI_W, GUI_H, false);
    draw_set_alpha(1);
    desenhar_caixa(GUI_W / 2 - 170, 112, GUI_W / 2 + 170, 284);
    draw_set_halign(fa_center);
    draw_set_color(_dourado);
    draw_text(GUI_W / 2, 134, "Voltar ao menu principal?");
    draw_set_color(_cinza);
    draw_text(GUI_W / 2, 156, "O progresso não salvo será perdido.");
    for (var i = 0; i < array_length(conf_opcoes); i++) {
        var _r = conf_rect(i);
        var _s = (i == conf_sel);
        if (_s) desenhar_caixa(_r[0], _r[1], _r[2], _r[3]);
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
