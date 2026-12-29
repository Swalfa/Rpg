/// obj_bau — Create (filho de obj_parede: ninguém anda por cima dele)
event_inherited();      // encaixa no tile e acerta o depth

// Cada baú muda estes valores no próprio Creation Code (que roda logo depois deste Create)
itens        = [];      // ids dos itens; repita o id para dar mais de um
ouro         = 0;
chave        = "";      // id da chave necessária ("" = destrancado)
gasta_chave  = false;   // true = a chave some depois de usada
msg_trancada = "";
id_bau       = "";      // vazio = usa a sala e o tile

aberto  = false;
quadro  = 0;            // 0 = fechado, 2 = aberto
pronto  = false;

// Roda uma vez, depois do Creation Code: descobre se este baú já foi aberto antes
preparar = function() {
    if (id_bau == "") id_bau = room_get_name(room) + "_" + string(x div TILE) + "_" + string(y div TILE);
    aberto = flag("bau_" + id_bau);
    if (aberto) quadro = 2;
    pronto = true;
};

// Chamado pelo obj_player quando ele aperta "confirmar" de frente para o baú
abrir = function() {
    if (!pronto) preparar();
    if (aberto) { aviso_mostrar("O baú está vazio.", make_color_rgb(200, 190, 170)); return; }

    if (chave != "") {
        var _nome = global.itens[$ chave].nome;
        if (inv_contar(chave) <= 0) {
            aviso_mostrar((msg_trancada != "") ? msg_trancada : "Trancado. Precisa de: " + _nome, make_color_rgb(255, 190, 120));
            som_tocar("snd_porta_trancada");
            return;
        }
        if (gasta_chave) inv_remover(chave);
        aviso_mostrar("Destrancou com: " + _nome, make_color_rgb(255, 220, 140));
        som_tocar("snd_destrancar");
    }

    aberto = true;
    flag_set("bau_" + id_bau);      // vai no save: ele nunca mais enche
    som_tocar("snd_bau");
    tesouro_dar(itens, ouro);
};
