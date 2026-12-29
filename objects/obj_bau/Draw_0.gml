/// obj_bau — Draw
if (!pronto) preparar();
desenhar_canto(spr_bau, floor(quadro), x, y);

// cadeado balançando em cima dos baús trancados (igual ao das portas)
if (chave != "" && !aberto) desenhar_canto(spr_cadeado, 0, x + 4, y - 8 + (current_time div 400) mod 2);
