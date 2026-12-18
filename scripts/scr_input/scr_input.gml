// =====================================================================
//  scr_input  —  controles remapeáveis
//  Cada ação tem 2 teclas (principal e alternativa). O jogo inteiro usa
//  input_check / input_pressed, nunca teclas fixas, então remapear no menu
//  vale para tudo. As teclas ficam salvas em config.ini.
// =====================================================================

function input_padrao() {
    return {
        cima:      [vk_up,     ord("W")],
        baixo:     [vk_down,   ord("S")],
        esquerda:  [vk_left,   ord("A")],
        direita:   [vk_right,  ord("D")],
        confirmar: [ord("Z"),  vk_enter],
        voltar:    [ord("X"),  vk_backspace],
        menu:      [ord("I"),  vk_tab],
        pausa:     [vk_escape, ord("P")]
    };
}

// Ordem e nomes que aparecem na tela de Controles
global.acoes      = ["cima", "baixo", "esquerda", "direita", "confirmar", "voltar", "menu", "pausa"];
global.acoes_nome = ["Mover para cima", "Mover para baixo", "Mover para esquerda", "Mover para direita",
                     "Confirmar / Falar", "Voltar / Cancelar", "Menu de equipamento", "Pausa"];

// =====================================================================
//  CONTROLE (Xbox, PlayStation, genéricos)
//  Botões fixos:  A/Cruz confirma  ·  B/Círculo volta  ·  Y/Triângulo equipamento
//                 Start/Options pausa  ·  D-pad ou analógico esquerdo movem
// =====================================================================
global.pad             = -1;      // índice do controle conectado (-1 = nenhum)
global.pad_tipo        = "xbox";  // "xbox" ou "playstation"
global.pad_estado      = {};      // ação apertada neste frame
global.pad_anterior    = {};      // ação apertada no frame anterior
global.usando_controle = false;   // último dispositivo usado foi o controle?
global.pad_mapa        = undefined;  // preenchido no primeiro input_atualizar

// Botão padrão de cada ação (remapeável em Configurações > Controle)
function pad_botoes_padrao() {
    return {
        cima:      [gp_padu],
        baixo:     [gp_padd],
        esquerda:  [gp_padl],
        direita:   [gp_padr],
        confirmar: [gp_face1],          // A  / Cruz
        voltar:    [gp_face2],          // B  / Círculo
        menu:      [gp_face4],          // Y  / Triângulo
        pausa:     [gp_start]           // Start / Options
    };
}

// Todos os botões que podem ser escolhidos no remapeamento
global.pad_botoes_todos = [gp_face1, gp_face2, gp_face3, gp_face4, gp_shoulderl, gp_shoulderr,
                           gp_shoulderlb, gp_shoulderrb, gp_select, gp_start, gp_stickl, gp_stickr,
                           gp_padu, gp_padd, gp_padl, gp_padr];

// Define o botão de uma ação. Se já era de outra ação, os dois trocam.
function pad_definir(_acao, _botao) {
    var _alvo   = global.pad_mapa[$ _acao];
    var _antigo = _alvo[0];
    for (var i = 0; i < array_length(global.acoes); i++) {
        var _arr = global.pad_mapa[$ global.acoes[i]];
        if (_arr[0] == _botao) _arr[@ 0] = _antigo;
    }
    _alvo[@ 0] = _botao;
}

// Primeiro botão apertado neste frame (ou -1)
function pad_botao_apertado() {
    if (global.pad == -1) return -1;
    for (var i = 0; i < array_length(global.pad_botoes_todos); i++) {
        if (gamepad_button_check_pressed(global.pad, global.pad_botoes_todos[i])) return global.pad_botoes_todos[i];
    }
    return -1;
}

function pad_botao_nome(_b) {
    var _ps = (global.pad_tipo == "playstation");
    switch (_b) {
        case gp_face1:      return _ps ? "Cruz" : "A";
        case gp_face2:      return _ps ? "Círculo" : "B";
        case gp_face3:      return _ps ? "Quadrado" : "X";
        case gp_face4:      return _ps ? "Triângulo" : "Y";
        case gp_shoulderl:  return _ps ? "L1" : "LB";
        case gp_shoulderr:  return _ps ? "R1" : "RB";
        case gp_shoulderlb: return _ps ? "L2" : "LT";
        case gp_shoulderrb: return _ps ? "R2" : "RT";
        case gp_select:     return _ps ? "Share" : "View";
        case gp_start:      return _ps ? "Options" : "Menu";
        case gp_stickl:     return _ps ? "L3" : "LS";
        case gp_stickr:     return _ps ? "R3" : "RS";
        case gp_padu:       return "D-pad Cima";
        case gp_padd:       return "D-pad Baixo";
        case gp_padl:       return "D-pad Esq.";
        case gp_padr:       return "D-pad Dir.";
    }
    return "Botão " + string(_b);
}

