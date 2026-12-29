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
hover_combatente = combatente_no_mouse(array_concat(vivos(inimigos),
    (estado == "alvo" && alvo_lado == "fora") ? alvos_validos() : vivos(grupo)));   // <<< NOVO

if (tremor > 0) tremor--;   // <<< NOVO

switch (estado) {
    // ---------------------------------------------------------------
    case "conjunto":        // <<< NOVO: atacar junto ou continuar sozinho?
        for (var i = 0; i < 2; i++) {
            var _r = comando_rect(i);
            if (hover_em(_r[0], _r[1], _r[2], _r[3])) {
                conjunto_sel = i;
                if (_clique) _ok = true;
            }
        }
        conjunto_sel = ciclo(conjunto_sel + _mov, 2);
        if (_ok && conjunto_sel == 0) conjunto_comecar();
        else if (_ok || _voltar)      iniciar_vez("Turno extra! ");
    break;

    case "conjunto_anim":   // <<< NOVO
        conjunto_t++;
        if (conjunto_t == CONJUNTO_GOLPE) conjunto_golpe();
        if (conjunto_t >= CONJUNTO_FIM) { estado = "mensagem"; timer = 70; }   // turno_extra já é false: a rodada segue
    break;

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
                case 1: // Habilidade: abre a lista   // <<< NOVO
                    hab_lista = atual.habilidades();
                    hab_sel   = 0;
                    estado    = "habilidade";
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
    case "habilidade":   // <<< NOVO: escolher uma habilidade
        var _pagh = (hab_sel div 6) * 6;
        for (var i = _pagh; i < min(_pagh + 6, array_length(hab_lista)); i++) {
            var _r = item_rect(i);
            if (hover_em(_r[0], _r[1], _r[2], _r[3])) {
                hab_sel = i;
                if (_clique) _ok = true;
            }
        }
        hab_sel = grade_mover(hab_sel, array_length(hab_lista), _mov, _mov_h);
        if (_ok) {
            var _hb = global.habilidades[$ hab_lista[hab_sel]];
            if (habilidade_impedida(_hb) != "") break;   // a dica embaixo explica o motivo
            hab_escolhida = hab_lista[hab_sel];
            acao_pendente = "habilidade";
            if (_hb.alvo == "proprio") { executar(atual, "habilidade", atual, hab_escolhida); break; }
            abrir_alvos(_hb.alvo);
        } else if (_voltar) {
            estado = "menu";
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
            // <<< NOVO: "inimigos" pega todos, então não tem um alvo só
            executar(atual, acao_pendente, (alvo_lado == "inimigos") ? undefined : _lista[alvo_sel],
                (acao_pendente == "habilidade") ? hab_escolhida : item_escolhido);
        } else if (_voltar) {
            estado = (acao_pendente == "atacar") ? "menu" : acao_pendente;   // <<< NOVO: volta para a lista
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
