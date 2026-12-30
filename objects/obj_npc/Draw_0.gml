/// obj_npc — Draw
// A sombra é feita pelo obj_sombras, que chama este mesmo Draw
desenhar_personagem(pers, x + desl_x, y + desl_y, dir, anim, 1);   // <<< NOVO: desl e anim, para quem anda
rotina_desenhar_ferramenta();                                      // <<< NOVO: enxada ou regador
