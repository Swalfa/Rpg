/// obj_player — Step
if (global.estado != ESTADO.EXPLORAR) exit;
if (global.bloqueio_input > 0) { global.bloqueio_input--; exit; }

if (!movendo) {
	// alterando movimentação para permitir diagonais sem quebrar a direção calculada no sistema e quebrar a interação com NPCs
    var _h = input_check("direita") - input_check("esquerda");
	
	
    var _v = input_check("baixo")   - input_check("cima");

   // if (_h != 0) _v = 0;   // sem diagonal, igual Pokémon/Zelda clássicos

    if (_h != 0 || _v != 0) {
		
        if (_h > 0)      dir = DIR.DIREITA;
        else if (_h < 0) dir = DIR.ESQUERDA;
        else if (_v > 0) dir = DIR.BAIXO;
        else             dir = DIR.CIMA;
		
		

        var _nx = x + _h * TILE;
        var _ny = y + _v * TILE;

        // Encostou num inimigo do mapa -> luta
        var _ini = instancia_no_tile(obj_inimigo_mapa, _nx, _ny);
        if (_ini != noone) { _ini.iniciar(); exit; }

        // Porta na frente: porta fechada abre ao andar contra ela; passagem trancada avisa   <<< NOVO
        var _pt = instancia_no_tile(obj_porta, _nx, _ny);
        if (_pt != noone && _pt.bloqueia_passagem()) { _pt.tentar_abrir(); exit; }

        if (!posicao_bloqueada(_nx, _ny)) {
            alvo_x  = _nx;
            alvo_y  = _ny;
            movendo = true;
            // Na diagonal o caminho é maior (TILE * raiz de 2), então o passo dura mais frames.   // <<< NOVO
            // Assim a velocidade na tela fica igual à de andar reto.
            vel_passo = VEL_MOVE;
            if (_h != 0 && _v != 0) vel_passo = TILE / round(TILE * sqrt(2) / VEL_MOVE);
            seguidores_andar(x, y, TILE / vel_passo);   // <<< NOVO: quem segue o herói vem para o tile que ele deixou
            // partículas dos passos: uma vez por tile, só quando ele anda   // <<< NOVO
            part_particles_create(global.particulas, x + 8, y + 15, global.pt_poeira, 3);
        }
    } else {
        anim = 0;
    }

    // Conversar com quem está na frente (ou abrir a porta da frente)
    if (TECLA_OK) {
        var _vet = dir_para_vetor(dir);

        var _pf = instancia_no_tile(obj_porta, x + _vet[0] * TILE, y + _vet[1] * TILE);          // <<< NOVO
        if (_pf != noone && _pf.bloqueia_passagem()) { _pf.tentar_abrir(); exit; }               // <<< NOVO

        var _bau = instancia_no_tile(obj_bau, x + _vet[0] * TILE, y + _vet[1] * TILE);           // <<< NOVO: baú na frente
        if (_bau != noone) { _bau.abrir(); exit; }                                               // <<< NOVO

        var _veio = instancia_no_tile(obj_veio, x + _vet[0] * TILE, y + _vet[1] * TILE);         // <<< NOVO: minério
        if (_veio != noone) { _veio.minerar(); exit; }                                           // <<< NOVO

        var _npc = instancia_no_tile(obj_npc, x + _vet[0] * TILE, y + _vet[1] * TILE);
        // <<< NOVO: balcão na frente? Fala com quem está do outro lado dele
        if (_npc == noone) {
            var _fx = x + _vet[0] * TILE, _fy = y + _vet[1] * TILE, _tem = false;
            with (obj_balcao) if (_fy == y && _fx >= x && _fx < x + larg * TILE) _tem = true;
            if (_tem) _npc = instancia_no_tile(obj_npc, _fx + _vet[0] * TILE, _fy + _vet[1] * TILE);
        }
        if (_npc != noone) { _npc.conversar(id); exit; }
    }

    // Menu de pausa
    if (TECLA_PAUSA) {
        instance_create_depth(0, 0, -1000, obj_pausa);
        exit;
    }

    // Menu de equipamentos
    if (TECLA_MENU) {
        instance_create_depth(0, 0, -1000, obj_menu);
        exit;
    }
}

if (movendo) {
    x = aproximar(x, alvo_x, vel_passo);   // <<< NOVO
    y = aproximar(y, alvo_y, vel_passo);   // <<< NOVO
    anim += 0.25 * vel_passo / VEL_MOVE;   // <<< NOVO: 2 desenhos por tile, reto ou na diagonal

    // Chegou? A diagonal usa números decimais, então aceita um restinho e encaixa no tile.   // <<< NOVO
    if (abs(x - alvo_x) < 0.01 && abs(y - alvo_y) < 0.01) {
        x = alvo_x;
        y = alvo_y;
        movendo = false;

        // Item no chão: pega ao passar por cima   // <<< NOVO
        var _item = instancia_no_tile(obj_item_chao, x, y);
        if (_item != noone) _item.pegar();

        // Porta / saída para outro mapa
        var _porta = instancia_no_tile(obj_porta, x, y);
        if (_porta != noone) { _porta.atravessar(dir); exit; }

        // Encontro aleatório no mato
        var _no_mato = tile_em("Encontros", x + TILE / 2, y + TILE / 2) > 0 || instancia_no_tile(obj_mato, x, y) != noone;
        if (_no_mato && !debug_sem_lutas() && random(1) < config_chance_encontro()) {   // <<< NOVO: debug_sem_lutas
            var _lista = global.encontros_padrao;
            combate_iniciar(_lista[irandom(array_length(_lista) - 1)]);
        }
    }
}

depth = -y;
