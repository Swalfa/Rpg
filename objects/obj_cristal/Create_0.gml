/// obj_cristal — Create (enfeite da rocha, fora do caminho; a luz está em luzes_lista)
x = floor(x / TILE) * TILE;
y = floor(y / TILE) * TILE;
depth = 140;                                       // por cima da rocha, embaixo de quem anda
qual  = ((x div TILE) + (y div TILE)) mod 3;       // 0 = azul, 1 = roxo, 2 = cogumelos
