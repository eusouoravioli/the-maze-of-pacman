entrada = min(1, entrada + 0.10);

var alvo = (indice == global.choice_sel) ? 1 : 0;
destaque = lerp(destaque, alvo, 0.25);
