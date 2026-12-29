// =====================================================================
//  scr_viagem  —  um personagem que atravessa o mundo andando sozinho
//
//  A viagem é dividida em PERNAS, uma por sala: { sala, ini, fim, passos }
//    ini, fim = tiles onde entra e onde quer chegar
//    passos   = quantos tiles tem, mais ou menos (usado quando o herói não está vendo)
//  Na sala do herói, ele aparece andando de verdade. Nas outras, só contamos os passos.
//  Por isso dá para ultrapassar, voltar e reencontrar a pessoa no caminho.
//  A viagem não vai no save: ao carregar, a pessoa já chegou.
// =====================================================================

#macro VIAGEM_FRAMES 10     // frames por tile (o herói leva 8, então é um pouco mais devagar)

global.viagem = undefined;

function viagem_comecar(_pers, _pernas, _ao_chegar) {
    global.viagem = { pers: _pers, pernas: _pernas, perna: 0, andou: 0, conta: 0, ao_chegar: _ao_chegar };
}

// Chamada todo frame pelo obj_jogo enquanto o herói explora
function viagem_atualizar() {
    var _v = global.viagem;
    if (_v == undefined) return;
    var _perna = _v.pernas[_v.perna];

    // Fora da vista: só conta os passos
    if (room_get_name(room) != _perna.sala) {
        _v.conta++;
        if (_v.conta >= VIAGEM_FRAMES) { _v.conta = 0; _v.andou++; }
        if (_v.andou >= _perna.passos) viagem_proxima();
        return;
    }

    // Na sala do herói: procura quem está viajando. Se não existe, cria no ponto certo do caminho.
    var _s = noone;
    with (obj_seguidor) if (viajando) _s = id;
    if (_s == noone) {
        var _caminho = viagem_caminho(_perna.ini, _perna.fim);
        if (_v.andou >= array_length(_caminho)) { viagem_proxima(); return; }
        var _p = (_v.andou == 0) ? _perna.ini : _caminho[_v.andou - 1];
        _s = instance_create_depth(_p[0] * TILE, _p[1] * TILE, -_p[1] * TILE + 1, obj_seguidor);
        _s.pers     = _v.pers;
        _s.viajando = true;
        _s.caminho  = _caminho;
    }
    if (_s.duracao > 0) return;                       // ainda no meio de um passo

    if (_v.andou >= array_length(_s.caminho)) {       // chegou ao fim desta sala
        instance_destroy(_s);
        viagem_proxima();
        return;
    }
    var _t = _s.caminho[_v.andou];
    _s.andar_para(_t[0] * TILE, _t[1] * TILE, VIAGEM_FRAMES);
    _v.andou++;
}

function viagem_proxima() {
    var _v = global.viagem;
    _v.perna++;
    _v.andou = 0;
    _v.conta = 0;
    if (_v.perna < array_length(_v.pernas)) return;
    global.viagem = undefined;                        // chegou ao destino
    _v.ao_chegar();
}

// Caminho mais curto entre dois tiles, desviando do que bloqueia. Devolve [[x, y], ...] sem o primeiro.
// É uma busca em largura: olha os vizinhos do começo, depois os vizinhos deles, até achar o fim.
// "_veio" guarda de onde cada tile foi alcançado; no final, é só voltar por ele.
function viagem_caminho(_ini, _fim) {
    var _chave = function(_x, _y) { return string(_x) + "_" + string(_y); };
    var _lados = [[-1, 0], [1, 0], [0, -1], [0, 1]];
    var _fila  = [_ini], _veio = {};
    _veio[$ _chave(_ini[0], _ini[1])] = _ini;

    for (var i = 0; i < array_length(_fila); i++) {   // a fila cresce enquanto é percorrida
        var _a = _fila[i];
        if (_a[0] == _fim[0] && _a[1] == _fim[1]) break;
        for (var d = 0; d < 4; d++) {
            var _x = _a[0] + _lados[d][0], _y = _a[1] + _lados[d][1];
            if (variable_struct_exists(_veio, _chave(_x, _y))) continue;
            var _e_o_fim = (_x == _fim[0] && _y == _fim[1]);
            if (!_e_o_fim && (posicao_bloqueada(_x * TILE, _y * TILE)
                || instancia_no_tile(obj_porta, _x * TILE, _y * TILE) != noone
                || instancia_no_tile(obj_inimigo_mapa, _x * TILE, _y * TILE) != noone)) continue;
            _veio[$ _chave(_x, _y)] = _a;
            array_push(_fila, [_x, _y]);
        }
    }

    var _r = [];
    if (!variable_struct_exists(_veio, _chave(_fim[0], _fim[1]))) return _r;   // não há caminho
    var _p = _fim;
    while (_p[0] != _ini[0] || _p[1] != _ini[1]) {
        array_insert(_r, 0, _p);
        _p = _veio[$ _chave(_p[0], _p[1])];
    }
    return _r;
}
