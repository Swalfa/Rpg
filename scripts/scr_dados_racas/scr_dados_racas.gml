// =====================================================================
//  scr_dados_racas  —  raças jogáveis
//  Para criar uma raça nova, copie um bloco e mude os valores.
//  "traco" muda o boneco provisório: "orelhas", "barba", "presas", "chifres" ou "".
//  Habilidade: id de uma habilidade do scr_habilidades (todos da raça têm).   // <<< NOVO
// =====================================================================

function dados_racas() {
    global.racas = {
        humano: {
            penteado: "curto", barba: "nenhuma", baixo: false, cor_olhos: make_color_rgb(110, 66, 36),   // <<< NOVO: aparência padrão
            nome: "Humano", desc: "Versáteis e determinados.",
            vida_max: 32, ataque: 6, defesa: 5, magia: 4, agilidade: 6,
            cor_pele: make_color_rgb(234, 192, 155), cor_cabelo: make_color_rgb(90, 60, 35), traco: "",
            habilidade: "golpe_firme",   // <<< NOVO: id em scr_habilidades
            fraquezas: [], resistencias: []   // <<< NOVO
        },
        elfo: {
            penteado: "longo", barba: "nenhuma", baixo: false, cor_olhos: make_color_rgb(60, 156, 108),   // <<< NOVO: aparência padrão
            nome: "Elfo", desc: "Ágeis, ligados à magia antiga.",
            vida_max: 26, ataque: 5, defesa: 4, magia: 8, agilidade: 9,
            cor_pele: make_color_rgb(245, 222, 195), cor_cabelo: make_color_rgb(230, 210, 140), traco: "orelhas",
            habilidade: "flecha_arcana",   // <<< NOVO: id em scr_habilidades
            fraquezas: ["impacto"], resistencias: ["luz"]   // <<< NOVO
        },
        anao: {
            penteado: "curto", barba: "longa", baixo: true, cor_olhos: make_color_rgb(90, 120, 160),   // <<< NOVO: aparência padrão
            nome: "Anão", desc: "Duros como a pedra das montanhas.",
            vida_max: 40, ataque: 7, defesa: 8, magia: 2, agilidade: 3,
            cor_pele: make_color_rgb(215, 160, 125), cor_cabelo: make_color_rgb(160, 70, 30), traco: "barba",
            habilidade: "martelo_trovejante",   // <<< NOVO: id em scr_habilidades
            fraquezas: ["perfuracao"], resistencias: ["impacto"]   // <<< NOVO
        },
        orc: {
            penteado: "moicano", barba: "nenhuma", baixo: false, cor_olhos: make_color_rgb(200, 64, 48),   // <<< NOVO: aparência padrão
            nome: "Orc", desc: "Força bruta e coragem sem limites.",
            vida_max: 38, ataque: 9, defesa: 4, magia: 1, agilidade: 5,
            cor_pele: make_color_rgb(120, 165, 90), cor_cabelo: make_color_rgb(30, 30, 30), traco: "presas",
            habilidade: "furia_brutal",   // <<< NOVO: id em scr_habilidades
            fraquezas: ["fogo"], resistencias: ["corte"]   // <<< NOVO
        },
        tiefling: {
            penteado: "longo", barba: "nenhuma", baixo: false, cor_olhos: make_color_rgb(248, 216, 72),   // <<< NOVO: aparência padrão
            nome: "Tiefling", desc: "Sangue infernal, talento para o fogo.",
            vida_max: 28, ataque: 5, defesa: 4, magia: 9, agilidade: 7,
            cor_pele: make_color_rgb(190, 85, 95), cor_cabelo: make_color_rgb(40, 20, 50), traco: "chifres",
            habilidade: "chama_infernal",   // <<< NOVO: id em scr_habilidades
            fraquezas: ["luz"], resistencias: ["fogo"]   // <<< NOVO
        },
        halfling: {
            penteado: "curto", barba: "nenhuma", baixo: true, cor_olhos: make_color_rgb(110, 90, 40),   // <<< NOVO: aparência padrão
            nome: "Halfling", desc: "Pequenos, rápidos e sortudos.",
            vida_max: 24, ataque: 5, defesa: 3, magia: 5, agilidade: 11,
            cor_pele: make_color_rgb(240, 200, 170), cor_cabelo: make_color_rgb(120, 80, 40), traco: "",
            habilidade: "bencao_sorte",   // <<< NOVO: id em scr_habilidades
            fraquezas: ["corte"], resistencias: []   // <<< NOVO
        }
    };
}
