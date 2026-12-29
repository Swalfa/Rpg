// PAI de todas as portas.
if (!variable_instance_exists(id, "tipo"))         tipo         = "invisivel";
if (!variable_instance_exists(id, "destino"))      destino      = "rm_vila";
if (!variable_instance_exists(id, "destino_x"))    destino_x    = 1;
if (!variable_instance_exists(id, "destino_y"))    destino_y    = 1;
if (!variable_instance_exists(id, "destino_dir"))  destino_dir  = -1;   // -1 = mantém a direção do herói
if (!variable_instance_exists(id, "chave"))        chave        = "";
if (!variable_instance_exists(id, "gasta_chave"))  gasta_chave  = false;
if (!variable_instance_exists(id, "flag_req"))     flag_req     = "";
if (!variable_instance_exists(id, "msg_trancada")) msg_trancada = "";
if (!variable_instance_exists(id, "id_porta"))     id_porta     = "";

x = floor(x / TILE) * TILE;
y = floor(y / TILE) * TILE;

estado      = "fechada";   // fechada | abrindo | entrando | aberta
quadro      = 0;
aviso_cd    = 0;
dir_entrada = DIR.CIMA;
pronto      = false;       

preparar = function() {
    dados = porta_tipo(tipo);
    spr   = (dados.sprite == "") ? -1 : asset_get_index(dados.sprite);
    if (id_porta == "") id_porta = room_get_name(room) + "_" + string(x div TILE) + "_" + string(y div TILE);
    destrancada = flag("porta_" + id_porta);
    depth  = dados.chao ? 100 : -y + 1;
    pronto = true;
};

esta_trancada = function() {
    if (flag_req != "" && !flag_alguma(flag_req)) return true;   // <<< NOVO: aceita várias flags, "a|b|c" (basta uma)
    if (chave != "" && !destrancada && inv_contar(chave) <= 0) return true;
    return false;
};

aviso_trancada = function() {
    if (aviso_cd > 0) return;
    aviso_cd = 45;
    var _m = msg_trancada;
    if (_m == "") {
        if (flag_req != "" && !flag_alguma(flag_req)) _m = "Está trancada.";
        else _m = "Trancada. Precisa de: " + (variable_struct_exists(global.itens, chave) ? global.itens[$ chave].nome : chave);
    }
    aviso_mostrar(_m, make_color_rgb(255, 190, 120));
    som_tocar("snd_porta_trancada");
};

usar_chave = function() {
    if (chave == "" || destrancada) return;
    destrancada = true;
    flag_set("porta_" + id_porta);          // fica destrancada para sempre (vai no save)
    var _nome = variable_struct_exists(global.itens, chave) ? global.itens[$ chave].nome : chave;
    if (gasta_chave) inv_remover(chave);
    aviso_mostrar("Destrancou com: " + _nome, make_color_rgb(255, 220, 140));
    som_tocar("snd_destrancar");
};

bloqueia_passagem = function() {
    if (!pronto) preparar();
    if (dados.modo == "bater") return true;
    return esta_trancada();
};

tentar_abrir = function() {
    if (!pronto) preparar();
    if (estado != "fechada") return;
    if (esta_trancada()) { aviso_trancada(); return; }
    if (dados.modo != "bater") return;
    usar_chave();
    dir_entrada = instance_exists(obj_player) ? obj_player.dir : DIR.CIMA;
    estado = "abrindo";
    som_tocar(dados.som);
    global.bloqueio_input = max(global.bloqueio_input, 2);
};

atravessar = function(_dir) {
    if (!pronto) preparar();
    if (dados.modo == "bater") return;
    if (esta_trancada()) { aviso_trancada(); return; }
    usar_chave();
    ir(_dir);
};

ir = function(_dir) {
    trocar_sala(destino, destino_x, destino_y, (destino_dir >= 0) ? destino_dir : _dir);
};