# RPG Medieval (GameMaker) — contexto para o Claude Code

> Este arquivo resume tudo o que já foi feito neste projeto em conversas anteriores no Claude (chat).
> **O código desta pasta é a fonte da verdade.** O Pedro integra as mudanças à mão e às vezes muda coisas por conta própria. Se algo aqui discordar do código, confie no código e avise.

## Sobre o projeto e o Pedro
- **Quem é:** Pedro, estudante de Engenharia da Computação. Está aprendendo GameMaker com este jogo.
- **Idioma:** responda **sempre em português (Brasil)**. Todo o código usa nomes em português (variáveis, funções, comentários).
- **O jogo:** RPG medieval top-down. A exploração lembra Zelda/Pokémon antigos e a inspiração é Baldur's Gate 3, mas **sem rolagem de dados na tela**. Tem raças, combate por turnos, equipamentos que mudam só os status, diálogos com retrato e opções, companheiros com aprovação, reputação, acampamento e ciclo de dia/noite.
- **Versão:** GameMaker LTS 2026 (2026.1), GML moderno (structs, métodos, `??`, `[$ ]`).

### Como o Pedro gosta de trabalhar
- Ele **quer entender** o código. Explique o que cada parte faz e por quê, passo a passo.
- Quando ele pedir "substitua para mim" ou "me dê o código para copiar", entregue o **evento/script inteiro pronto para colar**, com as linhas novas ou alteradas marcadas com `// <<< NOVO`. Mantenha as mudanças que ele fez por conta própria.
- Antes de reescrever um arquivo, **leia a versão atual dele**: ela pode ter mudanças dele.
- Avise sempre que algo **não foi testado dentro do GameMaker**.
- Arte: ele prefere receber **só os PNGs** (strips `nome_stripN.png`) e importar sozinho.

## Estrutura e convenções
- **Grade de tiles:** `TILE = 16`. Câmera 320×180 (`CAM_W`/`CAM_H`), interface 640×360 (`GUI_W`/`GUI_H`). Macros no `scr_config`.
- **Colisão** por posição exata de tile, não por máscaras:
  - `instancia_no_tile(obj, x, y)` acha uma instância naquele tile;
  - `posicao_bloqueada(x, y)` olha a borda da sala, a camada de tiles **`Colisao`**, os filhos de `obj_parede` e os `obj_npc`.
- **Enums** (`scr_config`) — **novos valores sempre no final** (no `SLOT`, antes do `TOTAL`):
  - `ESTADO { EXPLORAR, DIALOGO, COMBATE, MENU }`, guardado em `global.estado`. O herói só anda em `EXPLORAR`.
  - `DIR { BAIXO, ESQUERDA, DIREITA, CIMA }`. A ordem é a mesma dos frames dos sprites. O NPC vira para o jogador com `dir = 3 - jogador.dir`, porque os opostos somam 3. Saves guardam o número da direção.
  - `SLOT { CABECA, CORPO, ARMA, ESCUDO, ACESSORIO, TOTAL }`. `TOTAL` é a quantidade de slots, usada nos laços.
- **`global.bloqueio_input`:** quantos frames ignorar o controle. O `obj_player` decrementa.
- **`global.retorno = {sala, x, y, dir}`:** onde o herói aparece na próxima sala (lido no Create do `obj_player`).
- **Flags da história:** `flag(nome)`, `flag_set(nome, valor)`, guardadas em `global.flags`, que vai no save.
- **Inventário:** `inv_contar`, `inv_adicionar`, `inv_remover`. Os itens ficam em `global.itens` (`scr_dados_itens`).
- **Aviso na tela:** `aviso_mostrar(texto, cor)`.
- **Input remapeável:**
  - `input_check("acao")` e `input_pressed("acao")`;
  - macros `TECLA_OK`, `TECLA_VOLTAR`, `TECLA_CIMA`/`BAIXO`/`ESQ`/`DIR`, `TECLA_PAUSA`, `TECLA_MENU`;
  - **Esc é sempre "voltar"**;
  - controle Xbox/PS com `global.pad` e `global.pad_tipo`.
