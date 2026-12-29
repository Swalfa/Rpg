/// obj_seguidor — End Step (roda depois do Step do herói, então os dois andam no mesmo frame)
if (duracao > 0) {
    tempo++;
    var _t = tempo / duracao;               // 0 = começou o passo, 1 = chegou
    x = lerp(ini_x, alvo_x, _t);
    y = lerp(ini_y, alvo_y, _t);
    anim += 0.25 * (TILE / VEL_MOVE) / duracao;   // 2 desenhos por tile, como o herói
    if (tempo >= duracao) { x = alvo_x; y = alvo_y; duracao = 0; }
} else if (viajando || (instance_exists(obj_player) && !obj_player.movendo)) {
    anim = 0;                               // parado (na fila, só quando o herói também para)
}
depth = -y + 1;                             // no mesmo tile, fica atrás do herói
