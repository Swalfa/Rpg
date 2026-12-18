# RPG Medieval: projeto GameMaker

## Como abrir
1. Descompacte o .zip.
2. Dê dois cliques em **RPG_Medieval.yyp** (ou, no GameMaker: *Open* → escolha o `.yyp`).
3. Aperte **F5** para rodar.

Feito no formato do **GameMaker 2024.11**. Versões mais novas convertem o projeto sozinhas quando você abre.

## O que já vem pronto
- **rm_boot**: carrega tudo (obj_jogo) e vai para o menu.
- **rm_menu**: menu principal.
  - **Jogar**: criação de personagem (nome, raça, classe, cor do cabelo, tom de pele, com prévia e status), depois a escolha de dificuldade (Fácil, Normal ou Difícil).
  - **Configurações** em abas:
    - **Controles**: remapeia as 7 ações, cada uma com tecla principal e alternativa.
    - **Áudio**: volume geral, música e efeitos.
    - **Gráficos**: tela cheia, tamanho da janela, VSync, brilho e números de dano.
    - **Jogo**: velocidade do texto e frequência de lutas.
    - Tudo fica salvo em `config.ini`.
  - **Continuar** (aparece quando existe um jogo salvo), **Créditos** e **Sair**.
- **Menu de pausa** (Esc ou P durante a exploração), com 5 abas:
  - **Personagem**: grupo, status, XP, vida e equipamentos.
  - **Mapa**: um mapa de papel aberto em cima de uma mesa de madeira, com bússola no canto superior esquerdo e selo de cera. Mostra você, as pessoas e os perigos; passe o mouse em cima para ver os nomes.
  - **História**: capítulos e objetivo atual.
  - **Configurações**: as mesmas do menu principal.
  - **Sistema**: continuar, salvar o jogo, sair para o menu principal (pergunta antes se você quer salvar).
- **Cursor medieval**: por padrão é uma seta dourada simples; em Configurações > Gráficos > Cursor dá para trocar pela espada (`scr_cursor`). O cursor brilha quando está em cima de algo clicável e some sozinha quando fica parada durante a exploração.
- **Combate com mouse**:
  - Clique nos comandos (Atacar, Habilidade...).
  - Clique direto num inimigo para atacar ele.
  - Clique no alvo (no boneco ou na linha de vida do aliado).
  - Clique para passar as mensagens.
  - Botão direito volta.
  - Passando o mouse em cima de alguém, aparece a vida dele.
- **Mouse** funciona em todos os menus e nos diálogos (passe por cima de uma resposta e clique; clicar no balão avança o texto): clique nas abas (ou use a rodinha em cima delas), nas opções e nas setas < > para mudar os valores. O botão direito volta.
- O jogo fica salvo em `save1.json` e as configurações em `config.ini`, na pasta de dados do jogo.
- **rm_vila**: mapa de teste com árvores, casas, estrada, mato alto (lutas aleatórias), Borin o ferreiro, o guarda, o bandido bloqueando a estrada leste, um bando de lobos e um esqueleto.
- **rm_acampamento**: o acampamento do grupo (veja abaixo).
- **rm_combate**: tela de combate por turnos.

## Acampamento e companheiros (estilo Baldur's Gate)
- Abra a pausa → aba **Sistema** → **Ir ao acampamento**. Para voltar, use a trilha ao sul ou a pausa ("Voltar à aventura"). Você volta exatamente de onde saiu.
- **Primeira visita**: uma cena de introdução com narração e uma conversa com seu primeiro companheiro.
- **Fogueira**: descansar recupera toda a vida do grupo.
- **Companheiros**: Lyra (elfa), Bram (anão) e Mira (halfling). Você começa com Lyra ou Bram (depende da classe); os outros estão na vila e podem ser recrutados (grupo de até 4).
- **Aprovação e laços**: cada companheiro tem gostos próprios e reage às suas escolhas ("Lyra aprova", "Bram desaprova muito").
  - Níveis: Hostil, Desconfiado, Neutro, Amigo, Próximo e Laço profundo.
  - Conversas de laço abrem com a amizade: **[Laço]** a partir de 20 de aprovação e **[Laço profundo]** a partir de 45. Elas dão bônus permanentes de status.
  - "Como você está?" pode ser perguntado uma vez por visita, e a resposta comenta o que você fez na história.
- Escreva novos companheiros em `scr_companheiros` e as conversas deles em `scr_dados_dialogos` (árvores `camp_*`).

## Ciclo de dia e noite
- Amanhecer (5h–7h), dia (7h–17h), entardecer (17h–19h30) e noite. A luz do mapa muda aos poucos, e à noite o herói anda com uma lanterna.
- O relógio fica no canto superior direito enquanto você explora. Na pausa aparece o dia e a hora.
- O tempo só passa explorando. Por padrão um dia dura 12 minutos, e a velocidade muda em Configurações > Jogo > Passagem do dia (pode até parar o tempo).
- O céu das batalhas combina com a hora. Descansar na fogueira do acampamento leva até a manhã seguinte.
- Para ter dia/noite em um mapa novo, adicione o nome da sala em `global.salas_externas` (`scr_ciclo_dia`).

