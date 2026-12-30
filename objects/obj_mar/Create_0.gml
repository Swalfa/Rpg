/// obj_mar — Create (anima o mar; um só na sala)
// O mar são os tiles do ts_praia na camada Colisao (por isso ninguém anda nele).
// Aqui só desenhamos o movimento por cima: espuma na beira, ondas e o reflexo da lua.
depth  = -1;                                       // logo acima da camada Colisao (0)
mapa   = layer_tilemap_get_id(layer_get_id("Colisao"));
lua_x  = 11 * TILE;                                // coluna do reflexo da lua
#macro MAR_BORDA 18    // primeiro tile da beira do mar no ts_praia
#macro MAR_CHEIO 32    // deste em diante o tile é só água
