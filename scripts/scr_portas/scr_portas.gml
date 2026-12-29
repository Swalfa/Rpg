// =====================================================================
//  scr_portas  —  tipos de porta e troca de sala com fade
//  modo "bater": porta FECHADA. Ao andar contra ela, abre e o herói entra.
//  modo "pisar": passagem ABERTA (caverna, escada, tapete). É só andar em cima.
// =====================================================================

global.tipos_porta = {
    madeira:      { sprite: "spr_porta_madeira", modo: "bater", quadros: 4, sub: 0, ox: 0,  oy: -8,  chao: false, som: "snd_porta",  cor: make_color_rgb(142, 96, 56) },
    ferro:        { sprite: "spr_porta_ferro",   modo: "bater", quadros: 4, sub: 0, ox: 0,  oy: -8,  chao: false, som: "snd_porta",  cor: make_color_rgb(84, 58, 40) },
    grade:        { sprite: "spr_porta_grade",   modo: "bater", quadros: 4, sub: 0, ox: 0,  oy: -8,  chao: false, som: "snd_grade",  cor: make_color_rgb(138, 138, 148) },
    alcapao:      { sprite: "spr_porta_alcapao", modo: "bater", quadros: 4, sub: 0, ox: 0,  oy: 0,   chao: true,  som: "snd_porta",  cor: make_color_rgb(104, 68, 38) },
    caverna:      { sprite: "spr_porta_caverna", modo: "pisar", quadros: 1, sub: 0, ox: -8, oy: -16, chao: false, som: "",           cor: make_color_rgb(40, 30, 36) },
    // <<< NOVO: entrada da mina (vila) e portão grande da masmorra. Têm 3 tiles de largura: deixe parede dos dois lados.
    mina:         { sprite: "spr_porta_mina",     modo: "pisar", quadros: 1, sub: 0, ox: -16, oy: -16, chao: false, som: "",         cor: make_color_rgb(40, 30, 36) },
    masmorra:     { sprite: "spr_porta_masmorra", modo: "bater", quadros: 4, sub: 0, ox: -16, oy: -24, chao: false, som: "snd_grade", cor: make_color_rgb(108, 106, 134) },
    escada_desce: { sprite: "spr_porta_escada",  modo: "pisar", quadros: 1, sub: 0, ox: 0,  oy: 0,   chao: true,  som: "",           cor: make_color_rgb(104, 104, 116) },
    escada_sobe:  { sprite: "spr_porta_escada",  modo: "pisar", quadros: 1, sub: 1, ox: 0,  oy: 0,   chao: true,  som: "",           cor: make_color_rgb(176, 128, 80) },
    tapete:       { sprite: "spr_porta_tapete",  modo: "pisar", quadros: 1, sub: 0, ox: 0,  oy: 0,   chao: true,  som: "",           cor: make_color_rgb(150, 50, 50) },
    invisivel:    { sprite: "",                  modo: "pisar", quadros: 1, sub: 0, ox: 0,  oy: 0,   chao: true,  som: "",           cor: c_white }
};

function porta_tipo(_tipo) {
    return global.tipos_porta[$ _tipo] ?? global.tipos_porta.invisivel;
}

//quando tiver som
// Toca um som se ele existir no projeto (sem os sons, nada quebra)
function som_tocar(_nome) {
    if (_nome == "") return;
    var _s = asset_get_index(_nome);
    if (_s != -1 && asset_get_type(_nome) == asset_sound) audio_play_sound(_s, 1, false);
}


// Escurece a tela, troca de sala e coloca o herói no tile (_tx, _ty)
function trocar_sala(_sala_nome, _tx, _ty, _dir) {
    var _sala = asset_get_index(_sala_nome);
    if (_sala == -1 || asset_get_type(_sala_nome) != asset_room) {
        show_debug_message("Porta: a sala '" + _sala_nome + "' não existe.");
        aviso_mostrar("Sala não encontrada: " + _sala_nome, c_red);
        return false;
    }
    if (instance_exists(obj_transicao)) return false;
    var _t = instance_create_depth(0, 0, -10000, obj_transicao);
    _t.sala     = _sala;
    _t.alvo_x   = _tx * TILE;
    _t.alvo_y   = _ty * TILE;
    _t.alvo_dir = _dir;
    return true;
}