- **Mouse na interface:** `hover_em`, `clique_em`, `mouse_sobre`, `mouse_gui_x()`. Interface desenhada com `desenhar_caixa(x1, y1, x2, y2)`.
- **Origem dos sprites: sempre Middle Centre** (pedido do Pedro). O `x, y` dos objetos continua sendo o **canto superior esquerdo do tile** (colisão, portas e saves dependem disso). Para desenhar, use `desenhar_canto(spr, frame, x, y, escala)` (`scr_desenho`), que compensa a origem; `draw_sprite` direto sai deslocado meio sprite.
- **Sprites são opcionais** em inimigos, portas, retratos e peças novas: o código procura com `asset_get_index("spr_...")` e, se não existir, desenha um provisório. Personagem sem corpo próprio usa o da raça (`spr_corpo_<raça>`), que precisa existir.
- **Salas:** `rm_boot` (só o `obj_jogo`, persistente, **sempre começar por ela**), `rm_menu`, `rm_vila`, `rm_acampamento`, `rm_combate`, `rm_casa_vila` (interior da casa vermelha da vila), `rm_vila2` (segunda vila, "Campo-Claro", **nome provisório**).
  - **Caminho:** saída leste da `rm_vila` (tile 39,10) <-> entrada oeste da `rm_vila2` (tile 0,10), com `obj_porta` invisível. A passagem só abre depois de resolver o bandido (`flag_req` aceita várias flags, `"a|b|c"`, basta uma), porque dá para contornar o muro pelo mato. O leste da `rm_vila2` vai até a fazenda; depois dela está fechado (deslizamento), reservado para o futuro.
  - **Moradores da `rm_vila2`:** Rurik (vigia), Nilo (feirante, futura loja), Sálvia (herborista), Brasa (dá a pista da Kimi), Tobias e Zélia (fazendeiros), Melissa (farmacêutica, na `rm_farmacia`).
  - **Casa de outra cor:** `casa_tipo = "verde"` no Creation Code do telhado do canto usa `spr_casa_verde`; outra cor = `spr_casa_<cor>`.
  - **Placas:** `obj_placa_trilha` com `dialogo_id` no Creation Code.
  - Ainda sem uso no jogo: `Caverna`, `Room6` a `Room10`, `Room6_Savio`, `Room8_Savio`.
  - `rm_acampamento_Edit`: versão antiga do acampamento, guardada para mudanças visuais. O jogo usa a `rm_acampamento`.
  - Salas que escurecem à noite: `global.salas_externas` (`scr_ciclo_dia`).
  - Nomes bonitos das salas: `global.nomes_salas` (`scr_capitulos`).

## Sistemas (script / objeto principal)
| Sistema | Onde |
|---|---|
| Configurações gerais, macros, enums | `scr_config` |
| Utilidades (colisão, flags, inventário, mouse, caixas) | `scr_util` |
| Input remapeável + controle | `scr_input`, `scr_opcoes`, `scr_config_ui` (componente `ConfigUI` usado no menu e na pausa) |
| Raças, classes, itens, inimigos, diálogos (dados) | `scr_dados_racas`, `scr_dados_itens`, `scr_dados_inimigos`, `scr_dados_dialogos` |
| Personagem (struct `Personagem`, status, equipar) | `scr_personagem` |
| Desenho em camadas (corpo + equipamentos) | `scr_desenho` (`desenhar_personagem`, `quadro_dir`) |
| Novo jogo | `scr_novo_jogo` |
| Save/Load com **4 slots** | `scr_save` (`SAVE_SLOTS`, `global.slot_atual`, `save_info`, `save_mais_recente`) + `scr_slots_ui` (componente `SlotsUI("salvar"/"carregar")`) |
| Capítulos e tempo de jogo | `scr_capitulos` |
| Cursor medieval | `scr_cursor` |
| Reputação e emotes | `scr_reputacao` |
| Companheiros, aprovação, acampamento | `scr_companheiros`, `obj_camp` |
| Teclado virtual (nome no controle) | `scr_teclado_virtual` |
| Ciclo de dia/noite e luzes | `scr_ciclo_dia` |
| Sombras | `scr_sombras` + `obj_sombras` (criado pelo `obj_jogo` nas salas com herói) |
| **Portas** (um objeto para todos os tipos) | `scr_portas` + `obj_porta` (pai) + filhos `obj_porta_madeira` etc. + `obj_transicao` (persistente, fade) |
| **Baús e itens no chão** | `scr_tesouros` + `obj_bau` (filho de `obj_parede`) + `obj_item_chao` |
| **Missão da mina** (Dagna) | `scr_missao_mina` (flags da missão no topo) + `rm_masmorra`, `rm_masmorra2` + `obj_veio`, `obj_gatilho`, `obj_tocha` |
| **Forja** (melhorar equipamentos até +3) | `scr_melhorias` + `obj_melhoria` (tela) + `obj_npc_bram` na `rm_forja` |
| **Modo debug** (F1 ou Ctrl+D abre; F2…F11; Ctrl+clique teleporta). Antes de publicar: `DEBUG_ATIVO` = `false` | `scr_debug` (`DEBUG_ATIVO`, `global.debug`) + `obj_debug` (persistente, criado no fim do Create do `obj_jogo`) |
| Controlador | `obj_jogo` (persistente) |
| Jogador | `obj_player` (toda a movimentação está no Step) |
| Menus | `obj_menu_principal`, `obj_pausa` (abas Personagem/Mapa/História/Configurações/Sistema), `obj_menu` (equipamentos) |
| Diálogo e combate | `obj_dialogo`, `obj_combate`, `scr_tipos_golpe` (fraquezas), `scr_habilidades` (habilidades e Vigor) |

