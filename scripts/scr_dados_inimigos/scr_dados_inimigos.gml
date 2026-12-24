// =====================================================================
//  scr_dados_inimigos  —  inimigos de combate
//  "sprite" é opcional: se o sprite não existir, aparece um monstrinho provisório
// =====================================================================

function dados_inimigos() {
    global.inimigos = {
        lobo: {
            nome: "Lobo Cinzento", vida_max: 18, ataque: 7, defesa: 2, magia: 0, agilidade: 9,
            xp: 8, ouro: 2, cor: make_color_rgb(125, 125, 135), sprite: "spr_inimigo_lobo",
            golpe: "perfuracao", giro_queda: 180, fraquezas: ["corte", "fogo"], resistencias: ["gelo"]   // <<< NOVO
        },
        goblin: {
            nome: "Goblin", vida_max: 16, ataque: 6, defesa: 3, magia: 0, agilidade: 7,
            xp: 6, ouro: 5, cor: make_color_rgb(110, 150, 70), sprite: "spr_inimigo_goblin",
            golpe: "corte", fraquezas: ["perfuracao", "fogo"], resistencias: []   // <<< NOVO
        },
        bandido: {
            nome: "Bandido", vida_max: 28, ataque: 8, defesa: 4, magia: 0, agilidade: 6,
            xp: 15, ouro: 12, cor: make_color_rgb(140, 70, 60), sprite: "spr_inimigo_bandido",
            golpe: "corte", fraquezas: ["impacto"], resistencias: []   // <<< NOVO
        },
        esqueleto: {
            nome: "Esqueleto", vida_max: 22, ataque: 7, defesa: 6, magia: 0, agilidade: 4,
            xp: 12, ouro: 4, cor: make_color_rgb(225, 220, 200), sprite: "spr_inimigo_esqueleto",
            golpe: "impacto", fraquezas: ["impacto", "luz"], resistencias: ["perfuracao"]   // <<< NOVO
        }
    };
}
