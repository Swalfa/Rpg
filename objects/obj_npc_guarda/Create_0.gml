/// obj_npc_guarda — Create (filho de obj_npc)
nome         = "Guarda";
raca         = "humano";
dialogo_id   = "guarda";
direcao      = DIR.BAIXO;
retrato = "spr_retrato_guarda";
comp    = "guarda";     // <<< NOVO: corpo próprio (spr_corpo_guarda); não é companheiro
event_inherited();
