/// obj_seguidor — Create (companheiro que anda atrás do herói)
// Quem cria e destrói é o seguidores_atualizar() (scr_seguidores), que preenche "pers" e "comp".
pers  = undefined;
viajando = false;   // true = anda sozinho, fora da fila (scr_viagem)
caminho  = [];
comp  = "";
dir   = DIR.BAIXO;
anim  = 0;

// O passo atual: sai de (ini_x, ini_y), chega em (alvo_x, alvo_y) e dura "duracao" frames
ini_x   = x;
ini_y   = y;
alvo_x  = x;
alvo_y  = y;
tempo   = 0;
duracao = 0;        // 0 = parado
depth   = -y + 1;

// Começa um passo até o tile (_x, _y)
andar_para = function(_x, _y, _frames) {
    ini_x  = alvo_x;
    ini_y  = alvo_y;
    alvo_x = _x;
    alvo_y = _y;
    if (ini_x == _x && ini_y == _y) { duracao = 0; return; }   // já está lá (estava junto do herói)
    tempo   = 0;
    duracao = max(1, round(_frames));

    // olha para onde anda (a mesma regra do herói: na diagonal, vale o lado)
    if (_x > ini_x)      dir = DIR.DIREITA;
    else if (_x < ini_x) dir = DIR.ESQUERDA;
    else if (_y > ini_y) dir = DIR.BAIXO;
    else                 dir = DIR.CIMA;
};
