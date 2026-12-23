# RPG Medieval (GameMaker) — contexto para o Claude Code

> Este arquivo resume tudo o que já foi feito neste projeto em conversas anteriores no Claude (chat).
> **O código desta pasta é a fonte da verdade.** O Victor integra as mudanças à mão e às vezes muda coisas por conta própria. Se algo aqui discordar do código, confie no código e avise.

## Sobre o projeto e o Victor
- **Quem é:** Victor, estudante de Engenharia da Computação. Está aprendendo GameMaker com este jogo.
- **Idioma:** responda **sempre em português (Brasil)**. Todo o código usa nomes em português (variáveis, funções, comentários).
- **O jogo:** RPG medieval top-down. A exploração lembra Zelda/Pokémon antigos e a inspiração é Baldur's Gate 3, mas **sem rolagem de dados na tela**. Tem raças, combate por turnos, equipamentos que mudam visual e status, diálogos com retrato e opções, companheiros com aprovação, reputação, acampamento e ciclo de dia/noite.
- **Versão:** GameMaker 2024.x, GML moderno (structs, métodos, `??`, `[$ ]`).

### Como o Victor gosta de trabalhar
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
- **Sprites são opcionais:** o código procura com `asset_get_index("spr_...")` e, se não existir, desenha um provisório. Assim o jogo roda sem arte.
- **Salas:** `rm_boot` (só o `obj_jogo`, persistente, **sempre começar por ela**), `rm_menu`, `rm_vila`, `rm_acampamento`, `rm_combate`.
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
| Ciclo de dia/noite | `scr_ciclo_dia` |
| **Portas** (um objeto para todos os tipos) | `scr_portas` + `obj_porta` (pai) + filhos `obj_porta_madeira` etc. + `obj_transicao` (persistente, fade) |
| **Modo debug** (F1…F11, Ctrl+clique teleporta) | `scr_debug` (`DEBUG_ATIVO`, `global.debug`) + `obj_debug` (persistente, criado no fim do Create do `obj_jogo`) |
| Controlador | `obj_jogo` (persistente) |
| Jogador | `obj_player` (Step: controles → parado → andando; funções `tentar_passo` e `chegou_no_tile` no Create) |
| Menus | `obj_menu_principal`, `obj_pausa` (abas Personagem/Mapa/História/Configurações/Sistema), `obj_menu` (equipamentos) |
| Diálogo e combate | `obj_dialogo`, `obj_combate` |

### Portas (detalhes)
- Cada instância é configurada no **Creation Code** com: `tipo`, `destino` (nome da sala), `destino_x`/`destino_y` (**em tiles**), `destino_dir`, `chave`, `gasta_chave`, `flag_req`, `msg_trancada`, `id_porta`.
- Tipos ficam em `global.tipos_porta`:
  - `madeira`, `ferro`, `grade`, `alcapao` — modo **"bater"**: a porta abre e o herói entra;
  - `caverna`, `escada_desce`, `escada_sobe`, `tapete`, `invisivel` — modo **"pisar"**: é só andar em cima.
- **Desenho:** o desenho é alinhado pela origem do sprite (portas altas com origem 0,8; caverna 8,16), e os `ox`/`oy` da tabela ficam em 0.
- **Trancas:** o herói chega um tile para dentro, nunca em cima da saída. Uma porta destrancada vira a flag `"porta_" + id_porta`.

## Arte (pixel art)
- O Victor importou o **pacote v2 "estilo moderno"**:
  - contorno colorido, sombras puxadas para azul e luzes para amarelo;
  - corpos e equipamentos com **16 frames** (4 por direção, na ordem baixo, esquerda, direita, cima);
  - `quadro_dir(spr, dir, anim)` calcula o frame e funciona com sprites de 8 ou 16 frames;
  - `anim += 0.25` por frame andando.
- **Sprites das portas:** `spr_porta_*`, `spr_cadeado`, `spr_chaves`, `spr_piso_madeira`, `spr_piso_pedra`, `spr_parede_interior`.

## Mudanças que o Victor fez por conta própria
- Movimento com **diagonal** (no lugar foi sugerido `#macro PERMITIR_DIAGONAL` e o código que não corta quina).
- **Partículas de poeira** nos passos (`global.particulas`, `global.pt_poeira`).
- Correção de aviso: `_sx` duplicado no Draw GUI da pausa (agulha da bússola renomeada para `_agx`/`_agy`).

## Pendências e ideias combinadas
- **Confirmar se o modo debug abre com F1.** Pode ser a tecla Fn do notebook, ou o `obj_debug` não estar sendo criado. Foi sugerido também abrir com **Ctrl+D**.
- **Próximos passos sugeridos, nesta ordem:**
  1. baús e itens no chão (com memória, como as portas);
  2. **loja** (o ouro ainda não tem onde ser gasto);
  3. diário de missões (aba na pausa, usando flags);
  4. interiores (casa do Borin, forja, porão);
  5. rotina dos NPCs pelo dia/noite;
  6. texto de diálogo letra por letra com som;
  7. impacto no combate (piscar, tremer a tela, números de dano);
  8. sons e música (as portas já procuram `snd_porta`, `snd_grade`, `snd_porta_trancada`, `snd_destrancar`).
- **Ação "correr" no input remapeável:** hoje o correr usa Shift fixo.
- **Ao adicionar um valor novo em `SLOT`:** saves antigos têm arrays `equipado` menores, então é preciso checar o tamanho ao carregar.
