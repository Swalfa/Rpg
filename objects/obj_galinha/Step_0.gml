/// obj_galinha — Step
if (global.estado != ESTADO.EXPLORAR || global.rotina_grade == undefined) exit;

// O herói chegou perto: corre para o lado contrário
var _foge = instance_exists(obj_player) && point_distance(x, y, obj_player.x, obj_player.y) < 22;
if (_foge && espera >= 0) {
    var _d = point_direction(obj_player.x, obj_player.y, x, y) + irandom_range(-40, 40);
    alvo_x = x + lengthdir_x(28, _d);
    alvo_y = y + lengthdir_y(28, _d);
    espera = -40;                                  // negativo = correndo
}

if (point_distance(x, y, alvo_x, alvo_y) > 1) {
    var _vel = (espera < 0) ? 1.4 : 0.35;
    var _d2  = point_direction(x, y, alvo_x, alvo_y);
    var _nx  = x + lengthdir_x(_vel, _d2), _ny = y + lengthdir_y(_vel, _d2);
    if (rotina_livre(floor((_nx + 8) / TILE), floor((_ny + 12) / TILE))) {
        if (abs(_nx - x) > 0.05) lado = (_nx < x) ? 1 : -1;
        x = _nx;
        y = _ny;
    } else { alvo_x = x; alvo_y = y; }             // bateu em alguma coisa: para aqui
    quadro = 0;
    if (espera < 0) espera = min(espera + 1, -1);
} else {
    if (espera < 0) espera = 30;
    espera--;
    quadro = (espera mod 24) < 8 && espera > 20;   // bica o chão
    if (espera <= 0) {
        espera = irandom_range(60, 200);
        alvo_x = casa_x + irandom_range(-28, 28);
        alvo_y = casa_y + irandom_range(-18, 18);
    }
}
depth = -y;
