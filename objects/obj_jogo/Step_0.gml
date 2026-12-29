/// obj_jogo — Step
// Só conta tempo e checa capítulo quando estamos num mapa do jogo
if (instance_exists(obj_player)) {
    if (global.estado == ESTADO.EXPLORAR || global.estado == ESTADO.DIALOGO) {
        global.tempo_jogo += delta_time / 1000000;
    }
    if (global.estado == ESTADO.EXPLORAR && sala_ao_ar_livre()) ciclo_avancar();   // dia e noite
    if (global.estado == ESTADO.EXPLORAR) viagem_atualizar();   // <<< NOVO: quem está viajando sozinho
    if (global.estado == ESTADO.EXPLORAR && capitulo_atualizar()) {
        aviso   = capitulo_texto();
        aviso_t = 240;
    }
}
if (aviso_t > 0) aviso_t--;
emote_atualizar();
