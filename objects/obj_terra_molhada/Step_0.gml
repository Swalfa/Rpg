/// obj_terra_molhada — Step
if (global.estado != ESTADO.EXPLORAR) exit;
vida--;
if (vida <= 0) instance_destroy();
