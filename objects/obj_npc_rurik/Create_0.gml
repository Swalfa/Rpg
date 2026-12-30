/// obj_npc_rurik — Create (filho de obj_npc)
// Vigia da entrada. Mora na segunda vila (rm_vila2).
nome         = "Rurik";
raca         = "anao";
dialogo_id   = "rurik";
equipamentos = "elmo_ferro, cota_malha, machado_guerra";
direcao      = DIR.ESQUERDA;
retrato = "spr_retrato_rurik";
rotina  = "rurik";     // <<< NOVO: anda pela vila durante o dia (scr_rotina)
event_inherited();