### Batalha (detalhes) — em construção, etapas 1 a 3 prontas
- **Decisão do grupo:** tela no estilo **Omori** (inimigos no centro, um retrato em cada canto) e regras no estilo **Persona**. **Sem** sistema de emoções.
- **Tipos de golpe** (`scr_tipos_golpe`): corte, perfuracao, impacto, fogo, gelo, luz. Cada raça e cada inimigo tem `fraquezas` e `resistencias`; a arma tem `tipo_golpe`; a habilidade tem `golpe` (`"arma"` = tipo da arma).
- **Habilidades** (`scr_habilidades`): todas em `global.habilidades`. Raça, classe e companheiro guardam só os ids; classe e companheiro usam `[id, nível]`. `_p.habilidades()` calcula pelo nível, então a lista não vai no save.
- **Vigor:** `_p.vigor` (vai no save) e `_p.vigor_max()`. Volta `VIGOR_POR_TURNO` por turno e tudo ao descansar ou subir de nível. Não existe mais recarga.
- **Efeitos:** `veneno`, `quebra` (defesa pela metade) e `provocando`, contados em turnos; zeram no começo da luta. Bolinha verde = envenenado.
- **Inimigo venenoso:** campo opcional `veneno: { chance, turnos }` em `scr_dados_inimigos` (a aranha usa). Quem se defende não é envenenado. `fio: true` desenha a teia até o topo da tela.
- **Inimigo caído:** mantém a imagem normal e mostra só o aviso "CAÍDO" (o Pedro não quer a imagem virada).
- **Fraqueza:** 1.5x de dano, o alvo fica `caido` e quem bateu ganha `turno_extra`. Quem se defende não cai; quem já caiu não dá outro turno extra; o caído levanta na própria vez. Vale para os dois lados.
- **Ataque em Conjunto:** quando um golpe do grupo derruba o último inimigo de pé e pelo menos 2 podem agir, o estado `"conjunto"` pergunta se atacam juntos. `conjunto_golpe()` soma a força de todos (`CONJUNTO_PODER`), ignora fraquezas e levanta quem sobrou. Recusar mantém o turno extra. Só o grupo usa. Som opcional: `snd_conjunto`.
- **Tremor da tela:** `tremor = 22` no `obj_combate` (hoje só no Ataque em Conjunto).
- **Fraquezas descobertas** ficam em flags `golpe_<inimigo>_<tipo>` (vão no save).
- **Retratos:** `spr_retrato_<companheiro>` ou, no herói, `spr_retrato_<raça>`. Sem sprite, usa o boneco ampliado.
- **Balanceamento:** fica para quando o jogo estiver mais pronto (decisão do Pedro).
- **Próximas etapas:** 4. vantagens de laço; 5. inimigos andando no mapa no lugar do sorteio no mato.

