/// obj_loja — Step
if (espera > 0) { espera--; exit; }
if (erro > 0)  erro--;
if (feito > 0) feito--;

if (TECLA_VOLTAR || TECLA_MENU || mouse_check_button_pressed(mb_right)) { fechar(); exit; }

// cima/baixo: item. esquerda/direita: quantidade
var _n = array_length(itens), _dy = TECLA_BAIXO - TECLA_CIMA, _dx = TECLA_DIR - TECLA_ESQ;
if (_dy != 0) escolher(ciclo(sel + _dy, _n));
if (_dx != 0) mudar_qtd(_dx);

for (var i = 0; i < _n; i++) {
    var _y = linha_y(i);
    if (hover_em(22, _y - 4, 324, _y + 32)) escolher(i);
}
if (clique_em(menos.x1, menos.y1, menos.x2, menos.y2)) mudar_qtd(-1);
if (clique_em(mais.x1, mais.y1, mais.x2, mais.y2))     mudar_qtd(1);

if (TECLA_OK || clique_em(botao.x1, botao.y1, botao.x2, botao.y2)) comprar();
