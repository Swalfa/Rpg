/// obj_tocha — Create (presa na parede; a luz dela sai do luzes_lista, em scr_ciclo_dia)
x = floor(x / TILE) * TILE;
y = floor(y / TILE) * TILE;
depth = -y;
fase = irandom(9);      // cada tocha treme no seu tempo
