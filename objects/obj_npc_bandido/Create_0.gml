/// obj_npc_bandido — Create (filho de obj_npc)
nome          = "Bandido";
raca          = "orc";
dialogo_id    = "bandido";
equipamentos  = "capuz_couro, adaga";
direcao       = DIR.ESQUERDA;
sumir_se_flag = "bandido_derrotado|bandido_pago|bandido_acordo";   
// some depois da luta, do suborno ou do acordo
retrato = "spr_retrato_bandido";
event_inherited();
