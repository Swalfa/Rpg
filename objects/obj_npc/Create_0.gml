/// obj_npc — Create  (objeto PAI de todos os NPCs)
// Cada NPC é um objeto filho (ex.: obj_npc_borin) que define as variáveis
// no próprio Create e depois chama event_inherited().
if (!variable_instance_exists(id, "nome"))          nome = "Aldeão";
if (!variable_instance_exists(id, "raca"))          raca = "humano";
if (!variable_instance_exists(id, "dialogo_id"))    dialogo_id = "guarda";
if (!variable_instance_exists(id, "retrato"))       retrato = "";        // nome de um sprite (opcional)
if (!variable_instance_exists(id, "equipamentos"))  equipamentos = "";   // ex: "cota_malha, espada_ferro"
if (!variable_instance_exists(id, "direcao"))       direcao = DIR.BAIXO;
if (!variable_instance_exists(id, "sumir_se_flag")) sumir_se_flag = "";

x = floor(x / TILE) * TILE;
y = floor(y / TILE) * TILE;

if (flag_alguma(sumir_se_flag)) {   // aceita várias: "flag_a|flag_b"
    instance_destroy();
    exit;
}

pers = new Personagem(nome, raca);
if (variable_instance_exists(id, "comp")) pers.comp = comp;   // <<< NOVO: usa o corpo próprio do companheiro
pers.figurino = (pers.comp == "");   // <<< NOVO: NPC comum aparece vestido; companheiro usa o corpo próprio
if (equipamentos != "") {
    var _lista = string_split(equipamentos, ",");
    for (var i = 0; i < array_length(_lista); i++) {
        pers.equipar(string_trim(_lista[i]));
    }
}

dir   = direcao;
depth = -y;

conversar = function(_jogador) {
    dir = 3 - _jogador.dir;   // vira de frente para o jogador
    dialogo_iniciar(dialogo_id, id);
};
