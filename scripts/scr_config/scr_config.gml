// =====================================================================
//  scr_config  —  constantes, enums e atalhos de teclado
// =====================================================================

#macro TILE            16      // tamanho do tile em pixels
#macro VEL_MOVE        2       // pixels por frame ao andar (precisa dividir TILE)
#macro CAM_W           320     // resolução interna da câmera
#macro CAM_H           180
#macro GUI_W           640     // resolução da interface (diálogos, menus, combate)
#macro GUI_H           360
#macro CHANCE_ENCONTRO 0.08    // chance de luta a cada passo no mato (camada "Encontros")

// Atalhos para as ações remapeáveis (veja scr_input)
#macro TECLA_OK     input_pressed("confirmar")
#macro TECLA_VOLTAR (input_pressed("voltar") || keyboard_check_pressed(vk_escape))   // Esc SEMPRE volta/fecha
#macro TECLA_CIMA   input_pressed("cima")
#macro TECLA_BAIXO  input_pressed("baixo")
#macro TECLA_ESQ    input_pressed("esquerda")
#macro TECLA_DIR    input_pressed("direita")
#macro TECLA_MENU   input_pressed("menu")
#macro TECLA_PAUSA  input_pressed("pausa")

enum ESTADO { EXPLORAR, DIALOGO, COMBATE, MENU }

// Ordem das direções = ordem dos frames nos sprites (2 frames cada)
enum DIR { BAIXO, ESQUERDA, DIREITA, CIMA }

enum SLOT { CABECA, CORPO, ARMA, ESCUDO, ACESSORIO, TOTAL }
