// =====================================================================
//  scr_opcoes  —  configurações do jogador (salvas em config.ini)
// =====================================================================

#macro NOME_JOGO      "RPG Medieval"            // troque pelo nome do seu jogo
#macro SUBTITULO_JOGO "Uma jornada pelos reinos esquecidos"
#macro VERSAO_JOGO    "v0.2"

function config_padrao() {
    return {
        // Áudio (0 a 1)
        volume:         0.8,
        volume_musica:  0.7,
        volume_efeitos: 0.8,
        // Gráficos
        tela_cheia:     false,
        escala:         4,       // janela 2x, 3x ou 4x
        vsync:          true,
        brilho:         1,       // 0.5 a 1
        numeros_dano:   true,    // números flutuando no combate
        cursor_estilo:  0,       // 0 seta dourada | 1 espada
        // Jogo
        vel_texto:      1,       // 0 lenta | 1 normal | 2 rápida | 3 instantânea
        vel_dia:        2,       // 0 parado | 1 lento | 2 normal | 3 rápido (ciclo dia/noite)
        encontros:      1        // 0 poucas | 1 normal | 2 muitas
    };
}

function config_carregar() {
    global.config  = config_padrao();
    global.teclas  = input_padrao();
    global.pad_mapa = pad_botoes_padrao();
    global.janela_aplicada = "";
    global.vsync_aplicado  = -1;
    global.musica_atual    = -1;

    ini_open("config.ini");
    var _nomes = variable_struct_get_names(global.config);
    for (var i = 0; i < array_length(_nomes); i++) {
        var _n = _nomes[i];
        var _v = global.config[$ _n];
        var _lido = ini_read_real("config", _n, is_bool(_v) ? (_v ? 1 : 0) : _v);
        global.config[$ _n] = is_bool(_v) ? (_lido == 1) : _lido;
    }
    for (var i = 0; i < array_length(global.acoes); i++) {
        var _a = global.acoes[i];
        var _p = global.teclas[$ _a];
        global.teclas[$ _a] = [ ini_read_real("teclas", _a + "_1", _p[0]),
                                ini_read_real("teclas", _a + "_2", _p[1]) ];
        global.pad_mapa[$ _a] = [ ini_read_real("controle", _a, global.pad_mapa[$ _a][0]) ];
    }
    ini_close();
}

function config_salvar() {
    ini_open("config.ini");
    var _nomes = variable_struct_get_names(global.config);
    for (var i = 0; i < array_length(_nomes); i++) {
        var _v = global.config[$ _nomes[i]];
        ini_write_real("config", _nomes[i], is_bool(_v) ? (_v ? 1 : 0) : _v);
    }
    for (var i = 0; i < array_length(global.acoes); i++) {
        var _a = global.acoes[i];
        ini_write_real("teclas", _a + "_1", global.teclas[$ _a][0]);
        ini_write_real("teclas", _a + "_2", global.teclas[$ _a][1]);
        ini_write_real("controle", _a, global.pad_mapa[$ _a][0]);
    }
    ini_close();
}

function config_aplicar() {
    var _c = global.config;
    audio_master_gain(_c.volume);
    if (global.musica_atual != -1 && audio_is_playing(global.musica_atual)) {
        audio_sound_gain(global.musica_atual, _c.volume_musica, 0);
    }

    if (_c.vsync != global.vsync_aplicado) {
        global.vsync_aplicado = _c.vsync;
        display_reset(0, _c.vsync);
    }

    // Só mexe na janela se algo mudou (evita a janela "pular")
    var _estado = string(_c.tela_cheia) + "_" + string(_c.escala);
    if (_estado == global.janela_aplicada) return;
    global.janela_aplicada = _estado;

    window_set_fullscreen(_c.tela_cheia);
    if (!_c.tela_cheia) {
        window_set_size(CAM_W * _c.escala, CAM_H * _c.escala);
        call_later(2, time_source_units_frames, window_center);
    }
}

// ---------- Áudio: use estas funções quando adicionar sons ----------
// Ex.: tocar_musica(snd_vila);  tocar_efeito(snd_espada);
function tocar_musica(_som) {
    if (global.musica_atual != -1) audio_stop_sound(global.musica_atual);
    global.musica_atual = audio_play_sound(_som, 10, true, global.config.volume_musica);
}

function parar_musica() {
    if (global.musica_atual != -1) audio_stop_sound(global.musica_atual);
    global.musica_atual = -1;
}

function tocar_efeito(_som) {
    return audio_play_sound(_som, 5, false, global.config.volume_efeitos);
}

// ---------- valores usados pelo jogo ----------
function config_vel_texto() {
    var _v = [0.4, 0.8, 1.6, 9999];
    return _v[clamp(global.config.vel_texto, 0, 3)];
}

function config_chance_encontro() {
    var _c = [0.03, CHANCE_ENCONTRO, 0.14];
    return _c[clamp(global.config.encontros, 0, 2)];
}

function usar_fonte_titulo() {
    if (variable_global_exists("fonte_titulo") && global.fonte_titulo != -1) draw_set_font(global.fonte_titulo);
    else usar_fonte();
}
