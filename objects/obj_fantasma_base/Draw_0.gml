var y_offset = -sin(global.conductor.beat_phase * pi) * 3;
var alpha    = power_eat_ativo() ? 0.5 : 1;
var col      = (stun > 0) ? c_gray : c_white;

if (place_meeting_grid(gx, gy)) alpha = min(alpha, 0.45);
if (aviso && ((current_time div 100) mod 2 == 0)) alpha = min(alpha, 0.3);

var pl = power(1 - global.conductor.beat_phase, 3);
draw_sprite_squash(sprite_index, image_index, x, y + y_offset, 1 + 0.07 * pl, 1 - 0.07 * pl, col, alpha, 0);

if (aviso) {
    draw_set_color(c_red);
    draw_set_halign(fa_center);
    draw_text_transformed(x + TILE * 0.5, y - 18, "!", 2, 2, 0);
    draw_set_halign(fa_left);
    draw_set_color(c_white);
}

if (stun > 0) {
    draw_set_color(c_aqua);
    draw_circle(x + TILE * 0.5, y + TILE * 0.5, TILE * 0.45, true);
    draw_set_color(c_white);
}