### Companheiros e troca de grupo
- `global.grupo` = quem viaja (herói primeiro, máximo `GRUPO_MAX` = 4); `global.reserva` = recrutados que esperam no acampamento (vai no save). `companheiro_buscar(id)` olha os dois; `companheiro_no_grupo(id)`, só quem viaja.
- **Troca:** fogueira do acampamento, "Trocar quem vai comigo". `troca_montar()` cria as opções a partir de `global.lista_companheiros`. Recrutar com o grupo cheio manda para a reserva. A reserva ganha XP e descansa junto.
- **Seguir o herói (estilo Omori):** quem está no grupo e tem `segue: true` em `global.companheiros` anda em fila atrás dele (`scr_seguidores`, `obj_seguidor`). Hoje só a Dagna. O herói chama `seguidores_andar()` a cada passo; `seguidores_atualizar()` refaz a fila (início da sala, fim de conversa). Não bloqueiam a passagem.
- **Bram não é mais companheiro** (pedido do Pedro): virou o ferreiro da `rm_forja`. O mago agora começa com a Mira. `companheiros_conferir()` tira do grupo, ao carregar um save, quem não está em `global.companheiros` e devolve o equipamento à mochila.
- **Kimi:** humana, assassina, ex-lutadora de coliseu; engraçada, estrategista, odeia ficar sozinha. Adaga `presa_violeta` (envenena). Só pelo debug (**Ctrl+K**) até a **segunda vila**, onde ela mora, existir. Ainda sem retrato.
- **Corpo próprio:** `spr_corpo_<companheiro>` tem prioridade sobre `spr_corpo_<raça>`. Existem para Lyra, Mira, Kimi, Dagna e Bram (que é só NPC); o NPC da vila usa o mesmo corpo com `comp = "<id>"` no Create.
- **Equipar não muda a aparência** (pedido do Pedro): só os status.

### Tela de saves (detalhes)
- **Estilo Hollow Knight** (pedido do Pedro): 4 faixas com o cenário do lugar salvo, "Apagar" ao lado e confirmação dentro da faixa. Mostra **% da história**; **sem** dinheiro e **sem** vida.
- `historia_progresso()` (`scr_capitulos`) = capítulos concluídos / total.
- **Sala nova:** acrescentar em `global.nomes_salas` e, se quiser um cenário próprio, em `cenario()` (`scr_slots_ui`). Sem isso, aparece um bosque.
- No menu principal, um slot vazio começa uma jornada nova já ligada a ele (`slot_novo`).

### Luz e sombras (detalhes)
- **Luz:** `ciclo_luz()` dá a cor do ambiente (tabela por hora) e `escuro` (0 a 1). `ciclo_desenhar()` multiplica o mapa por um "mapa de luz" (`global.sup_luz`). O acampamento usa o mesmo sistema, sempre de noite.
- **Lâmpada nova:** acrescentar em `luzes_lista()` (posição, raio, cor; `sombra: true` faz as coisas terem sombra).
- **Sombras:** `obj_sombras` (depth 45) chama o Draw de cada objeto de `global.sombra_objetos` e filhos, deitado por uma matriz. **Não desenhe sombra no Draw do objeto.** Objeto com mais de 1 tile de altura precisa do tamanho em `sombras_desenhar()`.

### Portas (detalhes)
- Cada instância é configurada no **Creation Code** com: `tipo`, `destino` (nome da sala), `destino_x`/`destino_y` (**em tiles**), `destino_dir`, `chave`, `gasta_chave`, `flag_req`, `msg_trancada`, `id_porta`.
- Tipos ficam em `global.tipos_porta`:
  - `madeira`, `ferro`, `grade`, `alcapao` — modo **"bater"**: a porta abre e o herói entra;
  - `masmorra` (48x40, a grade sobe em 4 quadros) — "bater"; `mina` (48x32) — "pisar". As duas ocupam 3 tiles de largura: precisam de parede dos dois lados;
  - `caverna`, `escada_desce`, `escada_sobe`, `tapete`, `invisivel` — modo **"pisar"**: é só andar em cima.
- **Desenho:** quem alinha é o `ox`/`oy` da tabela (contado do canto do tile) (portas altas `oy: -8`; caverna `-8, -16`).
- **Exemplo pronto:** a porta da casa vermelha (`rm_vila`, tile 21,5) leva a `rm_casa_vila`, e o tapete de lá volta para a vila.
- **Chaves:** `chave_ferro`, `chave_dourada`, `chave_masmorra` (`scr_dados_itens`, tipo `"chave"`). A `chave_ferro` está no baú da `rm_vila` (37,13) e abre o baú trancado da `rm_vila2`. Ainda não há porta trancada.
- **Trancas:** o herói chega um tile para dentro, nunca em cima da saída. Uma porta destrancada vira a flag `"porta_" + id_porta`.

