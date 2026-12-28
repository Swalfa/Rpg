/// obj_npc_mira — Create (filho de obj_npc)
nome          = "Mira";
raca          = "halfling";
dialogo_id    = "mira_vila";
equipamentos  = "capuz_couro, tunica_linho, adaga";
direcao       = DIR.DIREITA;
sumir_se_flag = "recrutado_mira";
retrato = "spr_retrato_mira";
comp = "mira";   // <<< NOVO: corpo próprio (spr_corpo_mira)
event_inherited();
