/// obj_inimigo_ossos — Create (filho de obj_inimigo_mapa: dois esqueletos da mina)
id_unico = room_get_name(room) + "_ossos_" + string(x) + "_" + string(y);
grupo    = "esqueleto, esqueleto";
event_inherited();
