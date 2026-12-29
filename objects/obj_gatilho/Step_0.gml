/// obj_gatilho — Step
if (global.estado != ESTADO.EXPLORAR || global.bloqueio_input > 0) exit;
if (!instance_exists(obj_player) || instance_exists(obj_transicao) || obj_player.movendo) exit;
if (dialogo_id == "" || flag("visto_" + dialogo_id)) { instance_destroy(); exit; }
if (com_quem != "" && companheiro_no_grupo(com_quem) == undefined) exit;
if (flag_req != "" && !flag_alguma(flag_req)) exit;   // <<< NOVO
if (point_distance(x, y, obj_player.x, obj_player.y) > raio * TILE) exit;

flag_set("visto_" + dialogo_id);
dialogo_iniciar(dialogo_id);
instance_destroy();
