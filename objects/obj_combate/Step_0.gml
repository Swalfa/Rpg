/// obj_combate — Step

// números flutuantes e piscadas
for (var i = array_length(numeros) - 1; i >= 0; i--) {
    numeros[i].t--;
    numeros[i].y -= 0.6;
    if (numeros[i].t <= 0) array_delete(numeros, i, 1);
}
var _todos = array_concat(grupo, inimigos);
for (var i = 0; i < array_length(_todos); i++) if (_todos[i].flash > 0) _todos[i].flash--;

var _mov    = TECLA_BAIXO - TECLA_CIMA;
var _mov_h  = TECLA_DIR - TECLA_ESQ;     // <<< NOVO
var _ok     = TECLA_OK;
var _clique = mouse_check_button_pressed(mb_left);
var _voltar = TECLA_VOLTAR || mouse_check_button_pressed(mb_right);

// quem está embaixo do mouse (inimigo ou aliado), usado para dicas e alvos
hover_combatente = combatente_no_mouse(array_concat(vivos(inimigos), vivos(grupo)));

switch (estado) {
    case "inicio":
        timer--;
        if (timer <= 0 || _ok || _clique) { comecar_rodada(); proximo_turno(); }
    break;

    case "pensando":
        timer--;
        if (timer <= 0) turno_inimigo();
    break;

    case "mensagem":
        timer--;
        if (timer <= 0 || _ok || _clique) proximo_turno();
    break;

    // ---------------------------------------------------------------
    case "menu":
        // mouse nos comandos
        for (var i = 0; i < array_length(menu_opcoes); i++) {
            var _r = comando_rect(i);
            if (hover_em(_r[0], _r[1], _r[2], _r[3])) {
                menu_sel = i;
                if (_clique) _ok = true;
            }
        }
        // atalho: clicar direto num inimigo = atacar ele
        if (_clique && !_ok && hover_combatente != undefined && hover_combatente.lado == "inimigo") {
            executar(atual, "atacar", hover_combatente);
            break;
        }

        menu_sel = grade_mover(menu_sel, array_length(menu_opcoes), _mov, _mov_h);   // <<< NOVO
        if (_ok) {
            switch (menu_sel) {
                case 0: // Atacar
                    acao_pendente = "atacar";
                    abrir_alvos("inimigo");
                break;
                case 1: // Habilidade da raça
                    var _h = atual.habilidade;
                    if (atual.recarga > 0) {
                        mensagem = _h.nome + " recarregando (" + string(atual.recarga) + " turno(s)).";
                    } else {
                        acao_pendente = "habilidade";
                        abrir_alvos(_h.tipo == "cura" ? "grupo" : "inimigo");
                    }
                break;
                case 2: // Item
                    item_lista = inv_consumiveis();
                    if (array_length(item_lista) == 0) mensagem = "A mochila não tem itens de uso.";
                    else { item_sel = 0; estado = "item"; }
                break;
                case 3: executar(atual, "defender", atual); break;
                case 4: executar(atual, "fugir", undefined); break;
            }
        }
    break;

    // ---------------------------------------------------------------
    case "item":
        var _pag = (item_sel div 6) * 6;                                             // <<< NOVO
        for (var i = _pag; i < min(_pag + 6, array_length(item_lista)); i++) {       // <<< NOVO
            var _r = item_rect(i);
            if (hover_em(_r[0], _r[1], _r[2], _r[3])) {
                item_sel = i;
                if (_clique) _ok = true;
            }
        }
        item_sel = grade_mover(item_sel, array_length(item_lista), _mov, _mov_h);   // <<< NOVO
        if (_ok) {
            item_escolhido = item_lista[item_sel];
            acao_pendente  = "item";
            abrir_alvos("grupo");
        } else if (_voltar) {
            estado = "menu";
        }
    break;

    // ---------------------------------------------------------------
    case "alvo":
        var _lista = alvos_validos();
        // mouse: em cima do boneco (ou do quadro do aliado) seleciona, clique confirma
        for (var i = 0; i < array_length(_lista); i++) {
            var _c = _lista[i];
            var _sobre = (_c == hover_combatente);
            if (_sobre && (global.mouse_moveu || _clique)) {
                alvo_sel = i;
                if (_clique) _ok = true;
            }
        }
        alvo_sel = ciclo(alvo_sel + _mov + _mov_h, array_length(_lista));
        if (_ok) {
            executar(atual, acao_pendente, _lista[alvo_sel], item_escolhido);
        } else if (_voltar) {
            estado = (acao_pendente == "item") ? "item" : "menu";
        }
    break;

    // ---------------------------------------------------------------
    case "fim":
        if (_ok || _clique) {
            if (resultado == "derrota") game_restart();
            else combate_terminar();
        }
    break;
}
