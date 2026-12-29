/// obj_item_chao — Create (item caído: é só passar por cima para pegar)
x = floor(x / TILE) * TILE;
y = floor(y / TILE) * TILE;
depth = 40;             // acima do chão, do mato e das sombras; embaixo dos personagens

// Cada um muda estes valores no próprio Creation Code
itens   = [];
ouro    = 0;
id_item = "";           // vazio = usa a sala e o tile
pronto  = false;

preparar = function() {
    if (id_item == "") id_item = room_get_name(room) + "_" + string(x div TILE) + "_" + string(y div TILE);
    pronto = true;
    if (flag("item_" + id_item)) { visible = false; instance_destroy(); }   // já foi pego antes
};

// Chamado pelo obj_player quando ele chega neste tile
pegar = function() {
    if (!pronto) preparar();
    if (flag("item_" + id_item)) return;
    flag_set("item_" + id_item);
    som_tocar("snd_item");
    tesouro_dar(itens, ouro);
    instance_destroy();
};