## Reputação na vila
- Escolhas de diálogo têm um valor de reputação: positivo, neutro ou negativo.
- Ao escolher, aparece um **emote em cima do seu personagem**: coração (positiva), reticências (neutra) ou símbolo de raiva (negativa).
- Níveis: Odiado, Malvisto, Desconhecido, Respeitado e Herói da vila. Você vê o seu na pausa, aba História.
- Os NPCs reagem:
  - Borin e o guarda cumprimentam diferente conforme a reputação.
  - O guarda dá desconto se você for respeitado e se recusa a vender se você for malvisto.
  - Borin cobra pela espada se você for malvisto e dá poções de presente se você for respeitado.
- O bandido tem 3 saídas: lutar (positiva), pagar (neutra) ou fazer um acordo com ele (negativa).
- Para criar uma escolha com reputação, coloque numa opção de diálogo: `reputacao: 10` (ou `0`, ou `-10`) e, se quiser, `aprovacao: { lyra: 5, bram: -3 }`.

## Controle (Xbox / PlayStation)
- Funciona automaticamente quando um controle está conectado.
- Botões:
  - **A / Cruz**: confirmar e conversar
  - **B / Círculo**: voltar
  - **Y / Triângulo**: equipamento
  - **Start / Options**: pausa
  - **D-pad ou analógico esquerdo**: andar e navegar
- As dicas na tela trocam sozinhas para os botões do controle que você estiver usando.
- **Remapear botões**: Configurações > aba **Controle** (separada da aba **Teclado**). Escolha a ação, aperte confirmar e depois o botão novo. Se o botão já era de outra ação, os dois trocam. O analógico esquerdo sempre anda.
- **Teclado virtual**: na criação de personagem, se você estiver no controle, escolher "Nome" abre um teclado na tela.
  - Botão de confirmar: digita a letra.
  - Botão de voltar: apaga.
  - Botão de equipamento: alterna maiúsculas e minúsculas.
  - Start/Options: confirma o nome.
  - Também funciona clicando com o mouse.
- O cursor do mouse some enquanto você joga no controle.
- Fonte com acentos já incluída (DejaVuSans-Bold.ttf, em *Included Files*).

## Controles padrão
Teclas padrão (dá para trocar todas em Configurações > Controles):
- Setas ou WASD: andar
- Z ou Enter: confirmar e conversar
- **Esc: volta/fecha em qualquer menu, aba ou diálogo** (sempre funciona, mesmo se você remapear o "voltar"). X e Backspace também voltam.
- I ou Tab: menu de equipamento
- Esc ou P: abre a pausa. Dentro dela, Esc volta um nível (conteúdo → abas → jogo) e P fecha direto.
- No menu de equipamento, Esquerda/Direita trocam de personagem.

No código, use sempre `input_check("acao")` / `input_pressed("acao")` (ou `TECLA_OK`, `TECLA_VOLTAR`...), nunca uma tecla fixa. Assim o remapeamento vale para o jogo inteiro.

## Onde mexer
| Quero... | Arquivo |
|---|---|
| Criar/editar raças | `scr_dados_racas` |
| Criar/editar itens | `scr_dados_itens` |
| Criar/editar inimigos | `scr_dados_inimigos` |
| Escrever diálogos | `scr_dados_dialogos` |
| Classes, dificuldades, grupo e mochila inicial | `scr_novo_jogo` |
| Capítulos da história e nomes dos mapas | `scr_capitulos` |
| O que vai no arquivo de save | `scr_save` |
| Ações de controle e teclas padrão | `scr_input` |
| Tocar música e efeitos (respeitando os volumes) | `tocar_musica(snd)` e `tocar_efeito(snd)` em `scr_opcoes` |
| Velocidade, chance de luta, resolução | `scr_config` |
| Nome do jogo, subtítulo, versão | `scr_opcoes` (NOME_JOGO, SUBTITULO_JOGO, VERSAO_JOGO) |
| Texto dos créditos | `obj_menu_principal` → Create (lista `creditos`) |
| Opções do menu de configuração | `obj_menu_principal` → Create (lista `itens_config`) |

**Novo NPC:** clique com o botão direito em `obj_npc_borin` → *Duplicate*, mude as variáveis no Create (nome, raça, dialogo_id, equipamentos) e coloque-o na sala. O Parent dele precisa continuar sendo `obj_npc`.

**Novo inimigo no mapa:** duplique `obj_inimigo_lobos` e mude o `grupo` (ex.: `"goblin, goblin, lobo"`).

**Paredes e obstáculos:** qualquer objeto filho de `obj_parede` bloqueia a passagem. Se preferir usar tiles, crie uma camada de tiles chamada **Colisao** (para bloquear) ou **Encontros** (para lutas no mato). O código já reconhece as duas.

**Novo mapa:** crie uma sala nova e coloque o `obj_player` nela. Para ligar os mapas, crie um filho de `obj_porta` com `destino`, `destino_x` e `destino_y` (em tiles) no Create.

## Arte
Tudo é desenhado por código até você colocar sprites. Crie sprites 16x16 com origem no topo esquerdo e 8 frames (0-1 baixo, 2-3 esquerda, 4-5 direita, 6-7 cima), usando estes nomes:
- `spr_corpo_humano`, `spr_corpo_elfo`, `spr_corpo_anao`, `spr_corpo_orc`, `spr_corpo_tiefling`, `spr_corpo_halfling`
- o nome que está no campo `sprite` de cada item (ex.: `spr_eq_espada_ferro`). Esses sprites são camadas transparentes por cima do corpo.
- `spr_inimigo_lobo`, `spr_inimigo_goblin`...

O jogo usa o sprite automaticamente assim que ele existir.
