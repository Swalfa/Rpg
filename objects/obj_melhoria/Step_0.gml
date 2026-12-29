/// obj_melhoria — Step
if (espera > 0) { espera--; exit; }
if (erro > 0) erro--;

// faíscas do martelo
for (var i = array_length(faiscas) - 1; i >= 0; i--) {
    var _f = faiscas[i];
    _f.x += _f.vx;  _f.y += _f.vy;  _f.vy += 0.25;  _f.vida--;
    if (_f.vida <= 0) array_delete(faiscas, i, 1);
}
if (martelo > 0) {
    if (martelo mod 16 == 2) repeat (14) {      // três batidas
        array_push(faiscas, { x: 484, y: 112, vx: random_range(-4, 4), vy: random_range(-4, -1), vida: irandom_range(14, 26) });
    }
    martelo--;
    exit;                                       // sem comandos: evita melhorar duas vezes sem querer
}

// troca de aba: esquerda/direita ou clique
var _dx = TECLA_DIR - TECLA_ESQ;
if (_dx != 0) trocar_aba(ciclo(aba + _dx, 2));
for (var i = 0; i < 2; i++) { var _r = aba_rect(i); if (clique_em(_r[0], _r[1], _r[2], _r[3])) trocar_aba(i); }

var _n = array_length(itens);
if (TECLA_VOLTAR || TECLA_MENU || mouse_check_button_pressed(mb_right)) { fechar(); exit; }
if (_n == 0) { if (TECLA_OK) fechar(); exit; }

var _dy = TECLA_BAIXO - TECLA_CIMA;
if (_dy != 0) { sel = ciclo(sel + _dy, _n); rolar(); feito = ""; }

for (var i = topo; i < min(_n, topo + VISIVEIS); i++) {
    var _y = linha_y(i);
    if (hover_em(22, _y - 4, 324, _y + 32) && sel != i) { sel = i; feito = ""; }
}

if (TECLA_OK || clique_em(botao.x1, botao.y1, botao.x2, botao.y2)) melhorar();
