/// obj_inimigo_aranhas — Create (filho de obj_inimigo_mapa: duas aranhas da mina)
id_unico = room_get_name(room) + "_aranhas_" + string(x) + "_" + string(y);
grupo    = "aranha, aranha";
event_inherited();
