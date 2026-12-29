// =====================================================================
//  scr_debug  —  modo debug (ferramentas para testar o jogo)
//  Liga e desliga com F1 ou Ctrl+D. Quem lê as teclas é o obj_debug.
//  Antes de publicar o jogo, troque DEBUG_ATIVO para false.
// =====================================================================

#macro DEBUG_ATIVO true

global.debug            = false;   // painel aberto?
global.debug_colisao    = false;   // F6: pinta os tiles bloqueados
global.debug_atravessar = false;   // F7: anda através das paredes
global.debug_paz        = false;   // F8: sem encontros no mato

// O resto do jogo só pergunta para estas duas funções.
// Com o painel fechado, tudo volta ao normal sozinho.
function debug_pode_atravessar() { return DEBUG_ATIVO && global.debug && global.debug_atravessar; }
function debug_sem_lutas()       { return DEBUG_ATIVO && global.debug && global.debug_paz; }

function debug_aviso(_texto) {
    aviso_mostrar("[debug] " + _texto, make_color_rgb(120, 220, 255));
}

// Leva o herói para um tile (só se o tile estiver livre)
function debug_teleportar(_tx, _ty) {
    var _x = _tx * TILE, _y = _ty * TILE;
    if (posicao_bloqueada(_x, _y)) { debug_aviso("Tile bloqueado: " + string(_tx) + ", " + string(_ty)); return false; }
    with (obj_player) {
        x = _x;  y = _y;
        alvo_x = _x;  alvo_y = _y;    // sem isto ele voltaria andando para o alvo antigo
        movendo = false;
    }
    with (obj_seguidor) if (!viajando) instance_destroy();   // <<< NOVO: a fila recomeça ao lado dele
    seguidores_atualizar();
    return true;
}
