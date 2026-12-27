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
dados_tipos_golpe();   // <<< NOVO
dados_habilidades();   // <<< NOVO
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
global.encontros_padrao = [ ["lobo"], ["goblin", "goblin"], ["lobo", "goblin"], ["esqueleto"], ["aranha"] ];   // <<< NOVO: aranha

// Um jogo padrão já preparado (o menu "Jogar" cria o de verdade).
// Assim dá para testar a rm_vila direto, sem passar pelo menu.
novo_jogo("Herói", "humano", "guerreiro", undefined, 0, 1);

// ---------- JANELA E CÂMERA ----------
config_aplicar();   // volume, tela cheia e tamanho da janela
display_set_gui_size(GUI_W, GUI_H);
camera = camera_create_view(0, 0, CAM_W, CAM_H, 0, noone, -1, -1, CAM_W / 2, CAM_H / 2);

room_goto_next();   // próxima sala = rm_menu (menu principal)

// Partículas: poeira dos passos
global.particulas = part_system_create();
part_system_depth(global.particulas, 40);        // acima do chão, abaixo dos personagens
global.pt_poeira = part_type_create();
part_type_shape(global.pt_poeira, pt_shape_pixel);
part_type_size(global.pt_poeira, 1, 2, -0.02, 0);
part_type_color2(global.pt_poeira, make_color_rgb(200, 180, 140), make_color_rgb(150, 130, 100));
part_type_alpha2(global.pt_poeira, 0.8, 0);
part_type_speed(global.pt_poeira, 0.1, 0.4, -0.01, 0);
part_type_direction(global.pt_poeira, 60, 120, 0, 0);
part_type_life(global.pt_poeira, 15, 25);

// Modo debug (F1 ou Ctrl+D). Desligue em scr_debug -> DEBUG_ATIVO   // <<< NOVO
instance_create_depth(0, 0, -9000, obj_debug);                     // <<< NOVO
