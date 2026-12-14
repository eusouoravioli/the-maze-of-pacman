gx    = x div TILE;
gy    = y div TILE;
acao_ult = -999;

x = gx * TILE;
y = gy * TILE;

show_debug_message("player created, id " + string(id));

facing_x = 1;
facing_y = 0;
shock_fx = 0;
fx_col   = c_aqua;
squash   = 0;
wobble   = 0;