### Baús e itens no chão (detalhes)
- Configurados no **Creation Code**: `itens` (array de ids), `ouro`; só no baú: `chave`, `gasta_chave`, `msg_trancada`.
- **Memória:** flags `"bau_" + id_bau` e `"item_" + id_item`. Sem id, usa sala e tile: mudar de lugar um que já foi aberto faz ele voltar cheio.
- **Baú:** "confirmar" de frente. **Item no chão:** só passar por cima. Os dois são tratados no Step do `obj_player`.
- **Onde estão:** baús em `rm_casa_vila` (10,3), `rm_vila` (5,1) e (37,13), `rm_vila2` (16,1) e (33,17, trancado).
- **Sprites:** `spr_bau` (3 frames) e `spr_itens_chao` (ouro, poção, erva, embrulho e um por `SLOT`). Sons opcionais: `snd_bau`, `snd_item`.

### Vilas (detalhes)
- **Chão** (`ts_vila`), uma camada por cima da outra: `Map` (grama e manchas de tom), `Estrada` (terra e horta), `Calcada` (pedra) e `Detalhes` (flores, cogumelos...). Lagos e muros ficam na `Colisao`, porque bloqueiam.
- **Bordas:** cada terreno tem 15 tiles de borda, um para cada combinação de cantos. A ordem está em `spr_tiles_vila`.
- **Casas:** `casa_tipo` = `verde`, `azul`, `palha`, `celeiro`, `farmacia` ou `forja` no Creation Code do telhado do canto; sem nada, vermelha. A janela e a porta ficam sempre no mesmo lugar do sprite 80x64 (a luz depende disso).
- **Coisas da rua** (filhas de `obj_movel`): `obj_banco_praca`, `obj_canteiro`, `obj_arbusto`, `obj_arbusto_flor`, `obj_rocha`, `obj_feno`, `obj_lenha`, `obj_carroca`, `obj_espantalho`.
- **Árvores** 32x40: o tipo depende da posição; ficam transparentes com o herói atrás. `obj_cerca` se vira sozinha conforme as vizinhas.
- `jogador_desprender()` tira o herói de um save antigo de cima de algo que passou a bloquear.

### Lojas e farmácia (detalhes)
- **`scr_loja` + `obj_loja`:** tela de compra que serve para qualquer loja. Loja nova = uma entrada em `global.lojas` e `loja_abrir("nome")` numa conversa. O preço é o campo `preco` do item; boa reputação dá 30% de desconto (`loja_preco`).
- **Farmácia:** porta na `rm_vila2` (16,5) -> `rm_farmacia`. A **Melissa** vende erva e poção. O guarda da `rm_vila` usa o mesmo preço.
- **Balcão:** com um `obj_balcao` entre o herói e o NPC, "confirmar" fala com quem está do outro lado.
- **Itens no chão:** saíram de todas as salas (pedido do Pedro): ou estão à venda, ou nos baús. O `obj_item_chao` continua no projeto, sem uso.
- Som opcional: `snd_compra`.

### Rotina dos moradores e fazenda (detalhes)
- **`scr_rotina`:** `global.rotinas` diz o que cada morador faz (`casa`, `periodos` com hora e `paradas`). Para um NPC andar: `rotina = "<nome>"` no Create e uma entrada lá. `parada(x, y, dir, segundos, faz)`; `lavoura(x1, y1, x2, y2, segundos, faz)` sorteia uma planta da área. `faz` = `""`, `"enxada"` ou `"regar"`.
- **Posição:** o `x, y` do NPC já é o tile de destino; `desl_x`/`desl_y` são só do desenho. Fora dos períodos ele entra em casa: `visible = false` e fora do mapa.
- **Quem anda:** Rurik, Nilo, Sálvia, Brasa, Tobias e Zélia (`rm_vila2`). Os da `rm_vila` ficam parados, porque todos têm função.
- **Mudou algo de lugar na sala?** Confira se as paradas continuam em tile livre. A grade de caminhos é montada no início da sala (`rotina_sala_comecar()`).
- **Fazenda** (leste da `rm_vila2`, agora 56x27): casa de palha, celeiro (`casa_tipo = "celeiro"`), quatro plantações, pomar ao sul. A estrada continua fechada depois dela, em (53,10).
- **Desenhos trocados** (pedido do Pedro, os antigos eram grandes demais): `obj_lenha` é um toco com machado e `obj_caixote` são sacos de grãos. Enfeite pequeno deve caber em 16x16.
- **Planta nova:** filho de `obj_plantacao` + sprite 16x24, sem código. Não bloqueia. `obj_terra_molhada` é a mancha de quem rega; `obj_galinha` é só enfeite.

