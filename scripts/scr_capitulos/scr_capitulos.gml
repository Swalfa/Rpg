// =====================================================================
//  scr_capitulos  —  capítulos da história
//  O capítulo avança sozinho quando "concluido" devolve true.
//  Para criar mais, adicione blocos na lista (na ordem da história).
// =====================================================================

function dados_capitulos() {
    global.capitulos = [
        {
            titulo:   "O Viajante",
            desc:     "Você chega à vila de Pedra-Funda com pouco mais que a roupa do corpo e uma companhia de estrada.",
            objetivo: "Converse com Borin, o ferreiro anão da vila.",
            concluido: function() { return flag("ganhou_espada"); }
        },
        {
            titulo:   "A Estrada do Leste",
            desc:     "Borin avisou que um bandido está bloqueando a saída leste da vila.",
            objetivo: "Resolva o problema do bandido na estrada leste.",
            concluido: function() { return flag_alguma("bandido_derrotado|bandido_pago|bandido_acordo"); }
        },
        {
            titulo:   "Além de Pedra-Funda",
            desc:     "O caminho para o leste está livre. A verdadeira jornada começa agora.",
            objetivo: "Siga pela saída leste e conheça a vila de Campo-Claro.",
            concluido: function() { return false; }
        }
    ];

    // Nome bonito de cada mapa (aparece na aba Mapa)
    global.nomes_salas = {
        rm_vila: "Vila de Pedra-Funda",
        rm_vila2: "Vila de Campo-Claro",   // <<< NOVO: nome provisório
        rm_acampamento: "Acampamento",
        rm_farmacia: "Farmácia da Melissa",   // <<< NOVO
        rm_forja: "Forja do Borin",   // <<< NOVO
        rm_masmorra: "Mina Velha",
        rm_masmorra2: "Coração da Mina",
        rm_casa_vila: "Casa da Vila"   // <<< NOVO
    };
}

// Avança enquanto o capítulo atual estiver concluído. Devolve true se mudou.
function capitulo_atualizar() {
    var _antes = global.capitulo;
    while (global.capitulo < array_length(global.capitulos) - 1 && global.capitulos[global.capitulo].concluido()) {
        global.capitulo++;
    }
    return global.capitulo != _antes;
}

// Quanto da história já foi feito, de 0 a 100: capítulos concluídos / total.   // <<< NOVO
// Criou capítulos novos em global.capitulos? A conta se ajusta sozinha.
function historia_progresso(_flags = global.flags) {
    var _guardadas = global.flags, _feitos = 0, _total = array_length(global.capitulos);
    global.flags = _flags;                       // "concluido" olha as flags globais: usa as do save por um instante
    for (var i = 0; i < _total; i++) if (global.capitulos[i].concluido()) _feitos++;
    global.flags = _guardadas;
    return round(_feitos / _total * 100);
}

function capitulo_atual() {
    return global.capitulos[global.capitulo];
}

function capitulo_texto() {
    return "Capítulo " + string(global.capitulo + 1) + ": " + capitulo_atual().titulo;
}

function nome_sala(_sala) {
    var _n = room_get_name(_sala);
    return global.nomes_salas[$ _n] ?? _n;
}

function tempo_texto(_segundos) {
    var _h = _segundos div 3600;
    var _m = (_segundos div 60) mod 60;
    if (_h > 0) return string(_h) + "h " + string(_m) + "min";
    return string(_m) + " min";
}
