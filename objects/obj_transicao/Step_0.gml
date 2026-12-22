/// obj_transicao — Step

global.bloqueio_input = max(global.bloqueio_input, 2);    // ninguém se mexe durante a troca

if (fase == 0) {
    alpha = min(1, alpha + 0.08);
    if (alpha >= 1) {
        global.retorno = { sala: sala, x: alvo_x, y: alvo_y, dir: alvo_dir };
        fase = 1;
        room_goto(sala);
    }
} else {
    alpha = max(0, alpha - 0.06);
    if (alpha <= 0) instance_destroy();
}