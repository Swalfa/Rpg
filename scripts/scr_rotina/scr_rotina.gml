// =====================================================================
//  scr_rotina  —  o dia a dia dos moradores
//
//  Um NPC com  rotina = "nome"  no Create segue a lista de global.rotinas[$ "nome"]:
//    casa     = [x, y] do tile na frente da porta dele (undefined = nunca vai dormir)
//    periodos = o que ele faz em cada parte do dia. Fora de todos os períodos, ele vai para casa e some.
//
//  Como ele anda (rotina_atualizar, no Step do obj_npc):
//    escolhe uma parada -> acha o caminho -> anda tile por tile -> fica um tempo lá -> próxima parada
//  O x, y dele pula logo para o tile de destino, porque a colisão e a conversa olham o tile exato.
//  Quem desliza na tela é só o desenho, com desl_x e desl_y, que vão até zero.
// =====================================================================

#macro ROTINA_FRAMES 16      // frames por tile (o herói leva 8)

global.rotina_grade = undefined;     // [x][y] = true onde não dá para pisar; refeita em cada sala

// Um lugar para ir: tile, para onde olhar, quantos segundos ficar e o que fazer ("", "enxada" ou "regar")
function parada(_x, _y, _dir, _seg, _faz = "") {
    return { x: _x, y: _y, dir: _dir, seg: _seg, faz: _faz, area: undefined };
}

// Uma plantação: cada vez que chega a hora desta parada, sorteia uma planta dentro da área
function lavoura(_x1, _y1, _x2, _y2, _seg, _faz) {
    return { x: _x1, y: _y1, dir: DIR.DIREITA, seg: _seg, faz: _faz, area: [_x1, _y1, _x2, _y2] };
}

global.rotinas = {
    // Vigia: ronda pela vila de dia, guarda a entrada à noite
    rurik: {
        casa: undefined,
        periodos: [
            { de: 6,  ate: 20, paradas: [
                parada(5, 9, DIR.ESQUERDA, 14),  parada(13, 12, DIR.DIREITA, 5), parada(18, 15, DIR.DIREITA, 6),
                parada(24, 9, DIR.CIMA, 6),      parada(34, 12, DIR.DIREITA, 7), parada(18, 12, DIR.BAIXO, 5) ] },
            { de: 20, ate: 6,  paradas: [ parada(5, 9, DIR.ESQUERDA, 60), parada(3, 11, DIR.ESQUERDA, 25) ] }
        ]
    },
    // Feirante: quase sempre na barraca, com umas voltinhas
    nilo: {
        casa: [26, 7],
        periodos: [
            { de: 7,  ate: 20, paradas: [
                parada(19, 8, DIR.BAIXO, 30),    parada(16, 11, DIR.DIREITA, 8),
                parada(19, 8, DIR.BAIXO, 30),    parada(25, 9, DIR.DIREITA, 8) ] }
        ]
    },
    // Herborista: rega as flores e passeia
    salvia: {
        casa: [26, 17],
        periodos: [
            { de: 6,  ate: 20, paradas: [
                parada(29, 14, DIR.DIREITA, 7, "regar"), parada(31, 15, DIR.DIREITA, 7, "regar"), parada(32, 16, DIR.ESQUERDA, 7, "regar"),
                parada(29, 13, DIR.BAIXO, 8),            parada(20, 9, DIR.ESQUERDA, 10),         parada(23, 14, DIR.ESQUERDA, 9) ] }
        ]
    },
    // Curiosa: vive perto do poço e dá uma espiada em tudo
    brasa: {
        casa: [7, 7],
        periodos: [
            { de: 7,  ate: 21, paradas: [
                parada(16, 11, DIR.DIREITA, 14), parada(20, 9, DIR.CIMA, 8),   parada(18, 11, DIR.ESQUERDA, 12),
                parada(23, 13, DIR.ESQUERDA, 9),    parada(9, 9, DIR.BAIXO, 8),   parada(36, 12, DIR.DIREITA, 9) ] }
        ]
    },
    // Fazendeiros: cuidam das plantações da fazenda
    tobias: {
        casa: [41, 7],
        periodos: [
            { de: 5,  ate: 12, paradas: [ lavoura(39, 13, 43, 15, 9, "enxada"), lavoura(39, 13, 43, 15, 9, "enxada"), lavoura(49, 13, 52, 15, 9, "enxada") ] },
            { de: 12, ate: 14, paradas: [ parada(45, 8, DIR.BAIXO, 20), parada(48, 8, DIR.ESQUERDA, 15) ] },
            { de: 14, ate: 20, paradas: [ lavoura(39, 21, 43, 23, 9, "enxada"), lavoura(49, 21, 52, 23, 9, "enxada"), parada(49, 7, DIR.CIMA, 8) ] }
        ]
    },
    zelia: {
        casa: [41, 7],
        periodos: [
            { de: 6,  ate: 12, paradas: [ lavoura(39, 21, 43, 23, 7, "regar"), lavoura(49, 21, 52, 23, 7, "regar"), lavoura(49, 13, 52, 15, 7, "regar") ] },
            { de: 12, ate: 14, paradas: [ parada(44, 8, DIR.DIREITA, 20), parada(43, 8, DIR.BAIXO, 15) ] },
            { de: 14, ate: 20, paradas: [ lavoura(49, 13, 52, 15, 7, "regar"), lavoura(39, 13, 43, 15, 7, "regar"), parada(46, 8, DIR.BAIXO, 10) ] }
        ]
    }
};

