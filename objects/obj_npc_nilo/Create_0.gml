/// obj_npc_nilo — Create (filho de obj_npc)
// Feirante (a loja vai ser com ele). Mora na segunda vila (rm_vila2).
nome         = "Nilo";
raca         = "halfling";
dialogo_id   = "nilo";
direcao      = DIR.BAIXO;
retrato = "spr_retrato_nilo";
rotina  = "nilo";     // <<< NOVO: anda pela vila durante o dia (scr_rotina)
comp    = "nilo";     // <<< NOVO: corpo próprio (spr_corpo_nilo); não é companheiro
event_inherited();
