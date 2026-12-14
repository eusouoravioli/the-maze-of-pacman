if (vida < FRUTA_PISCA && (floor(vida * 8) mod 2 == 0)) exit;

var d  = fruta_def(nivel);
var pl = power(1 - global.conductor.beat_phase, 3);
var cx = x + TILE * 0.5;
var cy = y + TILE * 0.5;
var ap = tr_saida_cubica(surgiu);

draw_set_alpha((0.22 + 0.2 * pl) * ap);
draw_set_color(c_yellow);
draw_circle(cx, cy, TILE * 0.5 * (1 + 0.2 * pl), false);
draw_set_alpha(1);
draw_set_color(c_white);

var bob = sin(current_time / 220) * 3;
draw_sprite_centered(d.spr, 0, x, y + bob, 0.9 * (1 + 0.12 * pl) * (0.3 + 0.7 * ap), c_white, 1, 0);