### Acampamento na praia (detalhes)
- **Sala** 40x26: mata ao norte, areia, mar ao sul (`ts_praia`), píer em (29-30, 15-23). Sempre noite. Sai pela placa em (9,13).
- **Fogueira:** `CAMP_FOGO_X`/`CAMP_FOGO_Y` (`scr_companheiros`). Os lugares de cada um no `obj_camp` são contados a partir dela.
- **Mar:** tiles na `Colisao` (bloqueiam). Embaixo do píer a água fica na camada `Agua`, que não bloqueia. `obj_mar` só desenha o movimento (espuma, ondas, reflexo da lua).
- **Coisas da praia:** `obj_coqueiro`, `obj_barco`, `obj_rede`, `obj_tronco_praia`, `obj_rocha_mar`, `obj_panela`, `obj_lampiao` (tem luz).

### Interiores (detalhes)
- **Parede de frente:** 2 tiles (cima e baixo). Dos lados e embaixo aparece só o topo dela; em volta fica o jardim escurecido, em vez de preto (pedido do Pedro).
- **Móvel novo:** objeto filho de `obj_movel` + sprite, sem código. Coloque no tile de baixo, à esquerda; ele bloqueia sozinho a largura do sprite (`fundo = 2` para ocupar 2 tiles para cima, como a cama).
- **Enfeite novo** (não bloqueia): filho de `obj_enfeite`, no tile da parede de baixo. Tapete: igual ao `obj_tapete_grande`.
- **Sala nova dentro de casa:** acrescentar em `global.salas_casa` (`scr_ciclo_dia`) para ter a luz quente. Lareira, fornalha, velas (mesa, cômoda) e `obj_janela` já iluminam.

### Forja (detalhes)
- **Entrada:** porta da forja na `rm_vila` (5,5) -> `rm_forja`. O **Bram** é o ferreiro e abre a tela pela conversa. O Borin fica do lado de fora, em (4,6).
- **Versões:** `melhorias_criar()` (fim do `dados_itens`) cria `<item>_mais1` a `_mais3` em `global.itens` para armas, elmos, armaduras e escudos. Melhorar troca um id pelo outro, então nada muda no save. Item novo ganha as versões sozinho.
- **Ajustes** (`scr_melhorias`): `MELHORIA_MAX`, `melhoria_bonus()` (arma +2, armadura +1), `global.melhoria_precos` (15, 30, 50) e `global.melhoria_minerio` (0, 1, 2).
- **Armaduras** só abrem depois da missão da mina (`missao_mina_concluida`).
- Para comparar equipamentos, use `global.itens[$ id].id_base`, e não o id, porque ele muda com a melhoria.
- Som opcional: `snd_martelo`.

### Missão da mina e masmorra (detalhes)
- **Dagna:** esposa do Bram, convidada: está em `global.companheiros`, mas **não** em `lista_companheiros` (não aparece na troca do acampamento). Entra com `missao_mina_comecar()` e sai com `dagna_despedir()`. Com o grupo cheio, o último espera no acampamento e volta depois.
- **Despedida:** ao sair da mina com o minério, o gatilho em `rm_vila2` (22,2) abre `dagna_despedida`; `dagna_despedir()` tira ela do grupo e ela vai a pé até a forja. O minério é entregue ao Bram com ou sem ela por perto.
- **Viagem a pé** (`scr_viagem`): serve para qualquer personagem. Uma "perna" por sala; aparece andando na sala do herói e só conta os passos nas outras. Não vai no save.
- **Caminho:** `rm_vila2` (22,1) -> `rm_masmorra` -> portão (19,9, `chave_masmorra` no baú noroeste) -> `rm_masmorra2` (golem na passagem 10,9; veio grande em 10,3).
- **`obj_veio`:** dá `quantidade` de `minerio` e enche de novo no dia seguinte (a flag guarda o dia).
- **`obj_gatilho`:** conversa automática, uma vez só (`dialogo_id`, `com_quem`, `raio`).
- **Sala escura:** acrescentar em `global.salas_escuras` (`scr_ciclo_dia`); a luz vem de `obj_tocha` e da lanterna.
- **Tileset `ts_masmorra`:** 1-3 piso, 4 topo da parede, 5-6 parede de frente, 7 escuro, 8-23 rocha (desenho de 4x4 tiles que se repete), 24-38 sombra por cantos, 39-42 detalhes, 43-52 paredes (pares alto/baixo: lisa, musgo, rachada, coluna, buraco), 53 sombra no pé da parede, 54 em diante o topo com as bordas.
- **Parede da mina:** tem 2 tiles de altura (alto e baixo, os dois na `Colisao`). A camada `SombraParede` escurece o chão embaixo dela.
- **Fundo da mina** (em vez de preto): camadas `Fundo`, `FundoDetalhes` e `FundoSombra`, embaixo do `Piso`. `obj_cristal` enfeita a rocha e tem luz própria.