// ---------- começo da sala ----------
// Chamada pelo Room Start do obj_jogo, quando tudo da sala já existe
function rotina_sala_comecar() {
    global.rotina_grade = undefined;
    if (instance_exists(obj_galinha)) rotina_montar_grade();
    with (obj_npc) {
        if (rotina == "") continue;
        if (global.rotina_grade == undefined) rotina_montar_grade();
        rotina_colocar();
    }
}

// Anota de uma vez tudo o que bloqueia. Assim, procurar um caminho não precisa perguntar a cada objeto.
function rotina_montar_grade() {
    var _cols = room_width div TILE, _lins = room_height div TILE;
    var _g = [];
    for (var i = 0; i < _cols; i++) for (var j = 0; j < _lins; j++) {
        _g[i][j] = tile_em("Colisao", i * TILE + TILE / 2, j * TILE + TILE / 2) > 0;
    }
    var _tipos = [obj_parede, obj_porta, obj_inimigo_mapa, obj_npc];
    for (var t = 0; t < array_length(_tipos); t++) with (_tipos[t]) {
        if (_tipos[t] == obj_npc && rotina != "") continue;      // quem anda não entra na grade
        var _i = round(x / TILE), _j = round(y / TILE);
        if (_i >= 0 && _j >= 0 && _i < _cols && _j < _lins) _g[_i][_j] = true;
    }
    global.rotina_grade = _g;
}

// O tile não tem parede, água, porta...?
function rotina_livre(_tx, _ty) {
    var _g = global.rotina_grade;
    if (_tx < 0 || _ty < 0 || _tx >= array_length(_g) || _ty >= array_length(_g[0])) return false;
    return !_g[_tx][_ty];
}

// Tem alguém neste tile agora? (o herói conta no tile de onde sai e no tile para onde vai)
function rotina_ocupado(_tx, _ty) {
    var _x = _tx * TILE, _y = _ty * TILE;
    if (instance_exists(obj_player) && abs(obj_player.x - _x) < TILE && abs(obj_player.y - _y) < TILE) return true;
    if (instance_exists(obj_player) && obj_player.movendo && round(obj_player.alvo_x) == _x && round(obj_player.alvo_y) == _y) return true;
    var _n = instancia_no_tile(obj_npc, _x, _y);
    return _n != noone && _n != id;
}

