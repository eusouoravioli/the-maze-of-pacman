var cx    = x + TILE * 0.5;
var cy    = y + TILE * 0.5;
var pulso = power(1 - global.conductor.beat_phase, 3);
var r     = TILE * 0.22 * (1 + 0.25 * pulso);

draw_set_alpha(0.25 + 0.2 * pulso);
draw_set_color(c_yellow);
draw_circle(cx, cy, r * 1.8, false);

draw_set_alpha(1);
draw_set_color(c_white);
draw_circle(cx, cy, r, false);
