/// obj_porta — Draw
if (!pronto) preparar();
if (tipo == "invisivel") exit;

var _f = dados.sub + floor(quadro);
if (spr != -1) {
    desenhar_canto(spr, _f, x + dados.ox, y + dados.oy);
} else {
    draw_set_color(dados.cor);
    draw_rectangle(x + 1, y + dados.oy, x + TILE - 2, y + TILE - 1, false);
    if (estado != "fechada" || dados.modo == "pisar") {
        draw_set_color(c_black);
        draw_rectangle(x + 3, y + dados.oy + 3, x + TILE - 4, y + TILE - 1, false);
    }
    draw_set_color(c_white);
}

// cadeado em cima das portas trancadas por chave
if (chave != "" && !destrancada && estado == "fechada") {
    var _cad = asset_get_index("spr_cadeado");
    var _bob = (current_time div 400) mod 2;
    if (_cad != -1) desenhar_canto(_cad, 0, x + 4, y - 4 + _bob);
    else {
        draw_set_color(make_color_rgb(236, 190, 70));
        draw_rectangle(x + 5, y - 2 + _bob, x + 10, y + 3 + _bob, false);
        draw_set_color(c_white);
    }
}