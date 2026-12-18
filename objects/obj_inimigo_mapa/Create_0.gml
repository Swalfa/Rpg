/// obj_inimigo_mapa — Create  (objeto PAI dos inimigos visíveis no mapa)
// Filhos definem id_unico, grupo e pode_fugir e depois chamam event_inherited().
if (!variable_instance_exists(id, "id_unico"))   id_unico = "inimigo_" + string(x) + "_" + string(y);
if (!variable_instance_exists(id, "grupo"))      grupo = "lobo";
if (!variable_instance_exists(id, "pode_fugir")) pode_fugir = true;

x = floor(x / TILE) * TILE;
y = floor(y / TILE) * TILE;

if (flag("inimigo_" + id_unico)) { instance_destroy(); exit; }   // já foi derrotado

tipos = string_split(grupo, ",");
for (var i = 0; i < array_length(tipos); i++) tipos[i] = string_trim(tipos[i]);
visual = global.inimigos[$ tipos[0]];
depth  = -y;

iniciar = function() {
    combate_iniciar(tipos, "inimigo_" + id_unico, pode_fugir);
};
