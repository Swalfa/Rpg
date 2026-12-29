/// obj_npc_dagna — Create (filho de obj_npc)
// Esposa do Bram. Fica na forja (rm_forja), menos quando está com o grupo na missão da mina.
nome          = "Dagna";
raca          = "anao";
dialogo_id    = "dagna";
comp          = "dagna";            // usa o corpo próprio dela (spr_corpo_dagna)
direcao       = DIR.BAIXO;
sumir_se_flag = "dagna_no_grupo";
retrato = "spr_retrato_dagna";
event_inherited();
if (global.viagem != undefined) instance_destroy();   // <<< NOVO: ainda está voltando da mina a pé
