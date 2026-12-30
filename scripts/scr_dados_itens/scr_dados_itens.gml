// =====================================================================
//  scr_dados_itens  —  banco de itens
//  tipo "equip": vai num SLOT e dá "bonus" de status. O sprite só aparece em NPCs comuns:
//     - se existir o sprite com o nome em "sprite", ele é desenhado por cima do corpo
//     - se não existir, o boneco provisório usa a "cor"
//  tipo "consumivel": usado no combate (cura).
//  Status possíveis: vida_max, ataque, defesa, magia, agilidade
// =====================================================================

function dados_itens() {
    global.itens = {
        // ---------------- CABEÇA ----------------
        capuz_couro: {
            nome: "Capuz de Couro", tipo: "equip", slot: SLOT.CABECA,
            bonus: { defesa: 1, agilidade: 1 },
            cor: make_color_rgb(120, 80, 50), sprite: "spr_eq_capuz_couro",
            desc: "Leve e discreto."
        },
        elmo_ferro: {
            nome: "Elmo de Ferro", tipo: "equip", slot: SLOT.CABECA,
            bonus: { defesa: 3, agilidade: -1 },
            cor: make_color_rgb(175, 180, 190), sprite: "spr_eq_elmo_ferro",
            desc: "Pesado, mas salva cabeças."
        },
        // ---------------- CORPO ----------------
        tunica_linho: {
            nome: "Túnica de Linho", tipo: "equip", slot: SLOT.CORPO,
            bonus: { vida_max: 4 },
            cor: make_color_rgb(70, 110, 160), sprite: "spr_eq_tunica_linho",
            desc: "Roupa simples de viajante."
        },
        cota_malha: {
            nome: "Cota de Malha", tipo: "equip", slot: SLOT.CORPO,
            bonus: { defesa: 4, vida_max: 6, agilidade: -1 },
            cor: make_color_rgb(150, 150, 165), sprite: "spr_eq_cota_malha",
            desc: "Anéis de aço entrelaçados."
        },
        manto_arcano: {
            nome: "Manto Arcano", tipo: "equip", slot: SLOT.CORPO,
            bonus: { magia: 4, defesa: 1 },
            cor: make_color_rgb(110, 60, 150), sprite: "spr_eq_manto_arcano",
            desc: "Bordado com runas que brilham no escuro."
        },
        // ---------------- ARMA ----------------
        adaga: {
            nome: "Adaga", tipo: "equip", slot: SLOT.ARMA,
            bonus: { ataque: 2, agilidade: 2 },
            cor: make_color_rgb(200, 200, 210), sprite: "spr_eq_adaga", tipo_golpe: "perfuracao",   // <<< NOVO
            desc: "Rápida e silenciosa."
        },
        presa_violeta: {   // <<< NOVO: adaga da Kimi. "veneno" funciona em qualquer arma.
            nome: "Presa Violeta", tipo: "equip", slot: SLOT.ARMA,
            bonus: { ataque: 3, agilidade: 3 }, veneno: { chance: 0.25, turnos: 3 },
            cor: make_color_rgb(150, 84, 200), sprite: "spr_eq_presa_violeta", tipo_golpe: "perfuracao",
            desc: "Lâmina roxa que às vezes envenena."
        },
        espada_ferro: {
            nome: "Espada de Ferro", tipo: "equip", slot: SLOT.ARMA,
            bonus: { ataque: 5 },
            cor: make_color_rgb(210, 215, 225), sprite: "spr_eq_espada_ferro", tipo_golpe: "corte",   // <<< NOVO
            desc: "Forjada por Borin."
        },
        cajado_carvalho: {
            nome: "Cajado de Carvalho", tipo: "equip", slot: SLOT.ARMA,
            bonus: { ataque: 1, magia: 5 },
            cor: make_color_rgb(140, 100, 60), sprite: "spr_eq_cajado_carvalho", tipo_golpe: "impacto",   // <<< NOVO
            desc: "Canaliza magia da natureza."
        },
        machado_guerra: {
            nome: "Machado de Guerra", tipo: "equip", slot: SLOT.ARMA,
            bonus: { ataque: 8, agilidade: -2 },
            cor: make_color_rgb(95, 95, 110), sprite: "spr_eq_machado_guerra", tipo_golpe: "corte",   // <<< NOVO
            desc: "Lento e devastador."
        },
        picareta: {   // <<< NOVO: arma da Dagna
            nome: "Picareta", tipo: "equip", slot: SLOT.ARMA,
            bonus: { ataque: 5 },
            cor: make_color_rgb(164, 168, 188), sprite: "spr_picareta", tipo_golpe: "impacto",
            desc: "Quebra pedra. E o que mais aparecer."
        },
        // ---------------- ESCUDO ----------------
        escudo_madeira: {
            nome: "Escudo de Madeira", tipo: "equip", slot: SLOT.ESCUDO,
            bonus: { defesa: 2 },
            cor: make_color_rgb(150, 100, 60), sprite: "spr_eq_escudo_madeira",
            desc: "Melhor que nada."
        },
        // ---------------- ACESSÓRIO ----------------
        amuleto_lua: {
            nome: "Amuleto da Lua", tipo: "equip", slot: SLOT.ACESSORIO,
            bonus: { magia: 2, vida_max: 4 },
            cor: make_color_rgb(180, 220, 255), sprite: "spr_eq_amuleto_lua",
            desc: "Frio ao toque."
        },
        // ---------------- CONSUMÍVEIS ----------------
        pocao_vida: {
            nome: "Poção de Vida", tipo: "consumivel", cura: 25, preco: 10,   // <<< NOVO: preço na loja (scr_loja)
            desc: "Recupera 25 de vida."
        },
        erva_curativa: {
            nome: "Erva Curativa", tipo: "consumivel", cura: 10, preco: 5, icone: 2,   // <<< NOVO: frame do spr_itens_chao
            desc: "Recupera 10 de vida."
        },
        // ---------------- MATERIAIS ----------------   // <<< NOVO: usados na forja (scr_melhorias)
        minerio: {
            nome: "Minério Azul", tipo: "material",
            desc: "O Bram usa para melhorar equipamentos."
        },
        // ---------------- CHAVES ----------------   // <<< NOVO
        // tipo "chave": só serve para abrir portas. "icone" = frame do spr_chaves.
        chave_ferro: {
            nome: "Chave de Ferro", tipo: "chave", icone: 0,
            desc: "Uma chave pesada. Abre alguma fechadura por aí."
        },
        chave_dourada: {
            nome: "Chave Dourada", tipo: "chave", icone: 1,
            desc: "Brilha mesmo no escuro."
        },
        chave_masmorra: {
            nome: "Chave Antiga", tipo: "chave", icone: 2,
            desc: "Coberta de limo. Cheira a masmorra."
        }
    };
    melhorias_criar();   // <<< NOVO: versões +1, +2 e +3 dos equipamentos (scr_melhorias)
}
