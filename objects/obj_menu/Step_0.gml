/// obj_menu — Step
if (espera > 0) { espera--; exit; }

var _p = global.grupo[membro];

if (modo == "slots") {
    // Q / E (ou ← →) troca de personagem
    var _troca = TECLA_DIR - TECLA_ESQ;
    membro   = ciclo(membro + _troca, array_length(global.grupo));
    slot_sel = ciclo(slot_sel + TECLA_BAIXO - TECLA_CIMA, SLOT.TOTAL);

    if (TECLA_OK) abrir_lista();
    else if (TECLA_VOLTAR || TECLA_MENU || mouse_check_button_pressed(mb_right)) fechar();
} else {
    lista_sel = ciclo(lista_sel + TECLA_BAIXO - TECLA_CIMA, array_length(lista));

    if (TECLA_OK) {
        var _escolhido = lista[lista_sel];
        var _antigo;
        if (_escolhido == "") {
            _antigo = _p.desequipar(slot_sel);
        } else {
            inv_remover(_escolhido);
            _antigo = _p.equipar(_escolhido);
        }
        if (_antigo != undefined) inv_adicionar(_antigo);   // o item velho volta para a mochila
        modo = "slots";
    } else if (TECLA_VOLTAR || mouse_check_button_pressed(mb_right)) {
        modo = "slots";
    }
}
