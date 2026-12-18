/// obj_jogo — Draw GUI End  (desenhado por último, por cima de tudo)
// Brilho (Configurações > Gráficos): escurece a tela inteira por cima de tudo
if (global.config.brilho < 1) {
    draw_set_alpha(1 - global.config.brilho);
    draw_set_color(c_black);
    draw_rectangle(0, 0, GUI_W, GUI_H, false);
    draw_set_alpha(1);
    draw_set_color(c_white);
}

// Emote em cima do jogador (por cima do diálogo) e avisos de aprovação/reputação
emote_desenhar();
avisos_desenhar();

// Cursor medieval (sempre por cima de tudo, inclusive do brilho)
cursor_desenhar();
