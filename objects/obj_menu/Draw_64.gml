/// obj_menu — Draw GUI
usar_fonte();
draw_set_halign(fa_left);
draw_set_valign(fa_top);

var _p       = global.grupo[membro];
var _dourado = make_color_rgb(255, 220, 140);
var _cinza   = make_color_rgb(170, 170, 185);

// fundo escurecido
draw_set_alpha(0.6);
draw_set_color(c_black);
draw_rectangle(0, 0, GUI_W, GUI_H, false);
draw_set_alpha(1);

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
var _orig = _p.equipado[slot_sel];
if (_previa != undefined) _p.equipado[slot_sel] = (_previa == "") ? undefined : _previa;
var _giros = [DIR.BAIXO, DIR.ESQUERDA, DIR.CIMA, DIR.DIREITA];
var _giro  = _giros[(current_time div 1500) mod 4];
desenhar_personagem(_p, 106 - 64, 70, _giro, current_time / 300, 8);
_p.equipado[slot_sel] = _orig;

draw_set_color(c_white);
draw_text(106, 212, "Vida " + string(_p.vida) + " / " + string(_p.stat("vida_max")));
draw_text(106, 232, "XP " + string(_p.xp) + " / " + string(_p.xp_proximo()));
draw_set_color(_cinza);
draw_text(106, 250, "Vigor " + string(_p.vigor) + " / " + string(_p.vigor_max()));   // <<< NOVO
var _habs = _p.habilidades();                                                        // <<< NOVO
draw_set_color(_dourado);
for (var i = 0; i < array_length(_habs); i++) draw_text(106, 270 + i * 15, global.habilidades[$ _habs[i]].nome);
draw_set_color(_cinza);
if (array_length(global.grupo) > 1) draw_text(106, 318, "<   trocar   >");
draw_set_halign(fa_left);

// ---------- PAINEL 2: slots ou lista de itens ----------
desenhar_caixa(212, 12, 440, 348);
if (modo == "slots") {
    draw_set_color(_dourado);
    draw_text(226, 22, "Equipamento");
    for (var i = 0; i < SLOT.TOTAL; i++) {
        var _y   = 52 + i * 44;
        var _sel = (i == slot_sel);
        var _id  = _p.equipado[i];
        draw_set_color(_sel ? _dourado : _cinza);
        draw_text(240, _y, nomes_slot[i]);
        draw_set_color(_sel ? c_white : make_color_rgb(130, 130, 145));
        draw_text(240, _y + 18, (_id == undefined) ? "- vazio -" : global.itens[$ _id].nome);
        if (_sel) { draw_set_color(_dourado); draw_text(224, _y, ">"); }
    }
} else {
    draw_set_color(_dourado);
    draw_text(226, 22, nomes_slot[slot_sel]);
    for (var i = 0; i < array_length(lista); i++) {
        var _y   = 52 + i * 22;
        var _sel = (i == lista_sel);
        var _txt = (lista[i] == "") ? "(remover)" : global.itens[$ lista[i]].nome + "  x" + string(inv_contar(lista[i]));
        draw_set_color(_sel ? _dourado : _cinza);
        draw_text(240, _y, _txt);
        if (_sel) draw_text(224, _y, ">");
    }
    if (_previa != "") {
        draw_set_color(_cinza);
        draw_text_ext(226, 290, global.itens[$ _previa].desc, 18, 200);
    }
}

// ---------- PAINEL 3: status (com comparação) ----------
desenhar_caixa(452, 12, 628, 348);
draw_set_color(_dourado);
draw_text(466, 22, "Status");
for (var i = 0; i < array_length(stats); i++) {
    var _s = stats[i];
    var _y = 56 + i * 30;
    draw_set_color(_cinza);
    draw_text(466, _y, nomes_stat[i]);
    draw_set_color(c_white);
    draw_text(560, _y, string(_p.stat(_s)));

    if (_previa != undefined) {
        var _dif = item_bonus(_previa, _s) - item_bonus(_orig, _s);
        if (_dif != 0) {
            draw_set_color(_dif > 0 ? make_color_rgb(120, 230, 120) : make_color_rgb(240, 110, 110));
            draw_text(592, _y, (_dif > 0 ? "+" : "") + string(_dif));
        }
    }
}
draw_set_color(_dourado);
draw_text(466, 230, "Ouro: " + string(global.ouro));
draw_set_color(_cinza);
draw_text_ext(466, 270, tecla_da_acao("confirmar") + ": escolher\n" + tecla_da_acao("voltar") + ": voltar\n" + tecla_da_acao("menu") + ": fechar", 18, 150);
draw_set_color(c_white);
