gx = x div TILE;
gy = y div TILE;
x  = gx * TILE;
y  = gy * TILE;

stun = 0;

dir_x = 0;
dir_y = 1;

period       = 1;
period_extra = 0;
beat_counter = 0;

home_x = gx;
home_y = gy;
acao   = 0;
aviso  = false;

tipo = "vermelho";

spr_dir = [Sfantasma_direita, Sfantasma_esquerda, Sfantasma_cima, Sfantasma_baixo];
