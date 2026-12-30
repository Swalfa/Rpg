// =====================================================================
//  scr_ui  —  as peças que montam todas as telas do jogo
//
//  Moldura, barra, cursor, ícone, divisor... Cada tela só junta as peças.
//  Mudou uma peça aqui (ou o sprite dela), mudou no jogo inteiro.
//  As imagens: spr_ui_painel (molduras), spr_ui_icones, spr_ui_cursor e
//  spr_ui_tecido (a estampa de fundo).
// =====================================================================

// Molduras: cada uma é um quadrado de 48x48 dentro do spr_ui_painel
enum UI { PAINEL, PLACA, BOTAO, QUADRO, BRILHO, FILETE }

// Ícones de 16x16, na mesma ordem do spr_ui_icones (novos sempre no final)
enum ICONE {
    ESPADA, HABILIDADE, MOCHILA, ESCUDO, BOTA, CORACAO, VIGOR,
    OURO, MINERIO, ELMO, ARMADURA, ANEL, MAGIA, XP,
    LACO, CAVEIRA, ROLO, ENGRENAGEM, MAPA, PESSOA, BARRACA,
    PENA, LIVRO, PORTA, SOL, LUA, POENTE, CERTO,
    SETA
}

#macro UI_OURO    make_color_rgb(255, 220, 140)
#macro UI_APAGADO make_color_rgb(180, 175, 195)

// Desenha uma moldura de qualquer tamanho sem esticar os cantos ("9 fatias"):
// os 4 cantos ficam inteiros, os lados esticam numa direção só e o meio, nas duas.
function ui_moldura(_tipo, _x1, _y1, _x2, _y2, _alfa = 1, _cor = c_white, _spr = spr_ui_painel) {   // <<< NOVO: _spr = outra imagem de moldura
    static _cantos = [16, 8, 8, 8, 8, 16];             // tamanho do canto de cada moldura
    _x1 = floor(_x1); _y1 = floor(_y1); _x2 = floor(_x2) + 1; _y2 = floor(_y2) + 1;
    var _w = _x2 - _x1, _h = _y2 - _y1;
    var _c = min(_cantos[_tipo], _w div 2, _h div 2);  // caixa pequena: canto menor
    var _ox = _tipo * 48, _m = 48 - _c * 2;            // _m = tamanho do meio no desenho original
    var _ex = (_w - _c * 2) / _m, _ey = (_h - _c * 2) / _m;
    for (var i = 0; i < 3; i++) for (var j = 0; j < 3; j++) {
        if ((i == 1 && _ex <= 0) || (j == 1 && _ey <= 0)) continue;
        draw_sprite_part_ext(_spr, 0,
            _ox + ((i == 0) ? 0 : ((i == 1) ? _c : 48 - _c)), (j == 0) ? 0 : ((j == 1) ? _c : 48 - _c),
            (i == 1) ? _m : _c, (j == 1) ? _m : _c,
            (i == 0) ? _x1 : ((i == 1) ? _x1 + _c : _x2 - _c), (j == 0) ? _y1 : ((j == 1) ? _y1 + _c : _y2 - _c),
            (i == 1) ? _ex : 1, (j == 1) ? _ey : 1, _cor, _alfa);
    }
}

// Painel grande: moldura + estampa + uma luz suave em cima
function ui_painel(_x1, _y1, _x2, _y2) {
    ui_moldura(UI.PAINEL, _x1, _y1, _x2, _y2);
    ui_estampa(_x1 + 6, _y1 + 6, _x2 - 6, _y2 - 6);
    ui_degrade(_x1 + 7, _y1 + 7, _x2 - 7, min(_y1 + 60, _y2 - 7), make_color_rgb(120, 96, 170), 0.16, 0.16, 0, 0);
}

function ui_estampa(_x1, _y1, _x2, _y2, _alfa = 1) {
    draw_sprite_part_ext(spr_ui_tecido, 0, _x1, _y1, max(1, _x2 - _x1), max(1, _y2 - _y1), _x1, _y1, 1, 1, c_white, _alfa);
}

