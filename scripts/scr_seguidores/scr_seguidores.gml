// =====================================================================
//  scr_seguidores  —  companheiros que andam em fila atrás do herói (como em Omori)
//
//  A regra é simples: quando o herói sai de um tile, o primeiro da fila vai para
//  ESSE tile. O segundo vai para o tile de onde o primeiro saiu, e assim por diante.
//  Por isso eles fazem as mesmas curvas e nunca atravessam paredes.
//
//  Quem segue: quem está no grupo e tem "segue: true" em global.companheiros.
//  Eles não bloqueiam a passagem: dá para voltar e trocar de lugar com eles.
// =====================================================================

global.fila = [];       // os obj_seguidor desta sala, na ordem

// O herói começou um passo e está saindo do tile (_x, _y). _frames = quanto o passo dele dura.
function seguidores_andar(_x, _y, _frames) {
    for (var i = 0; i < array_length(global.fila); i++) {
        var _s = global.fila[i];
        if (!instance_exists(_s)) continue;
        var _saiu_x = _s.alvo_x, _saiu_y = _s.alvo_y;   // guarda antes, para o próximo da fila
        _s.andar_para(_x, _y, _frames);
        _x = _saiu_x;
        _y = _saiu_y;
    }
}

// Deixa a fila igual ao grupo. Chamada ao entrar numa sala, no fim de uma conversa
// e quando a Dagna sai do grupo.
function seguidores_atualizar() {
    var _nova = [];
    if (instance_exists(obj_player) && !instance_exists(obj_camp)) {      // no acampamento todos ficam sentados
        var _frente = obj_player;                                         // quem está na frente do próximo
        for (var i = 1; i < array_length(global.grupo); i++) {
            var _p = global.grupo[i];
            var _dados = global.companheiros[$ _p.comp];
            if (_dados == undefined || !(_dados[$ "segue"] ?? false)) continue;

            var _s = noone;
            with (obj_seguidor) if (!viajando && comp == _p.comp) _s = id;             // já está na sala
            if (_s == noone) _s = seguidor_criar(_p, _frente);
            _s.pers = _p;
            array_push(_nova, _s);
            _frente = _s;
        }
    }
    with (obj_seguidor) if (!viajando && array_get_index(_nova, id) == -1) instance_destroy();   // saiu do grupo
    global.fila = _nova;
}

// Cria um seguidor atrás de "_frente" (o herói ou o seguidor anterior)
function seguidor_criar(_p, _frente) {
    var _x = _frente.alvo_x, _y = _frente.alvo_y, _dir = _frente.dir;

    // Estava na sala como NPC (acabou de entrar no grupo)? Começa de onde o NPC estava.
    var _npc = noone;
    with (obj_npc) if (pers.comp == _p.comp) _npc = id;
    if (_npc != noone) {
        _x   = _npc.x;
        _y   = _npc.y;
        _dir = _npc.dir;
        instance_destroy(_npc);
    } else {
        // Senão, um tile livre ao lado: primeiro atrás, depois dos lados.
        // Se não houver, começa junto do herói e aparece quando ele andar.
        var _v = dir_para_vetor(_dir);
        var _lugares = [[-_v[0], -_v[1]], [_v[1], _v[0]], [-_v[1], -_v[0]]];
        for (var i = 0; i < array_length(_lugares); i++) {
            var _nx = _x + _lugares[i][0] * TILE, _ny = _y + _lugares[i][1] * TILE;
            if (posicao_bloqueada(_nx, _ny) || instancia_no_tile(obj_porta, _nx, _ny) != noone
                || instancia_no_tile(obj_inimigo_mapa, _nx, _ny) != noone
                || instancia_no_tile(obj_seguidor, _nx, _ny) != noone
                || (obj_player.x == _nx && obj_player.y == _ny)) continue;
            _x = _nx;
            _y = _ny;
            break;
        }
    }

    var _s = instance_create_depth(_x, _y, -_y + 1, obj_seguidor);
    _s.comp = _p.comp;
    _s.dir  = _dir;
    return _s;
}
