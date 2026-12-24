/// obj_player — Create
x = floor(x / TILE) * TILE;
y = floor(y / TILE) * TILE;
dir     = DIR.BAIXO;
movendo = false;
anim    = 0;
vel_passo = VEL_MOVE;   // <<< NOVO: velocidade do passo atual (menor na diagonal)


// Voltando de um combate ou chegando por uma porta
if (global.retorno != undefined && global.retorno.sala == room) {
    x   = global.retorno.x;
    y   = global.retorno.y;
    dir = global.retorno.dir;
    global.retorno = undefined;
}

alvo_x = x;
alvo_y = y;
depth  = -y;
