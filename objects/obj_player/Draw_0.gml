var y_offset = -sin(global.conductor.beat_phase * pi) * 3;
var cx = x + TILE * 0.5;
var cy = y + TILE * 0.5;

if (global.overdrive > 0) {
    draw_set_alpha(0.3 + 0.25 * power(1 - global.conductor.beat_phase, 3));
    draw_set_color(make_color_hsv((current_time * 0.3) mod 256, 200, 255));
    draw_circle(cx, cy, TILE * 0.9, false);
    draw_set_alpha(1);
}
if (power_eat_ativo()) {
    draw_set_alpha(0.25 + 0.2 * power(1 - global.conductor.beat_phase, 3));
    draw_set_color(c_yellow);
    draw_circle(cx, cy, TILE * 0.7, false);
    draw_set_alpha(1);
}

if (power_has("shield")) {
    draw_set_alpha(0.2 + 0.15 * power(1 - global.conductor.beat_phase, 3));
    draw_set_color(make_color_rgb(120, 220, 255));
    draw_circle(cx, cy, TILE * 0.62, false);
    draw_set_alpha(0.9);
    draw_circle(cx, cy, TILE * 0.62, true);
    draw_set_alpha(1);
}

if (power_has("magnet")) {
    var mr = magnet_radius() + 0.5;
    draw_set_color(make_color_rgb(255, 80, 160));
    draw_set_alpha(0.10 + 0.12 * power(1 - global.conductor.beat_phase, 3));
    draw_rectangle(cx - TILE * mr, cy - TILE * mr, cx + TILE * mr, cy + TILE * mr, false);
    draw_set_alpha(0.7);
    draw_rectangle(cx - TILE * mr, cy - TILE * mr, cx + TILE * mr, cy + TILE * mr, true);
    draw_set_alpha(1);
}

if (power_has("gold")) {
    draw_set_alpha(0.30 + 0.25 * power(1 - global.conductor.beat_phase, 3));
    draw_set_color(c_orange);
    draw_circle(cx, cy, TILE * 0.75, false);
    draw_set_alpha(1);
}

if (power_has("phase")) {
    draw_set_alpha(0.6);
    draw_set_color(c_purple);
    draw_circle(cx, cy, TILE * 0.55, true);
    draw_set_alpha(1);
}

if (shock_fx > 0) {
    draw_set_alpha(shock_fx);
    draw_set_color(fx_col);
    draw_circle(cx, cy, (1 - shock_fx) * TILE * 2 + TILE * 0.5, true);
    draw_set_alpha(1);
}

draw_set_color(c_white);

var ang = 0;
if      (facing_x < 0) ang = 180;
else if (facing_y < 0) ang = 90;
else if (facing_y > 0) ang = 270;

var palpha = power_has("phase") ? 0.55 : 1;

var pulse = power(1 - global.conductor.beat_phase, 3);
var sq_x  = 1 + 0.32 * squash + 0.05 * pulse;
var sq_y  = 1 - 0.24 * squash - 0.05 * pulse;
var wob   = sin(wobble * 25) * 7 * wobble;
var tint  = merge_colour(c_white, c_red, wobble * 0.7);
draw_sprite_squash(sprite_index, image_index, x + wob, y + y_offset, sq_x, sq_y, tint, palpha, ang);
