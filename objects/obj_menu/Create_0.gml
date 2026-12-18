/// obj_menu — Create  (menu de equipamentos, abre com I ou Tab)
global.estado = ESTADO.MENU;

espera    = 2;
membro    = 0;        // qual personagem do grupo está aberto
slot_sel  = 0;
modo      = "slots";  // "slots" = escolhendo o slot | "lista" = escolhendo o item
lista     = [];
lista_sel = 0;

nomes_slot = ["Cabeça", "Corpo", "Arma", "Escudo", "Acessório"];
stats      = ["vida_max", "ataque", "defesa", "magia", "agilidade"];
nomes_stat = ["Vida", "Ataque", "Defesa", "Magia", "Agilidade"];

abrir_lista = function() {
    lista = inv_equipaveis(slot_sel);
    array_insert(lista, 0, "");   // "" = remover o item do slot
    lista_sel = 0;
    modo = "lista";
};

fechar = function() {
    instance_destroy();
    global.estado = ESTADO.EXPLORAR;
    global.bloqueio_input = 5;
};
