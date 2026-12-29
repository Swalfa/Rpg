// =====================================================================
//  scr_dados_inimigos  —  inimigos de combate
//  "sprite" é opcional: se o sprite não existir, aparece um monstrinho provisório
//  "veneno" também é opcional: serve para qualquer inimigo, não só a aranha   // <<< NOVO
// =====================================================================

function dados_inimigos() {
    global.inimigos = {
        lobo: {
            nome: "Lobo Cinzento", vida_max: 18, ataque: 7, defesa: 2, magia: 0, agilidade: 9,
            xp: 8, ouro: 2, cor: make_color_rgb(125, 125, 135), sprite: "spr_inimigo_lobo",
            golpe: "perfuracao", fraquezas: ["corte", "fogo"], resistencias: ["gelo"]   // <<< NOVO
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
        },
        // <<< NOVO: a mordida pode envenenar. "chance" vai de 0 a 1 e "turnos" é a duração.
        // "fio: true" desenha a teia subindo até o alto da tela (só para quem fica pendurado).
        aranha: {
            nome: "Aranha", vida_max: 20, ataque: 6, defesa: 3, magia: 0, agilidade: 8,
            xp: 10, ouro: 3, cor: make_color_rgb(54, 54, 54), sprite: "spr_aranha", fio: true,
            golpe: "perfuracao", fraquezas: ["fogo", "impacto"], resistencias: [],
            veneno: { chance: 0.4, turnos: 3 }
        },
        golem: {   // <<< NOVO: chefe da mina. Lento e duro: bata com impacto (a picareta da Dagna) ou gelo.
            nome: "Golem de Pedra", vida_max: 70, ataque: 11, defesa: 8, magia: 0, agilidade: 2,
            xp: 40, ouro: 25, cor: make_color_rgb(108, 108, 134), sprite: "spr_inimigo_golem",
            golpe: "impacto", fraquezas: ["impacto", "gelo"], resistencias: ["corte", "perfuracao", "fogo"]
        }
    };
}
