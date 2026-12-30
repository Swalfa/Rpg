/// obj_npc_zelia — Create (filho de obj_npc)
// Fazendeira: rega as plantações. Mora na fazenda da segunda vila (rm_vila2).
nome       = "Zélia";
raca       = "halfling";
dialogo_id = "zelia";
direcao    = DIR.BAIXO;
retrato    = "spr_retrato_zelia";
comp       = "zelia";     // usa o corpo próprio (spr_corpo_zelia); não é companheiro
rotina     = "zelia";     // o que faz durante o dia: scr_rotina
event_inherited();