// Retângulo de uma cor com transparência diferente em cada canto
// (esquerda-cima, direita-cima, esquerda-baixo, direita-baixo)
function ui_degrade(_x1, _y1, _x2, _y2, _cor, _a1, _a2, _a3, _a4) {
    draw_primitive_begin(pr_trianglestrip);
    draw_vertex_color(_x1, _y1, _cor, _a1);
    draw_vertex_color(_x2, _y1, _cor, _a2);
    draw_vertex_color(_x1, _y2, _cor, _a3);
    draw_vertex_color(_x2, _y2, _cor, _a4);
    draw_primitive_end();
}

// Fundo dos menus: escurece o jogo, mais nas bordas do que no meio
function ui_escurecer(_forca = 0.6) {
    draw_set_alpha(_forca);
    draw_set_color(make_color_rgb(10, 6, 18));
    draw_rectangle(0, 0, GUI_W, GUI_H, false);
    draw_set_alpha(1);
    ui_degrade(0, 0, GUI_W, 90, c_black, 0.5, 0.5, 0, 0);
    ui_degrade(0, GUI_H - 90, GUI_W, GUI_H, c_black, 0, 0, 0.5, 0.5);
}

// Linha escolhida: brilho que some para a direita e um filete na esquerda
function ui_selecao(_x1, _y1, _x2, _y2, _cor = UI_OURO) {
    var _p = 0.30 + 0.07 * sin(current_time / 220);
    ui_degrade(_x1, _y1, _x2, _y2, _cor, _p, 0.03, _p, 0.03);
    ui_degrade(_x1, _y1, _x2, _y1 + 1, _cor, 0.8, 0, 0.8, 0);
    ui_degrade(_x1, _y2, _x2, _y2 + 1, _cor, 0.8, 0, 0.8, 0);
    draw_set_color(_cor);
    draw_rectangle(_x1, _y1, _x1 + 1, _y2, false);
}

// Seta com a pedra vermelha, no lugar do ">". (_x, _y) = onde o texto ">" ficaria
function ui_cursor(_x, _y) {
    var _cy = (draw_get_valign() == fa_middle) ? _y : _y + 8;
    desenhar_canto(spr_ui_cursor, 0, _x - 4 + sin(current_time / 130) * 1.5, _cy - 8);
}

// Setinhas "<" e ">" dos lados de um valor (_lado: -1 = esquerda, 1 = direita)
function ui_seta(_x, _y, _lado) {
    draw_sprite_part_ext(spr_ui_icones, 0, ICONE.SETA * 16, 0, 16, 16, _x - 8 * _lado + sin(current_time / 160) * _lado, _y - 8, _lado, 1, c_white, draw_get_alpha());
}

function ui_icone(_qual, _x, _y, _esc = 1, _cor = c_white) {
    draw_sprite_part_ext(spr_ui_icones, 0, _qual * 16, 0, 16, 16, _x, _y, _esc, _esc, _cor, draw_get_alpha());
}

// Barra (vida, vigor, XP...). _pct vai de 0 a 100; a cor vai de _cor1 (vazia) a _cor2 (cheia)
function ui_barra(_x1, _y1, _x2, _y2, _pct, _cor1, _cor2) {
    _x1 = floor(_x1); _x2 = floor(_x2); _y1 = floor(_y1); _y2 = floor(_y2);
    _pct = clamp(_pct, 0, 100);
    var _grossa = (_y2 - _y1 >= 5);
    draw_set_color(make_color_rgb(12, 8, 18));
    draw_rectangle(_x1 - 1, _y1 - 1, _x2 + 1, _y2 + 1, false);
    if (_grossa) {
        draw_set_color(make_color_rgb(140, 104, 58));
        draw_rectangle(_x1 - 1, _y1 - 1, _x2 + 1, _y2 + 1, true);
    }
    draw_set_color(make_color_rgb(44, 36, 58));
    draw_rectangle(_x1 + _grossa, _y1 + _grossa, _x2 - _grossa, _y2 - _grossa, false);
    if (_pct > 0) {
        var _cor = merge_color(_cor1, _cor2, _pct / 100);
        if (_cor2 == UI_VIDA2) {                       // vida: vermelho, amarelo no meio e verde
            var _meio = make_color_rgb(236, 184, 64);
            _cor = (_pct < 50) ? merge_color(_cor1, _meio, _pct / 50) : merge_color(_meio, _cor2, _pct / 50 - 1);
        }
        var _fim = max(_x1 + _grossa + 1, lerp(_x1 + _grossa, _x2 - _grossa, _pct / 100));
        draw_set_color(merge_color(_cor, c_black, 0.25));
        draw_rectangle(_x1 + _grossa, _y1 + _grossa, _fim, _y2 - _grossa, false);
        draw_set_color(_cor);                          // a metade de cima é mais clara: parece cheia de líquido
        draw_rectangle(_x1 + _grossa, _y1 + _grossa, _fim, floor((_y1 + _y2) / 2), false);
        draw_set_color(merge_color(_cor, c_white, 0.55));
        draw_line(_x1 + _grossa, _y1 + _grossa, _fim, _y1 + _grossa);
    }
    draw_set_color(c_white);
}

