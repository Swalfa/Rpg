/// obj_debug — Create  (persistente, criado no fim do Create do obj_jogo)
if (!DEBUG_ATIVO) { instance_destroy(); exit; }
depth = -9000;    // por cima do mapa e dos menus, embaixo do fade das portas

// Salas do F10: [sala, tile x, tile y]
salas = [["rm_vila", 3, 9], ["rm_vila2", 1, 10], ["rm_casa_vila", 9, 7], ["rm_forja", 9, 7], ["rm_farmacia", 9, 7], ["rm_masmorra", 19, 21], ["rm_masmorra2", 10, 14], ["rm_acampamento", 11, 14]];
