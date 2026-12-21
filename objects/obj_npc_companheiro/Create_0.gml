/// obj_npc_companheiro — Create (filho de obj_npc)
// Criado pelo obj_camp com a variável "comp" (id do companheiro).
var _d     = global.companheiros[$ comp];
nome       = _d.nome;
raca       = _d.raca;
dialogo_id = _d.dialogo_camp;
retrato = "spr_retrato_" + comp;
event_inherited();
// usa o próprio membro do grupo, assim aparece com os equipamentos atuais
var _membro = companheiro_no_grupo(comp);
if (_membro != undefined) pers = _membro;
