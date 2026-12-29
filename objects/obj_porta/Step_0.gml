/// obj_porta — Step
if (!pronto) preparar();
if (aviso_cd > 0) aviso_cd--;

switch (estado) {
    case "abrindo":
        global.bloqueio_input = max(global.bloqueio_input, 2);
        quadro += 0.2;
        if (quadro >= dados.quadros - 1) {
            quadro = dados.quadros - 1;
            estado = "entrando";
            if (instance_exists(obj_player)) seguidores_andar(obj_player.x, obj_player.y, TILE / VEL_MOVE);   // <<< NOVO: vêm atrás
        }
    break;

    case "entrando":     // o herói anda sozinho para dentro
        global.bloqueio_input = max(global.bloqueio_input, 2);
        var _chegou = true;
        with (obj_player) {
            x = aproximar(x, other.x, VEL_MOVE);
            y = aproximar(y, other.y, VEL_MOVE);
            alvo_x = x;  alvo_y = y;
            anim  += 0.25;
            depth  = -y - 1;
            _chegou = (x == other.x && y == other.y);
        }
        if (_chegou) {
            estado = "aberta";
            ir(dir_entrada);
        }
    break;
}