// Em que parte do dia estamos? undefined = hora de ficar em casa
function rotina_periodo() {
    var _l = global.rotinas[$ rotina].periodos, _h = global.hora;
    for (var i = 0; i < array_length(_l); i++) {
        var _p = _l[i];
        var _vale = (_p.de < _p.ate) ? (_h >= _p.de && _h < _p.ate) : (_h >= _p.de || _h < _p.ate);   // o segundo caso passa da meia-noite
        if (_vale) return _p;
    }
    return undefined;
}

// ---------- o NPC (as funções daqui para baixo rodam "dentro" dele) ----------

// Ao entrar na sala, ele já está em alguma parada do período
function rotina_colocar() {
    rot = { periodo: rotina_periodo(), n: 0, alvo: undefined, caminho: [], passo: 0, espera: 0, total: 1, preso: 0, em_casa: false };
    desl_x = 0;  desl_y = 0;  anim = 0;
    if (rot.periodo == undefined) { rotina_entrar_em_casa(); return; }

    var _qtd = array_length(rot.periodo.paradas), _ini = irandom(_qtd - 1);
    for (var i = 0; i < _qtd; i++) {
        rot.n = (_ini + i) mod _qtd;
        var _a = rotina_sortear(rot.periodo.paradas[rot.n]);
        if (!rotina_livre(_a.x, _a.y) || rotina_ocupado(_a.x, _a.y)) continue;
        x = _a.x * TILE;
        y = _a.y * TILE;
        depth = -y;
        rot.alvo = _a;
        rotina_chegar();
        rot.espera = irandom_range(30, rot.espera);     // para não saírem todos ao mesmo tempo
        return;
    }
}

// Parada comum: ela mesma. Lavoura: uma planta qualquer da área, com ele em pé do lado
function rotina_sortear(_p) {
    if (_p.area == undefined) return _p;
    var _lista = [], _a = _p.area;
    with (obj_plantacao) {
        var _tx = x div TILE, _ty = y div TILE;
        if (_tx >= _a[0] && _tx <= _a[2] && _ty >= _a[1] && _ty <= _a[3]) array_push(_lista, [_tx, _ty]);
    }
    if (array_length(_lista) == 0) return parada(_p.x, _p.y, _p.dir, _p.seg);
    var _t = _lista[irandom(array_length(_lista) - 1)];
    var _esq = (irandom(1) == 0);
    if (!rotina_livre(_t[0] + (_esq ? -1 : 1), _t[1])) _esq = !_esq;
    return parada(_t[0] + (_esq ? -1 : 1), _t[1], _esq ? DIR.DIREITA : DIR.ESQUERDA, _p.seg, _p.faz);
}

