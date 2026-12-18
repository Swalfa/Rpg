/// obj_dialogo — Step
if (espera > 0) { espera--; exit; }

// Esc encerra a conversa a qualquer momento
if (TECLA_VOLTAR) { encerrar(); exit; }

var _len      = string_length(texto);
var _completo = chars >= _len;
if (!_completo) chars = min(chars + config_vel_texto(), _len);   // velocidade (Configurações)

var _ok     = TECLA_OK;
var _clique = mouse_check_button_pressed(mb_left);
var _n      = array_length(opcoes);

// ---------- MOUSE ----------
if (_completo && _n > 0) {
    // passar por cima seleciona, clicar escolhe
    var _l = layout_opcoes();
    for (var i = 0; i < _n; i++) {
        var _y = opcao_y(_l, i);
        if (hover_em(_l.x1, _y - 4, _l.x2, _y + 18)) {
            escolha = i;
            if (_clique) _ok = true;
        }
    }
} else if (_clique && mouse_sobre(16, 204, 624, 344)) {
    _ok = true;   // clicar no balão completa o texto / avança
}

// ---------- CONFIRMAR ----------
if (_ok) {
    if (!_completo) { chars = _len; exit; }       // 1º toque: mostra o texto todo

    if (_n > 0) {
        var _op = opcoes[escolha];
        aplicar_escolha(_op);
        carregar_no(_op.ir);
    } else {
        carregar_no(no[$ "ir"] ?? "fim");
    }
    exit;
}

if (_completo && _n > 0) {
    escolha = ciclo(escolha + TECLA_BAIXO - TECLA_CIMA, _n);
}
