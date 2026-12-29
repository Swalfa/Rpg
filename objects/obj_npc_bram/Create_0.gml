/// obj_npc_bram — Create (filho de obj_npc)
// Ferreiro: trabalha com o Borin e melhora as armas dentro da forja (rm_forja).
nome       = "Bram";
raca       = "anao";
dialogo_id = "bram";
direcao    = DIR.BAIXO;
retrato    = "spr_retrato_bram";
comp       = "bram";   // usa o corpo próprio dele (spr_corpo_bram); não é companheiro
event_inherited();
