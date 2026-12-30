/// obj_npc_brasa — Create (filho de obj_npc)
// Moradora curiosa, sempre perto do poço. Mora na segunda vila (rm_vila2).
nome         = "Brasa";
raca         = "tiefling";
dialogo_id   = "brasa";
equipamentos = "";
direcao      = DIR.BAIXO;
retrato = "spr_retrato_brasa";
rotina  = "brasa";     // <<< NOVO: anda pela vila durante o dia (scr_rotina)
event_inherited();
