/// obj_menu — Draw GUI
usar_fonte();
draw_set_halign(fa_left);
draw_set_valign(fa_top);

var _p       = global.grupo[membro];
var _dourado = make_color_rgb(255, 220, 140);
var _cinza   = make_color_rgb(170, 170, 185);

// fundo escurecido
ui_escurecer(0.6);   // <<< NOVO

// Item "em prévia" (o que está selecionado na lista)
var _previa = (modo == "lista") ? lista[lista_sel] : undefined;

// ---------- PAINEL 1: personagem ----------
desenhar_caixa(12, 12, 200, 348);
draw_set_halign(fa_center);
draw_set_color(_dourado);
draw_text(106, 22, _p.nome);
draw_set_color(_cinza);
draw_text(106, 42, global.racas[$ _p.raca].nome + "  -  Nv " + string(_p.nivel));

// Boneco grande. Na lista, mostra como ficaria com o item novo (prévia estética)
ui_pedestal(106, 196, 58);   // <<< NOVO
var _orig = _p.equipado[slot_sel];
if (_previa != undefined) _p.equipado[slot_sel] = (_previa == "") ? undefined : _previa;
var _giros = [DIR.BAIXO, DIR.ESQUERDA, DIR.CIMA, DIR.DIREITA];
var _giro  = _giros[(current_time div 1500) mod 4];
desenhar_personagem(_p, 106 - 48, 102, _giro, current_time / 300, 6);   // <<< NOVO: mais alto, escala menor
_p.equipado[slot_sel] = _orig;

draw_set_color(c_white);
var _pv = _p.vida / _p.stat("vida_max") * 100;
var _cv = (_pv > 50) ? make_color_rgb(58, 138, 62) : ((_pv > 25) ? make_color_rgb(168, 112, 30) : make_color_rgb(160, 36, 42));
ui_barra(40, 211, 172, 225, _pv, _cv, _cv);   // <<< NOVO: número dentro da barra
ui_barra(40, 231, 172, 245, _p.xp / _p.xp_proximo() * 100, make_color_rgb(46, 74, 150), make_color_rgb(60, 100, 190));
ui_barra(40, 251, 172, 265, _p.vigor / _p.vigor_max() * 100, make_color_rgb(30, 96, 130), make_color_rgb(40, 130, 160));
ui_icone(ICONE.CORACAO, 20, 210);  ui_icone(ICONE.XP, 20, 230);  ui_icone(ICONE.VIGOR, 20, 250);
draw_set_color(c_white);
draw_text(106, 210, "Vida " + string(_p.vida) + " / " + string(_p.stat("vida_max")));
draw_text(106, 230, "XP " + string(_p.xp) + " / " + string(_p.xp_proximo()));
draw_text(106, 250, "Vigor " + string(_p.vigor) + " / " + string(_p.vigor_max()));   // <<< NOVO
var _habs = _p.habilidades();                                                        // <<< NOVO
draw_set_color(_dourado);
for (var i = 0; i < array_length(_habs); i++) draw_text(106, 269 + i * 13, global.habilidades[$ _habs[i]].nome);
draw_set_color(_cinza);
if (array_length(global.grupo) > 1) { draw_text(106, 326, "trocar"); ui_seta(66, 334, -1); ui_seta(146, 334, 1); }
draw_set_halign(fa_left);