function rotina_atualizar() {
    if (rotina == "" || rot == undefined) return;
    if (global.estado != ESTADO.EXPLORAR && global.estado != ESTADO.DIALOGO) return;

    // 1) no meio de um passo: termina de deslizar (mesmo se a conversa já começou)
    if (desl_x != 0 || desl_y != 0) {
        desl_x = aproximar(desl_x, 0, TILE / ROTINA_FRAMES);
        desl_y = aproximar(desl_y, 0, TILE / ROTINA_FRAMES);
        anim  += 2 / ROTINA_FRAMES;                      // 2 desenhos por tile, como o herói
        depth  = -(y + desl_y);
        if (desl_x != 0 || desl_y != 0) return;
        if (rot.passo >= array_length(rot.caminho)) { rotina_chegar(); return; }
    }
    if (global.estado == ESTADO.DIALOGO) { anim = 0; return; }

    // 2) mudou a parte do dia? Larga o que está fazendo
    var _per = rotina_periodo();
    if (_per != rot.periodo) {
        rot.periodo = _per;
        rot.n       = -1;
        rot.caminho = [];
        rot.passo   = 0;
        rot.espera  = 0;
        rot.alvo    = undefined;
    }
    if (rot.em_casa) {
        if (_per == undefined) return;
        rotina_sair_de_casa();
        return;
    }

    // 3) parado numa parada
    if (rot.espera > 0) {
        rot.espera--;
        rotina_trabalhar();
        return;
    }

    // 4) o herói está de frente para ele: espera, para dar tempo de conversar
    if (instance_exists(obj_player) && !obj_player.movendo) {
        var _v = dir_para_vetor(obj_player.dir);
        if (round(obj_player.x) + _v[0] * TILE == x && round(obj_player.y) + _v[1] * TILE == y) { anim = 0; return; }
    }

    // 5) sem caminho: escolhe para onde ir
    if (rot.passo >= array_length(rot.caminho)) {
        if (_per == undefined) {
            var _c = global.rotinas[$ rotina].casa;
            rot.alvo = parada(_c[0], _c[1], DIR.CIMA, 0);
        } else {
            rot.n    = (rot.n + 1) mod array_length(_per.paradas);
            rot.alvo = rotina_sortear(_per.paradas[rot.n]);
        }
        rot.passo   = 0;
        rot.preso   = 0;
        rot.caminho = rotina_caminho(rot.alvo.x, rot.alvo.y);
        if (array_length(rot.caminho) == 0) {
            if (x == rot.alvo.x * TILE && y == rot.alvo.y * TILE) rotina_chegar();   // já estava lá
            else rot.espera = 60;                                                    // não dá para ir: tenta outra daqui a pouco
            return;
        }
    }

    // 6) próximo passo
    var _t = rot.caminho[rot.passo];
    if (rotina_ocupado(_t[0], _t[1])) {
        anim = 0;
        rot.preso++;
        if (rot.preso mod 45 == 0) {                     // cansou de esperar: procura a volta
            var _outro = rotina_caminho(rot.alvo.x, rot.alvo.y, _t);
            if (array_length(_outro) > 0)  { rot.caminho = _outro; rot.passo = 0; }
            else if (rot.preso >= 180)     { rot.caminho = []; rot.passo = 0; rot.alvo = undefined; }   // desiste desta parada
        }
        return;
    }
    rot.preso = 0;
    rot.passo++;
    desl_x = x - _t[0] * TILE;
    desl_y = y - _t[1] * TILE;
    x = _t[0] * TILE;
    y = _t[1] * TILE;
    if (desl_x != 0) dir = (desl_x < 0) ? DIR.DIREITA : DIR.ESQUERDA;
    else             dir = (desl_y < 0) ? DIR.BAIXO   : DIR.CIMA;
}

function rotina_chegar() {
    anim        = 0;
    rot.caminho = [];
    rot.passo   = 0;
    if (rot.alvo == undefined) return;
    dir = rot.alvo.dir;
    if (rot.periodo == undefined) { rotina_entrar_em_casa(); return; }
    rot.total  = max(60, rot.alvo.seg * game_get_speed(gamespeed_fps));
    rot.espera = rot.total;
}

// Em casa ele fica invisível e fora do mapa, então não bloqueia nem conversa
function rotina_entrar_em_casa() {
    rot.em_casa = true;
    visible = false;
    x = -10 * TILE;
    y = -10 * TILE;
}

function rotina_sair_de_casa() {
    var _c = global.rotinas[$ rotina].casa;
    if (rotina_ocupado(_c[0], _c[1])) return;            // tem alguém na porta: espera
    x = _c[0] * TILE;
    y = _c[1] * TILE;
    depth = -y;
    dir   = DIR.BAIXO;
    visible     = true;
    rot.em_casa = false;
    rot.espera  = 40;
    rot.alvo    = undefined;
}

// ---------- trabalho na horta ----------
#macro ENXADA_CICLO 50       // frames de cada golpe da enxada