#macro UI_VIDA1 make_color_rgb(222, 58, 58)
#macro UI_VIDA2 make_color_rgb(104, 206, 96)

// Linha que some nas pontas com um losango no meio
function ui_ornamento(_cx, _y, _larg, _cor = make_color_rgb(214, 172, 104)) {
    ui_degrade(_cx - _larg / 2, _y, _cx - 8, _y + 1, _cor, 0, 1, 0, 1);
    ui_degrade(_cx + 8, _y, _cx + _larg / 2, _y + 1, _cor, 1, 0, 1, 0);
    ui_losango(_cx, _y + 0.5, 5, _cor);
    ui_losango(_cx, _y + 0.5, 2, make_color_rgb(208, 72, 60));
    ui_losango(_cx - 11, _y + 0.5, 2, _cor);
    ui_losango(_cx + 11, _y + 0.5, 2, _cor);
}

function ui_losango(_x, _y, _r, _cor) {
    var _a = draw_get_alpha();
    draw_primitive_begin(pr_trianglestrip);
    draw_vertex_color(_x - _r, _y, _cor, _a);
    draw_vertex_color(_x, _y - _r, _cor, _a);
    draw_vertex_color(_x, _y + _r, _cor, _a);
    draw_vertex_color(_x + _r, _y, _cor, _a);
    draw_primitive_end();
}

// Título de uma parte do painel: texto dourado e uma linha até _x2
function ui_secao(_x, _y, _x2, _texto) {
    draw_set_halign(fa_left);
    var _cy = (draw_get_valign() == fa_middle) ? _y : _y + 8, _w = string_width(_texto);
    draw_set_color(UI_OURO);
    draw_text(_x, _y, _texto);
    if (_x + _w + 14 < _x2) {
        ui_losango(_x + _w + 9, _cy, 2.5, make_color_rgb(208, 72, 60));
        ui_degrade(_x + _w + 14, _cy, _x2, _cy + 1, make_color_rgb(214, 172, 104), 0.9, 0, 0.9, 0);
    }
}

// Faixa que some dos dois lados (avisos grandes)
function ui_faixa(_y1, _y2, _cor, _alfa, _larg = GUI_W) {
    var _a = (GUI_W - _larg) / 2, _b = GUI_W - _a, _q = _larg * 0.28;
    ui_degrade(_a, _y1, _a + _q, _y2, _cor, 0, _alfa, 0, _alfa);
    ui_degrade(_a + _q, _y1, _b - _q, _y2, _cor, _alfa, _alfa, _alfa, _alfa);
    ui_degrade(_b - _q, _y1, _b, _y2, _cor, _alfa, 0, _alfa, 0);
}

// Pedestal de luz embaixo do boneco grande (menus)
function ui_pedestal(_cx, _y, _raio) {
    gpu_set_blendmode(bm_add);
    draw_set_alpha(0.5);
    draw_circle_color(_cx, _y - _raio * 0.8, _raio * 1.35, make_color_rgb(96, 70, 110), c_black, false);
    gpu_set_blendmode(bm_normal);
    draw_set_alpha(1);
    draw_set_color(make_color_rgb(140, 104, 58));
    draw_ellipse(_cx - _raio, _y - 10, _cx + _raio, _y + 12, false);
    draw_set_color(make_color_rgb(52, 42, 70));
    draw_ellipse(_cx - _raio + 2, _y - 9, _cx + _raio - 2, _y + 9, false);
    draw_set_color(make_color_rgb(74, 60, 98));
    draw_ellipse(_cx - _raio * 0.7, _y - 6, _cx + _raio * 0.7, _y + 5, false);
}

