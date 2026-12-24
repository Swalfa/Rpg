// =====================================================================
//  scr_dados_racas  —  raças jogáveis
//  Para criar uma raça nova, copie um bloco e mude os valores.
//  "traco" muda o boneco provisório: "orelhas", "barba", "presas", "chifres" ou "".
//  Habilidade: tipo "dano" (usa Ataque), "magia" (usa Magia e ignora metade
//  da defesa) ou "cura" (cura um aliado). "recarga" = turnos de espera.
//  "golpe" = tipo do golpe (scr_tipos_golpe); "arma" usa o tipo da arma equipada.   // <<< NOVO
// =====================================================================

function dados_racas() {
    global.racas = {
        humano: {
            nome: "Humano", desc: "Versáteis e determinados.",
            vida_max: 32, ataque: 6, defesa: 5, magia: 4, agilidade: 6,
            cor_pele: make_color_rgb(234, 192, 155), cor_cabelo: make_color_rgb(90, 60, 35), traco: "",
            habilidade: { nome: "Golpe Firme", tipo: "dano", poder: 1.6, recarga: 2, golpe: "arma" },
            fraquezas: [], resistencias: []   // <<< NOVO
        },
        elfo: {
            nome: "Elfo", desc: "Ágeis, ligados à magia antiga.",
            vida_max: 26, ataque: 5, defesa: 4, magia: 8, agilidade: 9,
            cor_pele: make_color_rgb(245, 222, 195), cor_cabelo: make_color_rgb(230, 210, 140), traco: "orelhas",
            habilidade: { nome: "Flecha Arcana", tipo: "magia", poder: 1.8, recarga: 2, golpe: "luz" },
            fraquezas: ["impacto"], resistencias: ["luz"]   // <<< NOVO
        },
        anao: {
            nome: "Anão", desc: "Duros como a pedra das montanhas.",
            vida_max: 40, ataque: 7, defesa: 8, magia: 2, agilidade: 3,
            cor_pele: make_color_rgb(215, 160, 125), cor_cabelo: make_color_rgb(160, 70, 30), traco: "barba",
            habilidade: { nome: "Martelo Trovejante", tipo: "dano", poder: 1.9, recarga: 3, golpe: "impacto" },
            fraquezas: ["perfuracao"], resistencias: ["impacto"]   // <<< NOVO
        },
        orc: {
            nome: "Orc", desc: "Força bruta e coragem sem limites.",
            vida_max: 38, ataque: 9, defesa: 4, magia: 1, agilidade: 5,
            cor_pele: make_color_rgb(120, 165, 90), cor_cabelo: make_color_rgb(30, 30, 30), traco: "presas",
            habilidade: { nome: "Fúria Brutal", tipo: "dano", poder: 2.1, recarga: 3, golpe: "arma" },
            fraquezas: ["fogo"], resistencias: ["corte"]   // <<< NOVO
        },
        tiefling: {
            nome: "Tiefling", desc: "Sangue infernal, talento para o fogo.",
            vida_max: 28, ataque: 5, defesa: 4, magia: 9, agilidade: 7,
            cor_pele: make_color_rgb(190, 85, 95), cor_cabelo: make_color_rgb(40, 20, 50), traco: "chifres",
            habilidade: { nome: "Chama Infernal", tipo: "magia", poder: 2.0, recarga: 3, golpe: "fogo" },
            fraquezas: ["luz"], resistencias: ["fogo"]   // <<< NOVO
        },
        halfling: {
            nome: "Halfling", desc: "Pequenos, rápidos e sortudos.",
            vida_max: 24, ataque: 5, defesa: 3, magia: 5, agilidade: 11,
            cor_pele: make_color_rgb(240, 200, 170), cor_cabelo: make_color_rgb(120, 80, 40), traco: "",
            habilidade: { nome: "Bênção da Sorte", tipo: "cura", poder: 1.5, recarga: 3 },
            fraquezas: ["corte"], resistencias: []   // <<< NOVO
        }
    };
}
