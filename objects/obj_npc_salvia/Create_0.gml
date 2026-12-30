/// obj_npc_salvia — Create (filho de obj_npc)
// Herborista, cuida do jardim. Mora na segunda vila (rm_vila2).
nome         = "Sálvia";
raca         = "elfo";
dialogo_id   = "salvia";
equipamentos = "manto_arcano";
direcao      = DIR.BAIXO;
retrato = "spr_retrato_salvia";
rotina  = "salvia";     // <<< NOVO: anda pela vila durante o dia (scr_rotina)
event_inherited();
