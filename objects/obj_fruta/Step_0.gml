if (global.choosing || jogo_congelado()) exit;

var dt = min(delta_time / 1000000, 0.1);
surgiu = min(1, surgiu + dt * 4);
vida  -= dt;

if (vida <= 0) {
    var c = fx_cell(gx, gy);
    fx_burst(c[0], c[1], c_gray, 8, 120, 0.4, 3);
    instance_destroy();
}
