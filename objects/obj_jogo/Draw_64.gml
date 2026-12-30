/// obj_jogo — Draw GUI
// Relógio do ciclo de dia/noite (canto superior direito)
ciclo_hud();

// Banner de "novo capítulo"
if (aviso_t > 0 && room_get_name(room) != "rm_combate") {
    var _a = min(1, aviso_t / 30, (240 - aviso_t) / 30);
    usar_fonte();
    // <<< NOVO: faixa que some dos lados
    ui_faixa(38, 100, make_color_rgb(33, 22, 44), _a * 0.92);
    ui_faixa(38, 40, make_color_rgb(214, 172, 104), _a);
    ui_faixa(98, 100, make_color_rgb(214, 172, 104), _a);
    draw_set_alpha(_a);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_set_color(make_color_rgb(200, 190, 170));
    draw_text(GUI_W / 2, 56, "Novo capítulo");
    usar_fonte_titulo();
    draw_set_color(make_color_rgb(255, 220, 140));
    draw_text_transformed(GUI_W / 2, 79, aviso, 0.6, 0.6, 0);
    usar_fonte();
    draw_set_alpha(1);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_color(c_white);
}
