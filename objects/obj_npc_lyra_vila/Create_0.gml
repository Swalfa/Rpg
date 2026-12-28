/// obj_npc_lyra_vila — Create (filho de obj_npc)
// Só aparece se a Lyra ainda não estiver no grupo
nome          = "Lyra";
raca          = "elfo";
dialogo_id    = "lyra_vila";
equipamentos  = "manto_arcano, cajado_carvalho";
direcao       = DIR.BAIXO;
sumir_se_flag = "recrutado_lyra";
retrato = "spr_retrato_lyra";
comp = "lyra";   // <<< NOVO: corpo próprio (spr_corpo_lyra)
event_inherited();
