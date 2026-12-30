/// obj_npc_tobias — Create (filho de obj_npc)
// Fazendeiro: capina a horta com a enxada. Mora na fazenda da segunda vila (rm_vila2).
nome       = "Tobias";
raca       = "humano";
dialogo_id = "tobias";
direcao    = DIR.BAIXO;
retrato    = "spr_retrato_tobias";
comp       = "tobias";     // usa o corpo próprio (spr_corpo_tobias); não é companheiro
rotina     = "tobias";     // o que faz durante o dia: scr_rotina
event_inherited();
