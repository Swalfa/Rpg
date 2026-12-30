/// obj_npc_melissa — Create (filho de obj_npc)
// Farmacêutica: vende o que recupera vida, atrás do balcão da rm_farmacia (tela: obj_loja).
nome       = "Melissa";
raca       = "humano";
dialogo_id = "melissa";
direcao    = DIR.BAIXO;
retrato    = "spr_retrato_melissa";
comp       = "melissa";   // usa o corpo próprio (spr_corpo_melissa); não é companheira
event_inherited();