### Interface (detalhes)
- **Peças em `scr_ui`**; toda tela usa elas (não desenhar caixa, barra ou ">" à mão): `ui_moldura(UI.x, ...)`, `ui_painel`, `ui_barra`, `ui_selecao`, `ui_cursor`, `ui_seta`, `ui_icone(ICONE.x, ...)`, `ui_secao`, `ui_ornamento`, `ui_faixa`, `ui_escurecer`, `ui_pedestal`.
- `desenhar_caixa` continua valendo: altura menor que 46 vira placa; o resto, painel.
- **Molduras** (`spr_ui_painel`, 48x48 cada, lado a lado): PAINEL, PLACA (escolhido), BOTAO (não escolhido), QUADRO (fundo para retrato), BRILHO (destaque), FILETE (só a borda).
- **Ícone novo:** acrescentar no fim do `spr_ui_icones` (16x16 cada, lado a lado) e no fim do enum `ICONE`.
- **Desenho dos itens:** `item_desenhar(id, x, y, escala)` (`scr_tesouros`) usa o `spr_ui_itens` (24x24 cada, lado a lado). Item novo: desenho no fim da tira, **antes do embrulho** (o último), e o id na mesma posição em `item_quadro()`. Sem isso, aparece o embrulho. Os `spr_eq_*` são só para vestir NPCs.
- **Itens no chão:** `spr_itens_chao` (16x16): ouro, poção, erva, embrulho e um por `SLOT`. `aviso_mostrar(texto, cor, id_do_item)` mostra o item no aviso.
- **Balão de fala** (pergaminho): `ui_balao`, `ui_fita` e `fala_cor` no fim do `scr_ui`. Narrador e placas usam o rolo, sem rabicho. Companheiro novo: acrescentar a cor dele em `fala_cor()`; os outros NPCs ganham uma cor pelo nome. Cabem **4 linhas** por fala; com mais que isso a letra diminui. Texto no papel usa `BALAO_TINTA`.
- **Menu principal:** cenário em `spr_fundo_menu` (320x180, desenhado em dobro); as posições das janelas do castelo estão no Draw GUI.

### Mapa da pausa (detalhes)
- **`scr_mapa`:** `mapa_preparar()` pinta a sala numa surface uma vez, ao abrir a aba; `mapa_desenhar()` põe por cima pessoas, perigos, saídas e o herói. Sala nova aparece sozinha.
- **Chão:** `mapa_chao()` lê as camadas de tiles (`Colisao`, `Calcada`, `Estrada`, `Areia`, `Pier`, `Piso`) e o `obj_mato`. Dentro de casa usa o próprio desenho dos móveis.
- **Objeto novo no mapa:** uma linha em `mapa_carimbo_de()`; o desenho vai no fim do `spr_mapa_carimbos` (24x24 cada) e do enum `CARIMBO`. Casa de outra cor: no fim do `spr_mapa_casas` (48x40) e da lista em `mapa_preparar()`.

## Arte (pixel art)
- O Pedro importou o **pacote v2 "estilo moderno"**:
  - contorno colorido, sombras puxadas para azul e luzes para amarelo;
  - corpos e equipamentos com **16 frames** (4 por direção, na ordem baixo, esquerda, direita, cima);
  - `quadro_dir(spr, dir, anim)` calcula o frame e funciona com sprites de 8 ou 16 frames;
  - `anim += 0.25` por frame andando (2 desenhos por tile).