function rotina_trabalhar() {
    if (rot.alvo == undefined || rot.alvo.faz == "") return;
    var _v = dir_para_vetor(dir), _t = rot.total - rot.espera;
    if (rot.alvo.faz == "enxada" && _t mod ENXADA_CICLO == 32) {        // a enxada bate no chão: levanta terra
        part_particles_create(global.particulas, x + 8 + _v[0] * 13, y + 14, global.pt_poeira, 4);
    }
    if (rot.alvo.faz == "regar" && _t == rot.total div 2) {
        var _x = x + _v[0] * TILE, _y = y + _v[1] * TILE, _m = instancia_no_tile(obj_terra_molhada, _x, _y);
        if (_m == noone) instance_create_depth(_x, _y, 60, obj_terra_molhada);
        else _m.vida = _m.vida_max;                                      // já estava molhada: começa a secar de novo
    }
}

// Desenhada pelo Draw do obj_npc. Só trabalha virado para um dos lados.
function rotina_desenhar_ferramenta() {
    if (rotina == "" || rot == undefined || rot.alvo == undefined) return;
    if (rot.espera <= 0 || rot.alvo.faz == "" || rot.em_casa || global.estado == ESTADO.DIALOGO) return;
    var _s = (dir == DIR.ESQUERDA) ? -1 : 1, _t = rot.total - rot.espera, _a = draw_get_alpha();
    if (rot.alvo.faz == "enxada") {
        var _bate = (_t mod ENXADA_CICLO) >= 32;         // 0 = no alto, 1 = no chão
        if (!_bate) draw_sprite_ext(spr_ferramentas, 0, x + 8 + _s * 6, y + 3, _s, 1, 0, c_white, _a);
        else        draw_sprite_ext(spr_ferramentas, 0, x + 8 + _s * 10, y + 11, _s, 1, -90 * _s, c_white, _a);
    } else {
        draw_sprite_ext(spr_ferramentas, 1, x + 8 + _s * 9, y + 1, -_s, 1, -15 * _s, c_white, _a);
        draw_set_color(make_color_rgb(150, 214, 240));
        for (var i = 0; i < 4; i++) {                    // gotas caindo do bico, uma atrás da outra
            var _q = ((_t + i * 6) mod 24) / 24;
            var _gx = x + 8 + _s * (16 + _q * 3 + (i mod 2)), _gy = y + 1 + _q * 12;
            draw_rectangle(_gx, _gy, _gx, _gy + 1, false);
        }
        draw_set_color(c_white);
    }
}

// ---------- caminho ----------
// Busca em largura, igual à do scr_viagem, mas usando a grade pronta (bem mais rápida).
// Cada tile vira um número só: x + y * colunas. "_veio" guarda de qual tile cada um foi alcançado.
// _evitar = um tile a mais para desviar (alguém parado no meio do caminho).
function rotina_caminho(_fx, _fy, _evitar = undefined) {
    var _g = global.rotina_grade, _cols = array_length(_g), _lins = array_length(_g[0]);
    var _ini = (x div TILE) + (y div TILE) * _cols, _fim = _fx + _fy * _cols;
    if (_ini == _fim || !rotina_livre(_fx, _fy)) return [];
    var _veio = array_create(_cols * _lins, -1), _fila = [_ini];
    _veio[_ini] = _ini;
    if (_evitar != undefined) _veio[_evitar[0] + _evitar[1] * _cols] = -2;

    for (var i = 0; i < array_length(_fila) && _veio[_fim] == -1; i++) {
        var _a = _fila[i], _ax = _a mod _cols, _ay = _a div _cols;
        for (var d = 0; d < 4; d++) {
            var _x = _ax + (d == 0) - (d == 1), _y = _ay + (d == 2) - (d == 3);
            if (_x < 0 || _y < 0 || _x >= _cols || _y >= _lins || _g[_x][_y]) continue;
            var _k = _x + _y * _cols;
            if (_veio[_k] != -1) continue;
            _veio[_k] = _a;
            array_push(_fila, _k);
        }
    }
    if (_veio[_fim] < 0) return [];

    var _r = [];                                         // volta do fim até o começo
    for (var _k = _fim; _k != _ini; _k = _veio[_k]) array_insert(_r, 0, [_k mod _cols, _k div _cols]);
    return _r;
}
