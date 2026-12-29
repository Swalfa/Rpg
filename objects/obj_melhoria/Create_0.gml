/// obj_melhoria — Create  (tela da forja; o Bram abre pela conversa)
global.estado = ESTADO.MENU;

espera     = 4;        // ignora a tecla que escolheu a opção na conversa
aba        = 0;        // 0 = armas, 1 = armaduras
itens      = melhoria_lista(aba);
sel        = 0;
topo       = 0;        // primeira linha visível, quando a lista não cabe
VISIVEIS   = 6;
NOMES_ABA  = ["Armas", "Armaduras"];
martelo    = 0;        // conta para trás durante a animação
feito      = "";       // nome do item que acabou de melhorar
faiscas    = [];
erro       = 0;        // pisca o preço quando falta ouro

nomes_stat = { vida_max: "Vida", ataque: "Ataque", defesa: "Defesa", magia: "Magia", agilidade: "Agilidade" };
stats      = ["ataque", "magia", "defesa", "agilidade", "vida_max"];

// Posições usadas pelo Draw e pelo mouse no Step, assim os dois batem
linha_y = function(_i) { return 62 + (_i - topo) * 40; };
botao   = { x1: 356, y1: 288, x2: 612, y2: 316 };

aba_rect = function(_i) { return [22 + _i * 90, 20, 104 + _i * 90 + _i * 24, 42]; };
trocar_aba = function(_nova) {
    if (_nova == aba) return;
    aba = _nova;  itens = melhoria_lista(aba);  sel = 0;  topo = 0;  feito = "";
};

rolar = function() { topo = clamp(topo, max(0, sel - VISIVEIS + 1), sel); };

melhorar = function() {
    if (array_length(itens) == 0) return;
    var _a = itens[sel];
    if (melhoria_proxima(_a.id_item) == undefined) return;
    var _novo = melhoria_fazer(_a);
    if (_novo == undefined) { erro = 30; return; }       // falta ouro ou minério

    feito   = global.itens[$ _novo].nome;
    martelo = 50;
    som_tocar("snd_martelo");
    // refaz a lista e continua com o mesmo item escolhido
    itens = melhoria_lista(aba);
    for (var i = 0; i < array_length(itens); i++) {
        if (itens[i].id_item == _novo && itens[i].dono == _a.dono) sel = i;
    }
    rolar();
};

fechar = function() {
    instance_destroy();
    global.estado = ESTADO.EXPLORAR;
    global.bloqueio_input = 5;
};
