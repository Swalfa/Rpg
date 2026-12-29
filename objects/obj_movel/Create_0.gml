/// obj_movel — Create (PAI dos móveis; filho de obj_parede, então bloqueia a passagem)
// Móvel novo = criar um objeto, escolher o sprite e pôr obj_movel como pai. Não precisa de código.
// Na sala, coloque no tile de BAIXO, à ESQUERDA: o desenho cresce para cima e para a direita.
event_inherited();                                          // encaixa no tile e acerta o depth
larg = max(1, round(sprite_get_width(sprite_index) / TILE));   // quantos tiles ocupa de lado
if (!variable_instance_exists(id, "fundo")) fundo = 1;      // quantos tiles ocupa para cima (a cama usa 2)

// Um móvel é uma instância só, mas a colisão olha tile por tile.
// Então os outros tiles dele ganham um obj_bloqueio (invisível).
for (var i = 0; i < larg; i++) {
    for (var j = 0; j < fundo; j++) {
        if (i + j > 0) instance_create_depth(x + i * TILE, y - j * TILE, 0, obj_bloqueio);
    }
}
