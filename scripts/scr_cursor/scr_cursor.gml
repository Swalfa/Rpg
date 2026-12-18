// =====================================================================
//  scr_cursor  —  cursor do mouse medieval (seta dourada ou espada)
//  A ponta (canto superior esquerdo) é o ponto do clique.
//  O estilo é escolhido em Configurações > Gráficos > Cursor.
//  Para mudar o desenho, edite a "arte" abaixo: cada letra é uma cor.
// =====================================================================

function cursor_iniciar() {
    var _pal = {
        k: make_color_rgb(35, 22, 15),     // contorno
        y: make_color_rgb(255, 235, 150),  // brilho dourado
        g: make_color_rgb(230, 180, 60),   // ouro
        G: make_color_rgb(165, 110, 30),   // ouro escuro
        w: make_color_rgb(235, 238, 245),  // lâmina (brilho)
        l: make_color_rgb(200, 205, 220),  // lâmina
        s: make_color_rgb(150, 160, 180),  // lâmina (sombra)
        r: make_color_rgb(210, 40, 50),    // rubi
        b: make_color_rgb(120, 70, 35),    // cabo de couro
        B: make_color_rgb(80, 45, 20)      // cabo (sombra)
    };

    // Estilo 0: seta dourada simples (padrão)
    var _simples = [
        "k...........",
        "kk..........",
        "kyk.........",
        "kygk........",
        "kyggk.......",
        "kygggk......",
        "kyggggk.....",
        "kygggggk....",
        "kyggggggk...",
        "kygggggggk..",
        "kygggGkkkkk.",
        "kygkgGk.....",
        "kyk.kgGk....",
        "kk..kggGk...",
        "k....kgGk...",
        ".....kggGk..",
        "......kkk..."
    ];
    // Estilo 1: espada
    var _espada = [
        "wkk...............",
        "kwsk..............",
        "klwsk.............",
        ".klwsk............",
        "..klwsk...........",
        "...klwsk..........",
        "....klwsk......k..",
        ".....klwsk....kgk.",
        "......klwsk..kgGk.",
        ".......klwskkgGk..",
        "........klwsgGk...",
        ".........klrGk....",
        ".........kgGbBk...",
        "........kgGkBbkk..",
        ".......kgGk.kkgGk.",
        "......kgGk...kGGk.",
        "......kGk.....kk..",
        ".......k.........."
    ];

    global.cursor_artes = [ cursor_montar(_simples, _pal), cursor_montar(_espada, _pal) ];
    global.cursor_hover  = false;   // está em cima de algo clicável?
    global.cursor_parado = 0;       // frames sem mexer o mouse
    window_set_cursor(cr_none);     // esconde a setinha do sistema
}

// Converte a arte (texto) numa lista de pixels [x, y, cor]
function cursor_montar(_arte, _pal) {
    var _px = [];
    for (var _y = 0; _y < array_length(_arte); _y++) {
        var _linha = _arte[_y];
        for (var _x = 0; _x < string_length(_linha); _x++) {
            var _c = string_char_at(_linha, _x + 1);
            if (_c != ".") array_push(_px, [_x, _y, _pal[$ _c]]);
        }
    }
    return _px;
}

function cursor_desenhar() {
    // some sozinho durante a exploração quando o mouse fica parado
    var _a = 1;
    if (global.estado == ESTADO.EXPLORAR && global.cursor_parado > 120) {
        _a = 1 - (global.cursor_parado - 120) / 30;
    }
    if (global.usando_controle) return;   // jogando no controle, o cursor some
    if (_a <= 0) return;

    var _mx = floor(mouse_gui_x());
    var _my = floor(mouse_gui_y());
    var _o  = mouse_check_button(mb_left) ? 1 : 0;    // "afunda" ao clicar

    draw_set_alpha(_a);
    // brilho dourado na ponta quando dá para clicar
    if (global.cursor_hover) {
        draw_set_alpha(_a * (0.35 + 0.15 * sin(current_time / 120)));
        draw_set_color(make_color_rgb(255, 210, 110));
        draw_circle(_mx + 1, _my + 1, 5, false);
        draw_set_alpha(_a);
    }
    var _px = global.cursor_artes[clamp(global.config.cursor_estilo, 0, 1)];
    for (var i = 0; i < array_length(_px); i++) {
        var _p = _px[i];
        draw_set_color(_p[2]);
        draw_rectangle(_mx + _p[0] + _o, _my + _p[1] + _o, _mx + _p[0] + _o, _my + _p[1] + _o, false);
    }
    draw_set_alpha(1);
    draw_set_color(c_white);
}
