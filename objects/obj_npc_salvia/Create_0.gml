/// obj_npc_salvia — Create (filho de obj_npc)
// Herborista, cuida do jardim. Mora na segunda vila (rm_vila2).
nome         = "Sálvia";
raca         = "elfo";
dialogo_id   = "salvia";
direcao      = DIR.BAIXO;
retrato = "spr_retrato_salvia";
rotina  = "salvia";     // <<< NOVO: anda pela vila durante o dia (scr_rotina)
comp    = "salvia";     // <<< NOVO: corpo próprio (spr_corpo_salvia); não é companheiro
event_inherited();
