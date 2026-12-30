/// obj_npc — Create  (objeto PAI de todos os NPCs)
// Cada NPC é um objeto filho (ex.: obj_npc_borin) que define as variáveis
// no próprio Create e depois chama event_inherited().
if (!variable_instance_exists(id, "nome"))          nome = "Aldeão";
if (!variable_instance_exists(id, "raca"))          raca = "humano";
if (!variable_instance_exists(id, "dialogo_id"))    dialogo_id = "guarda";
if (!variable_instance_exists(id, "retrato"))       retrato = "";        // nome de um sprite (opcional)
if (!variable_instance_exists(id, "direcao"))       direcao = DIR.BAIXO;
if (!variable_instance_exists(id, "sumir_se_flag")) sumir_se_flag = "";
if (!variable_instance_exists(id, "rotina"))        rotina = "";         // <<< NOVO: nome em global.rotinas (scr_rotina)

// <<< NOVO: usados por quem anda. desl = quanto o desenho ainda está atrás do tile de destino
rot    = undefined;
desl_x = 0;
desl_y = 0;
anim   = 0;

x = floor(x / TILE) * TILE;
y = floor(y / TILE) * TILE;

if (flag_alguma(sumir_se_flag)) {   // aceita várias: "flag_a|flag_b"
    instance_destroy();
    exit;
}

pers = new Personagem(nome, raca);
if (variable_instance_exists(id, "comp")) pers.comp = comp;   // <<< NOVO: qual corpo usar (spr_corpo_<comp>)

dir   = direcao;
depth = -y;

conversar = function(_jogador) {
    dir = 3 - _jogador.dir;   // vira de frente para o jogador
    dialogo_iniciar(dialogo_id, id);
};
