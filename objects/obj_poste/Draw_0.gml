var _noite = (global.hora >= 18.5 || global.hora < 5.5);
draw_sprite(spr_poste, _noite ? 1 : 0, x, y - 16);