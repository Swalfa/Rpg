/// obj_plantacao — Create (PAI das plantas da horta; não bloqueia a passagem)
// Planta nova = objeto filho + sprite de 16x24, sem código. Os fazendeiros a encontram sozinhos.
x = floor(x / TILE) * TILE;
y = floor(y / TILE) * TILE;
depth = -y - 1;      // na frente de quem está no mesmo tile, como se a pessoa estivesse no meio dela