// Chamado uma vez por frame (Begin Step do obj_jogo)
function input_atualizar() {
    if (global.pad_mapa == undefined) global.pad_mapa = pad_botoes_padrao();
    // procura o primeiro controle conectado
    if (global.pad == -1 || !gamepad_is_connected(global.pad)) {
        global.pad = -1;
        for (var i = 0; i < 12; i++) {
            if (gamepad_is_connected(i)) {
                global.pad = i;
                gamepad_set_axis_deadzone(i, 0.35);
                var _d = string_upper(gamepad_get_description(i));
                global.pad_tipo = (string_pos("PS", _d) > 0 || string_pos("SONY", _d) > 0 || string_pos("DUALSENSE", _d) > 0
                                || string_pos("DUALSHOCK", _d) > 0 || string_pos("WIRELESS CONTROLLER", _d) > 0) ? "playstation" : "xbox";
                break;
            }
        }
    }

    var _algum = false;
    for (var i = 0; i < array_length(global.acoes); i++) {
        var _a = global.acoes[i];
        global.pad_anterior[$ _a] = global.pad_estado[$ _a] ?? false;
        var _agora = pad_acao(_a);
        global.pad_estado[$ _a] = _agora;
        if (_agora) _algum = true;
    }

    // qual dispositivo o jogador está usando (muda as dicas na tela e o cursor)
    if (_algum) global.usando_controle = true;
    if (keyboard_check_pressed(vk_anykey) || mouse_check_button_pressed(mb_any)) global.usando_controle = false;
}

function pad_acao(_acao) {
    var _p = global.pad;
    if (_p == -1) return false;
    var _b = global.pad_mapa[$ _acao];
    for (var i = 0; i < array_length(_b); i++) if (gamepad_button_check(_p, _b[i])) return true;
    var _h = gamepad_axis_value(_p, gp_axislh);
    var _v = gamepad_axis_value(_p, gp_axislv);
    switch (_acao) {
        case "cima":     return _v < -0.5 && abs(_v) >= abs(_h);
        case "baixo":    return _v >  0.5 && abs(_v) >= abs(_h);
        case "esquerda": return _h < -0.5 && abs(_h) >  abs(_v);
        case "direita":  return _h >  0.5 && abs(_h) >  abs(_v);
    }
    return false;
}

// Só o controle (útil onde o teclado está sendo usado para digitar/remapear)
function pad_pressed(_acao) {
    return (global.pad_estado[$ _acao] ?? false) && !(global.pad_anterior[$ _acao] ?? false);
}

function botao_nome(_acao) {
    if (global.pad_mapa == undefined) global.pad_mapa = pad_botoes_padrao();
    return pad_botao_nome(global.pad_mapa[$ _acao][0]);
}

// ---------- leitura das ações (teclado + controle) ----------
function input_check(_acao) {
    var _k = global.teclas[$ _acao];
    if ((_k[0] > 0 && keyboard_check(_k[0])) || (_k[1] > 0 && keyboard_check(_k[1]))) return true;
    return global.pad_estado[$ _acao] ?? false;
}

function input_pressed(_acao) {
    var _k = global.teclas[$ _acao];
    if ((_k[0] > 0 && keyboard_check_pressed(_k[0])) || (_k[1] > 0 && keyboard_check_pressed(_k[1]))) return true;
    return (global.pad_estado[$ _acao] ?? false) && !(global.pad_anterior[$ _acao] ?? false);
}

// Define uma tecla. Se ela já era usada em outra ação, as duas trocam de lugar.
function input_definir(_acao, _slot, _tecla) {
    var _alvo   = global.teclas[$ _acao];
    var _antiga = _alvo[_slot];
    for (var i = 0; i < array_length(global.acoes); i++) {
        var _arr = global.teclas[$ global.acoes[i]];
        for (var s = 0; s < 2; s++) {
            if (_arr[s] == _tecla) _arr[@ s] = _antiga;
        }
    }
    _alvo[@ _slot] = _tecla;
}

function tecla_da_acao(_acao) {
    if (global.usando_controle) return botao_nome(_acao);   // dicas mostram o botão do controle
    if (_acao == "voltar") return "Esc";   // Esc é o padrão para sair de qualquer menu
    return tecla_nome(global.teclas[$ _acao][0]);
}

function tecla_nome(_k) {
    if (_k <= 0) return "---";
    switch (_k) {
        case vk_up:        return "Seta Cima";
        case vk_down:      return "Seta Baixo";
        case vk_left:      return "Seta Esq.";
        case vk_right:     return "Seta Dir.";
        case vk_enter:     return "Enter";
        case vk_space:     return "Espaço";
        case vk_backspace: return "Backspace";
        case vk_tab:       return "Tab";
        case vk_shift:     return "Shift";
        case vk_lshift:    return "Shift Esq.";
        case vk_rshift:    return "Shift Dir.";
        case vk_control:   return "Ctrl";
        case vk_lcontrol:  return "Ctrl Esq.";
        case vk_rcontrol:  return "Ctrl Dir.";
        case vk_alt:       return "Alt";
        case vk_lalt:      return "Alt Esq.";
        case vk_ralt:      return "Alt Dir.";
        case vk_home:      return "Home";
        case vk_end:       return "End";
        case vk_delete:    return "Delete";
        case vk_insert:    return "Insert";
        case vk_pageup:    return "Page Up";
        case vk_pagedown:  return "Page Down";
        case vk_escape:    return "Esc";
        case 186: return "Ç";
        case 187: return "=";
        case 188: return ",";
        case 189: return "-";
        case 190: return ".";
        case 191: return ";";
        case 192: return "'";
        case 219: return "´";
        case 220: return "]";
        case 221: return "[";
    }
    if (_k >= vk_f1 && _k <= vk_f12)           return "F" + string(_k - vk_f1 + 1);
    if (_k >= vk_numpad0 && _k <= vk_numpad9)   return "Num " + string(_k - vk_numpad0);
    if ((_k >= ord("A") && _k <= ord("Z")) || (_k >= ord("0") && _k <= ord("9"))) return chr(_k);
    return "Tecla " + string(_k);
}
