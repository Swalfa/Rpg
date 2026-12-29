/// obj_veio — Create (filho de obj_parede: pedra com minério)
event_inherited();

// Cada veio muda estes valores no próprio Creation Code
quantidade  = 1;
flag_ao_pegar = "";     // flag da história marcada na primeira vez (opcional)
id_veio     = "";       // vazio = usa a sala e o tile
pronto      = false;

preparar = function() {
    if (id_veio == "") id_veio = room_get_name(room) + "_" + string(x div TILE) + "_" + string(y div TILE);
    pronto = true;
};

// Guarda o DIA em que foi minerado. No dia seguinte tem minério de novo.
cheio = function() {
    if (!pronto) preparar();
    var _dia = global.flags[$ "veio_" + id_veio];
    return _dia == undefined || global.dia > _dia;
};

// Chamado pelo obj_player quando ele aperta "confirmar" de frente para a pedra
minerar = function() {
    if (!cheio()) { aviso_mostrar("O veio está vazio. Volte outro dia.", make_color_rgb(200, 190, 170)); return; }
    flag_set("veio_" + id_veio, global.dia);
    if (flag_ao_pegar != "") flag_set(flag_ao_pegar);
    som_tocar("snd_martelo");
    tesouro_dar(array_create(quantidade, "minerio"));
};