// =====================================================================
//  BALÃO DE FALA   // <<< NOVO
// =====================================================================
#macro BALAO_TINTA  make_color_rgb(58, 34, 34)       // cor do texto no pergaminho

// Cor da fita de quem fala. Companheiros têm a sua; os outros ganham uma conforme o nome (sempre a mesma).
function fala_cor(_orador) {
    static _cores = {
        lyra: make_color_rgb(72, 128, 204), mira: make_color_rgb(58, 146, 96), kimi: make_color_rgb(140, 84, 192),
        dagna: make_color_rgb(212, 128, 48), bram: make_color_rgb(196, 74, 52)
    };
    static _outras = [make_color_rgb(172, 62, 72), make_color_rgb(48, 138, 146), make_color_rgb(178, 128, 44),
                      make_color_rgb(98, 122, 62), make_color_rgb(154, 78, 132)];
    var _p = _orador.pers;
    if (_p == undefined)        return make_color_rgb(136, 92, 60);      // narrador, placas
    if (_p == global.grupo[0])  return make_color_rgb(190, 58, 58);      // o herói
    if (variable_struct_exists(_cores, _p.comp)) return _cores[$ _p.comp];
    var _soma = 0;
    for (var i = 1; i <= string_length(_orador.nome); i++) _soma += ord(string_char_at(_orador.nome, i));
    return _outras[_soma mod array_length(_outras)];
}

// Balão grande. _narra = false: pergaminho com rabicho; true: rolo aberto.
// _abre vai de 0 a 1: o balão cresce a partir do rabicho, e o rolo se abre do meio para os lados.
// O spr_balao_fala tem os dois lado a lado, com 516x116 cada um.
function ui_balao(_narra, _abre) {
    var _q = 1 - _abre, _e = 1 - _q * _q * (1 - 1.6 * _abre);            // passa um pouquinho do tamanho e volta
    var _x = _narra ? 116 : 132, _y = 232;                               // canto do desenho já aberto
    var _ex = _e, _ey = _narra ? 1 : _e;
    var _ax = _narra ? 258 : 0, _ay = _narra ? 0 : 50;                   // ponto que fica parado (meio do rolo / ponta do rabicho)
    _x += _ax * (1 - _ex);  _y += _ay * (1 - _ey);
    var _al = min(1, _abre * 3);
    draw_sprite_part_ext(spr_balao_fala, 0, _narra ? 516 : 0, 0, 516, 116, _x + 3, _y + 5, _ex, _ey, c_black, 0.35 * _al);
    draw_sprite_part_ext(spr_balao_fala, 0, _narra ? 516 : 0, 0, 516, 116, _x, _y, _ex, _ey, c_white, _al);
}

// Fita com um texto. x, y = canto de cima, à esquerda. O desenho é cinza e recebe a cor aqui.
function ui_fita(_x, _y, _texto, _cor, _alfa = 1) {
    var _w = max(20, string_width(_texto) - 4);                          // só o meio estica (pontas de 28)
    draw_sprite_part_ext(spr_balao_fita, 0, 0,  0, 28, 34, _x,           _y, 1, 1, _cor, _alfa);
    draw_sprite_part_ext(spr_balao_fita, 0, 28, 0, 24, 34, _x + 28,      _y, _w / 24, 1, _cor, _alfa);
    draw_sprite_part_ext(spr_balao_fita, 0, 52, 0, 28, 34, _x + 28 + _w, _y, 1, 1, _cor, _alfa);
    draw_set_alpha(_alfa);
    draw_set_color(merge_color(_cor, c_black, 0.7));
    draw_text(_x + 27, _y + 8, _texto);
    draw_set_color(make_color_rgb(255, 246, 220));
    draw_text(_x + 26, _y + 7, _texto);
    draw_set_alpha(1);
}