// ---------- PAINEL 2: slots ou lista de itens ----------
desenhar_caixa(212, 12, 440, 348);
if (modo == "slots") {
    draw_set_color(_dourado);
    ui_secao(226, 22, 428, "Equipamento");
    var _ic = [ICONE.ELMO, ICONE.ARMADURA, ICONE.ESPADA, ICONE.ESCUDO, ICONE.ANEL];   // <<< NOVO
    for (var i = 0; i < SLOT.TOTAL; i++) {
        var _y   = 52 + i * 44;
        var _sel = (i == slot_sel);
        var _id  = _p.equipado[i];
        ui_moldura(_sel ? UI.PLACA : UI.BOTAO, 222, _y - 3, 430, _y + 38, _sel ? 1 : 0.8);   // <<< NOVO
        ui_moldura(UI.QUADRO, 228, _y + 2, 259, _y + 33);
        if (_id == undefined) ui_icone(_ic[i], 236, _y + 10, 1, make_color_rgb(90, 84, 104));   // vazio: só a silhueta
        else                  item_desenhar(_id, 232, _y + 6);                                  // <<< NOVO: o desenho do item
        draw_set_color(_sel ? _dourado : _cinza);
        draw_text(268, _y, nomes_slot[i]);
        draw_set_color(_sel ? c_white : make_color_rgb(130, 130, 145));
        texto_ajustado(268, _y + 17, (_id == undefined) ? "- vazio -" : global.itens[$ _id].nome, 154);
    }
} else {
    draw_set_color(_dourado);
    ui_secao(226, 22, 428, nomes_slot[slot_sel]);
    for (var i = 0; i < array_length(lista); i++) {
        var _y   = 52 + i * 22;
        var _sel = (i == lista_sel);
        var _txt = (lista[i] == "") ? "(remover)" : global.itens[$ lista[i]].nome + "  x" + string(inv_contar(lista[i]));
        if (_sel) { ui_selecao(222, _y - 2, 430, _y + 18); ui_cursor(228, _y); }   // <<< NOVO
        draw_set_color(_sel ? _dourado : _cinza);
        if (lista[i] != "") item_desenhar(lista[i], 244, _y - 4);   // <<< NOVO
        texto_ajustado((lista[i] == "") ? 246 : 272, _y, _txt, 154);
    }
    if (_previa != "") {
        draw_set_color(_cinza);
        ui_ornamento(326, 270, 190);                        // <<< NOVO: o item de perto, ao lado da descrição
        ui_moldura(UI.QUADRO, 222, 280, 278, 336);
        item_desenhar(_previa, 226, 284, 2);
        draw_set_color(_cinza);
        draw_text_ext(286, 284, global.itens[$ _previa].desc, 16, 144);
    }
}

// ---------- PAINEL 3: status (com comparação) ----------
desenhar_caixa(452, 12, 628, 348);
draw_set_color(_dourado);
ui_secao(466, 22, 616, "Status");
var _ic_st = { vida_max: ICONE.CORACAO, ataque: ICONE.ESPADA, defesa: ICONE.ESCUDO, magia: ICONE.MAGIA, agilidade: ICONE.BOTA };   // <<< NOVO
for (var i = 0; i < array_length(stats); i++) {
    var _s = stats[i];
    var _y = 56 + i * 30;
    draw_set_color(_cinza);
    ui_icone(_ic_st[$ _s] ?? ICONE.XP, 464, _y);
    draw_text(484, _y, nomes_stat[i]);
    draw_set_color(c_white);
    draw_text(566, _y, string(_p.stat(_s)));

    if (_previa != undefined) {
        var _dif = item_bonus(_previa, _s) - item_bonus(_orig, _s);
        if (_dif != 0) {
            draw_set_color(_dif > 0 ? make_color_rgb(120, 230, 120) : make_color_rgb(240, 110, 110));
            draw_text(594, _y, (_dif > 0 ? "+" : "") + string(_dif));
        }
    }
}
draw_set_color(_dourado);
ui_ornamento(540, 218, 150);
ui_icone(ICONE.OURO, 464, 230);
draw_set_color(_dourado);
draw_text(486, 230, "Ouro: " + string(global.ouro));
draw_set_color(_cinza);
draw_text_ext(466, 270, tecla_da_acao("confirmar") + ": escolher\n" + tecla_da_acao("voltar") + ": voltar\n" + tecla_da_acao("menu") + ": fechar", 18, 150);
draw_set_color(c_white);
