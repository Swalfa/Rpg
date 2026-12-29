// =====================================================================
//  scr_habilidades  —  habilidades de combate e Vigor
//
//  Para criar uma habilidade: copie um bloco, mude os valores e coloque o
//  id dela na lista de alguém:
//     raça         -> "habilidade"  em scr_dados_racas
//     classe       -> "habilidades" em scr_novo_jogo
//     companheiro  -> "habilidades" em scr_companheiros
//
//  tipo:   "dano"     usa Ataque
//          "magia"    usa Magia e ignora metade da defesa
//          "cura"     recupera vida (usa Magia)
//          "provocar" os inimigos passam a mirar em quem usou
//          "levantar" traz de volta quem está FORA ou CAÍDO
//          "analisar" revela uma fraqueza do alvo   // <<< NOVO
//  alvo:   "inimigo" | "inimigos" (todos) | "aliado" | "fora" | "proprio"
//  golpe:  tipo do golpe (scr_tipos_golpe). "arma" = o da arma equipada
//  poder:  multiplica o status        custo: quanto Vigor gasta
//  Extras: vezes (quantos golpes), veneno e quebra (duração em turnos),
//          furtivo (multiplica o dano se o alvo já está caído)   // <<< NOVO
// =====================================================================

#macro VIGOR_POR_TURNO 2      // quanto volta no começo de cada turno
#macro VENENO_DANO     0.08   // parte da vida máxima perdida por turno

function dados_habilidades() {
    global.habilidades = {
        // ---------------- RAÇAS ----------------
        golpe_firme:       { nome: "Golpe Firme",       tipo: "dano",  alvo: "inimigo", golpe: "arma",    poder: 1.6, custo: 4, desc: "Um golpe forte e certeiro." },
        flecha_arcana:     { nome: "Flecha Arcana",     tipo: "magia", alvo: "inimigo", golpe: "luz",     poder: 1.8, custo: 5, desc: "Uma flecha de luz pura." },
        martelo_trovejante:{ nome: "Martelo Trovejante",tipo: "dano",  alvo: "inimigo", golpe: "impacto", poder: 1.9, custo: 6, desc: "Pancada que ecoa como trovão." },
        furia_brutal:      { nome: "Fúria Brutal",      tipo: "dano",  alvo: "inimigo", golpe: "arma",    poder: 2.1, custo: 7, desc: "Força total, sem pensar." },
        chama_infernal:    { nome: "Chama Infernal",    tipo: "magia", alvo: "inimigo", golpe: "fogo",    poder: 2.0, custo: 7, desc: "Fogo que vem do sangue." },
        bencao_sorte:      { nome: "Bênção da Sorte",   tipo: "cura",  alvo: "aliado",                    poder: 1.5, custo: 5, desc: "Recupera a vida de um aliado." },

        // ---------------- GUERREIRO ----------------
        corte_giratorio:   { nome: "Corte Giratório",   tipo: "dano",  alvo: "inimigos", golpe: "corte",  poder: 0.9, custo: 6, desc: "Atinge todos os inimigos." },
        provocar:          { nome: "Provocar",          tipo: "provocar", alvo: "proprio",                poder: 0,   custo: 3, desc: "Inimigos miram em você." },
        // ---------------- MAGO ----------------
        bola_fogo:         { nome: "Bola de Fogo",      tipo: "magia", alvo: "inimigo", golpe: "fogo",    poder: 1.7, custo: 6, desc: "Queima um inimigo." },
        lanca_gelo:        { nome: "Lança de Gelo",     tipo: "magia", alvo: "inimigo", golpe: "gelo",    poder: 1.7, custo: 6, desc: "Perfura com gelo." },
        // ---------------- LADINO ----------------
        golpe_duplo:       { nome: "Golpe Duplo",       tipo: "dano",  alvo: "inimigo", golpe: "arma",    poder: 0.8, custo: 5, vezes: 2, desc: "Dois ataques seguidos." },
        lamina_envenenada: { nome: "Lâmina Envenenada", tipo: "dano",  alvo: "inimigo", golpe: "arma",    poder: 0.9, custo: 5, veneno: 3, desc: "Fere e envenena por 3 turnos." },
        // ---------------- LYRA ----------------
        cura:              { nome: "Cura",              tipo: "cura",  alvo: "aliado",                    poder: 1.4, custo: 5, desc: "Recupera a vida de um aliado." },
        raio_luz:          { nome: "Raio de Luz",       tipo: "magia", alvo: "inimigos", golpe: "luz",    poder: 0.9, custo: 7, desc: "Atinge todos os inimigos." },
        // ---------------- DAGNA ----------------
        quebra_escudo:     { nome: "Quebra-Escudo",     tipo: "dano",  alvo: "inimigo", golpe: "arma",    poder: 1.1, custo: 5, quebra: 3, desc: "Corta a defesa por 3 turnos." },
        // ---------------- MIRA ----------------
        chuva_adagas:      { nome: "Chuva de Adagas",   tipo: "dano",  alvo: "inimigos", golpe: "perfuracao", poder: 0.8, custo: 6, desc: "Atinge todos os inimigos." },
        assobio:           { nome: "Assobio",           tipo: "levantar", alvo: "fora",                   poder: 0.3, custo: 4, desc: "Traz de volta um aliado." },
        // ---------------- KIMI ----------------   // <<< NOVO
        ataque_furtivo:    { nome: "Ataque Furtivo",    tipo: "dano",  alvo: "inimigo", golpe: "arma",    poder: 1.3, custo: 5, furtivo: 2, desc: "O dobro de dano em quem está caído." },
        veneno_violeta:    { nome: "Veneno Violeta",    tipo: "dano",  alvo: "inimigo", golpe: "arma",    poder: 1.0, custo: 6, veneno: 4, desc: "Fere e envenena por 4 turnos." },
        ler_adversario:    { nome: "Ler o Adversário",  tipo: "analisar", alvo: "inimigo",                poder: 0,   custo: 2, desc: "Descobre uma fraqueza." }
    };
}

// Tipo do golpe de uma habilidade nas mãos de alguém ("" = não é golpe)
function habilidade_golpe(_p, _h) {
    if (_h.tipo != "dano" && _h.tipo != "magia") return "";
    var _t = _h[$ "golpe"] ?? "arma";
    return (_t == "arma") ? _p.tipo_ataque() : _t;
}

// "Golpe Firme, Corte Giratório"
function habilidades_texto(_p) {
    var _ids = _p.habilidades(), _txt = "";
    for (var i = 0; i < array_length(_ids); i++) _txt += ((i > 0) ? ", " : "") + global.habilidades[$ _ids[i]].nome;
    return _txt;
}
