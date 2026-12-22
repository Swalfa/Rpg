/// obj_barraca_feira — Create
event_inherited();                                   // encaixa na grade (Create do obj_parede)
instance_create_depth(x + TILE, y, depth, obj_bloqueio);   // bloqueia o tile da direita