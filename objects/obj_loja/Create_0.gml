/// obj_loja — Create  (tela de compra; aberta por loja_abrir, que já entrega a variável "loja")
global.estado = ESTADO.MENU;

espera = 4;          // ignora a tecla que escolheu a opção na conversa
itens  = loja.itens;
sel    = 0;
qtd    = 1;
erro   = 0;          // pisca o total quando falta ouro
feito  = 0;          // conta para trás depois de uma compra (o item dá um pulinho)
fala   = "Fique à vontade!";

// quem está atendendo: procura na sala, para usar o mesmo boneco
dono = undefined;
var _quem = loja.dono, _achou = undefined;
with (obj_npc) if (pers.comp == _quem) _achou = pers;
dono = _achou;

// Posições usadas pelo Draw e pelo mouse no Step, assim os dois batem
linha_y = function(_i) { return 62 + _i * 40; };
menos   = { x1: 414, y1: 226, x2: 442, y2: 250 };
mais    = { x1: 526, y1: 226, x2: 554, y2: 250 };
botao   = { x1: 356, y1: 288, x2: 612, y2: 316 };

mudar_qtd = function(_d) { qtd = clamp(qtd + _d, 1, LOJA_MAX); };
escolher  = function(_i) { if (_i != sel) { sel = _i; qtd = 1; } };

comprar = function() {
    var _id = itens[sel];
    if (!loja_comprar(_id, qtd)) {
        erro = 30;
        fala = "Hmm, falta ouro para isso.";
        som_tocar("snd_porta_trancada");
        return;
    }
    feito = 24;
    fala  = (qtd > 1) ? "Todos frescos, de hoje!" : "Boa escolha! Cuide-se na estrada.";
    qtd   = 1;
    som_tocar("snd_compra");
};

fechar = function() {
    instance_destroy();
    global.estado = ESTADO.EXPLORAR;
    global.bloqueio_input = 5;
};
