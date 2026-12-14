x = lerp(x, gx * TILE, 0.25);
y = lerp(y, gy * TILE, 0.25);

flash_hit = max(0, flash_hit - 0.05);
cast      = max(0, cast - 0.04);

if (dying) {
    var dt = min(delta_time / 1000000, 0.1);
    die_t += dt;

    if (irandom(1) == 0) {
        var cores = [c_red, c_orange, c_yellow, c_lime, c_aqua, c_fuchsia, c_white];
        var ex = x + random_range(8, TILE * 2 - 8);
        var ey = y + random_range(8, TILE * 2 - 8);
        fx_burst(ex, ey, cores[irandom(array_length(cores) - 1)], 10, 320, 0.6, 5);
        if (irandom(5) == 0) sfx(snd_boom, 0.5, 0.15);
    }
    fx_shake(6 + 6 * min(1, die_t / 2.4));

    if (die_t >= 2.4) {
        boss_vitoria(id);
        instance_destroy();
    }
}
