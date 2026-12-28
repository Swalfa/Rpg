/// obj_npc_bram_vila — Create (filho de obj_npc)
// Só aparece se o Bram ainda não estiver no grupo
nome          = "Bram";
raca          = "anao";
dialogo_id    = "bram_vila";
equipamentos  = "cota_malha, machado_guerra";
direcao       = DIR.ESQUERDA;
sumir_se_flag = "recrutado_bram";
retrato = "spr_retrato_bram";
comp = "bram";   // <<< NOVO: corpo próprio (spr_corpo_bram)
event_inherited();
