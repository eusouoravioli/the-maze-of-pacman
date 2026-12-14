var cols = ds_grid_width(global.map);
var rows = ds_grid_height(global.map);

for (var i = 0; i < cols; i++) {
    for (var j = 0; j < rows; j++) {
        if (global.map[# i, j] == 1) draw_wall_cell(i, j);
    }
}

var pulso_t = power(1 - global.conductor.beat_phase, 3);
var cor_pal = global.paredes_cor[min(global.paleta, array_length(global.paredes_cor) - 1)];
if (global.boss_on) cor_pal = make_color_hsv((current_time * 0.08) mod 256, 150, 255);
var cor_t   = cor_pal;
for (var t = 0; t < array_length(global.tunel_rows); t++) {
    var ty = global.tunel_rows[t] * TILE;
    for (var lado = 0; lado < 2; lado++) {
        var tx  = (lado == 0) ? 0 : (cols - 1) * TILE;
        var dir = (lado == 0) ? -1 : 1;
        var cx  = tx + TILE * 0.5;
        var cy  = ty + TILE * 0.5;

        draw_set_color(cor_t);
        draw_set_alpha(0.12 + 0.18 * pulso_t);
        draw_rectangle(tx, ty, tx + TILE, ty + TILE, false);

        draw_set_alpha(0.45 + 0.4 * pulso_t);
        draw_triangle(cx + dir * 16, cy, cx - dir * 10, cy - 16, cx - dir * 10, cy + 16, false);
    }
}
draw_set_alpha(1);
draw_set_color(c_white);

var pulso = power(1 - global.conductor.beat_phase, 3) * 0.15 * (1 + global.volume * 0.04);
draw_set_alpha(pulso);
draw_set_color((global.volume >= VOL_MAX) ? c_orange : merge_colour(c_white, cor_pal, 0.4));
draw_rectangle(0, 0, cols * TILE, rows * TILE, false);
draw_set_alpha(1);

if (global.boss_on) boss_hz_draw();