- **Personagens 16x24** (escolha do Pedro): cabeça grande, olhos de 2 px, contorno contínuo, roupa em camadas. O `x, y` continua sendo o tile dos pés; o desenho sobra 8 px para cima (`desenhar_camada`). Nos quadros 1 e 3 o corpo sobe 1 px. Inimigos ainda são 16x16.
- **Aparência do herói** (`scr_aparencia`): `desenhar_heroi` monta as peças das folhas `spr_visual_*` (roupas, cabelos, barbas, marcas, chapeus, acessorios, racas): uma linha por peça, 16 quadros de 16x24 em células de 18x26 (1 px vazio em volta). As peças são cinza e recebem a cor no desenho. **Peça nova:** linha no fim da folha + id no fim da lista em `global.visual` + nome em `visual_opcoes()` (tela, sorteio e prévia usam essa tabela). **Opção nova:** campo no `Personagem`, em `global.visual_campos` (save) e em `visual_opcoes()`. Padrões: `penteado`, `barba`, `baixo`, `cor_olhos` em `scr_dados_racas`; `roupa` e `cor_roupa` nas classes.
- **NPC novo:** `spr_corpo_<nome>` + `comp = "<nome>"` no Create. Os `spr_eq_*` (16x16) não são mais usados.
- **Desempenho:** no Draw de objeto que se repete muito, comece com `if (!perto_da_tela()) exit;` e guarde contas de vizinhos (veja `telhado_canto()`): `instancia_no_tile` percorre todas as instâncias.
- **Retratos sem sprite** mostram o busto: `desenhar_personagem(..., 16)`.
- **Sprites das portas:** `spr_porta_*`, `spr_cadeado`, `spr_chaves`, `spr_piso_madeira`, `spr_piso_pedra`, `spr_parede_interior` (todos importados).
- **Pasta `Tilesets`** (Asset Browser): os tilesets (`Acampamento`, `ts_interior`, `ts_masmorra`, `ts_praia`, `ts_vila`); as imagens deles ficam em `Tilesets/Imagens`. Tileset novo vai para lá.
- **Tileset de interiores:** `ts_interior` (8 por linha). O **tile 0 de um tileset nunca é desenhado**, por isso o primeiro fica vazio: 1, 2, 7 piso de madeira; 3, 4, 8 piso de pedra; 9-12 piso com a sombra da parede; 13-16 jardim; 17-18 moita; 19-20 caminho; depois as paredes da casa e as da forja (cima, baixo, cantos, topo e vão da porta).

## Mudanças que o Pedro fez por conta própria
- Movimento com **diagonal**, na mesma velocidade de andar reto (`vel_passo` no `obj_player`) (foi sugerido `#macro PERMITIR_DIAGONAL` e um código que não corta quina; **não foram aplicados**).
- **Partículas de poeira** nos passos (`global.particulas`, `global.pt_poeira`).
- Correção de aviso: `_sx` duplicado no Draw GUI da pausa (agulha da bússola renomeada para `_agx`/`_agy`).

## Pendências e ideias combinadas
- **Próximos passos sugeridos, nesta ordem:**
  1. **loja do Nilo** (a tela já existe: `scr_loja`; falta só a lista dele e a conversa);
  2. diário de missões (aba na pausa, usando flags);
  3. interiores (casas da `rm_vila2`, porão); `rm_casa_vila` serve de modelo;
  4. rotina dos NPCs pelo dia/noite (**pronta** na `rm_vila2`: `scr_rotina`);
  5. som no texto do diálogo (o letra por letra já existe);
  6. tremer a tela no combate (piscar e números de dano já existem);
  7. sons e música (as portas já procuram `snd_porta`, `snd_grade`, `snd_porta_trancada`, `snd_destrancar`).
- **Ação "correr" no input remapeável:** ainda não existe correr no jogo.
- **Ao adicionar um valor novo em `SLOT`:** saves antigos têm arrays `equipado` menores, então é preciso checar o tamanho ao carregar.

## Git (projeto em grupo: Pedro, Savio e Arthur)
- **`master`** é a branch padrão e a de trabalho. `reserva` é backup: não trabalhar nela. `main` é antiga e não tem o jogo completo.
- **Pull antes de abrir o GameMaker** e antes do push. Feche o GameMaker para trocar de branch ou dar pull.
- Conflitos costumam aparecer no `RPG_Medieval.yyp` e no `RPG_Medieval.resource_order`: mantenha os recursos dos dois lados.
- **Nunca faça commit com `<<<<<<<` nos arquivos**: o projeto não abre.
