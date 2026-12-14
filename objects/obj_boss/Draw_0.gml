var cx   = x + TILE;
var cy   = y + TILE;
var pl   = power(1 - global.conductor.beat_phase, 3);
var medo = power_eat_ativo() && !dying;
var vuln = medo && inv <= 0;

var w    = sprite_get_width(sprite_index);
var h    = sprite_get_height(sprite_index);
var bob  = -sin(global.conductor.beat_phase * pi) * 4;
var sc   = (2 * TILE / w) * 1.12;
var sx   = sc * (1 + 0.05 * pl + 0.14 * cast);
var sy   = sc * (1 - 0.05 * pl - 0.10 * cast);

var col   = c_white;
var alpha = 1;
if (vuln)                      col   = merge_colour(c_white, make_color_rgb(110, 140, 255), 0.45 + 0.4 * sin(current_time * 0.02));
if (inv > 0 && !dying)         alpha = (((current_time div 90) mod 2) == 0) ? 0.45 : 0.9;
if (dying)                     alpha = (((current_time div 60) mod 2) == 0) ? 0.5 : 1;

draw_set_alpha(0.25);
draw_set_color(c_black);
draw_ellipse(cx - 56, cy + 52, cx + 56, cy + 72, false);
draw_set_alpha(1);
draw_set_color(c_white);

var dx0 = cx - w * 0.5 * sx;
var dy0 = cy + bob - h * 0.5 * sy;
draw_sprite_ext(sprite_index, image_index, dx0, dy0, sx, sy, 0, col, alpha);

if (flash_hit > 0) {
    gpu_set_blendmode(bm_add);
    draw_sprite_ext(sprite_index, image_index, dx0, dy0, sx, sy, 0, c_white, flash_hit);
    gpu_set_blendmode(bm_normal);
}

if (vuln) fx_draw_ring(cx, cy, TILE * 1.35 + 4 * pl, 4, c_aqua, 0.5 + 0.4 * pl);

if (!medo && !dying && atk_cd <= 1 && global.estado == "jogando") fx_draw_ring(cx, cy, TILE * 1.3, 3, c_red, 0.35 + 0.4 * pl);
