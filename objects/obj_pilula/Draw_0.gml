var cx = x + TILE * 0.5;
var cy = y + TILE * 0.5;
var pl = power(1 - global.conductor.beat_phase, 3);
var r  = 13 + 5 * pl;

fx_draw_ring(cx, cy, r + 9, 3, make_color_hsv((current_time * 0.2) mod 256, 160, 255), 0.55 + 0.3 * pl);
draw_set_color(c_yellow);
draw_circle(cx, cy, r, false);
draw_set_color(c_white);
draw_circle(cx - 4, cy - 4, r * 0.35, false);
