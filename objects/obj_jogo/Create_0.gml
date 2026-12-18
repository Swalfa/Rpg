/// obj_jogo — Create
// Objeto controlador persistente. Fica sozinho na primeira sala (rm_boot).
randomize();
config_carregar();   // configurações e teclas salvas (config.ini)

// Fonte com acentos (DejaVuSans-Bold.ttf está em Included Files)
global.fonte = file_exists("DejaVuSans-Bold.ttf") ? font_add("DejaVuSans-Bold.ttf", 10, false, false, 32, 255) : -1;
global.fonte_titulo = file_exists("DejaVuSerif-Bold.ttf") ? font_add("DejaVuSerif-Bold.ttf", 30, false, false, 32, 255) : -1;

dados_racas();
dados_itens();
dados_inimigos();
dados_dialogos();

dados_classes();
dados_dificuldades();
dados_capitulos();
dados_companheiros();
emotes_iniciar();

// Mouse (cursor medieval) e aviso de capítulo
cursor_iniciar();
global.mouse_moveu = false;
mouse_ult_x = 0;
mouse_ult_y = 0;
aviso       = "";     // texto do banner "Novo capítulo"
aviso_t     = 0;

// Grupos de inimigos sorteados ao andar no mato
global.encontros_padrao = [ ["lobo"], ["goblin", "goblin"], ["lobo", "goblin"], ["esqueleto"] ];

// Um jogo padrão já preparado (o menu "Jogar" cria o de verdade).
// Assim dá para testar a rm_vila direto, sem passar pelo menu.
novo_jogo("Herói", "humano", "guerreiro", undefined, 0, 1);

// ---------- JANELA E CÂMERA ----------
config_aplicar();   // volume, tela cheia e tamanho da janela
display_set_gui_size(GUI_W, GUI_H);
camera = camera_create_view(0, 0, CAM_W, CAM_H, 0, noone, -1, -1, CAM_W / 2, CAM_H / 2);

room_goto_next();   // próxima sala = rm_menu (menu principal)
