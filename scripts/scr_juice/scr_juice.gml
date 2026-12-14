#macro SFX_VOLUME       0.7
#macro JUICE_TREMOR     1.0
#macro JUICE_PERFEITO   0.04
#macro JUICE_MAX_PARTS  500

function juice_init() {
    global.jx_parts     = [];
    global.jx_shake     = 0;
    global.jx_flash     = 0;
    global.jx_flash_col = c_white;
    global.jx_zoom      = 0;
    global.ghost_seq    = 0;
    global.ghost_seq_t  = -999999;
}

function juice_reset() {
    global.jx_parts = [];
    global.jx_shake = 0;
    global.jx_flash = 0;
    global.jx_zoom  = 0;
}

function beat_offset() {
    var c = global.conductor;
    var t = (audio_sound_get_track_position(c.music) - c.offset) mod c.beat_len;
    return (t < c.beat_len * 0.5) ? t : t - c.beat_len;
}

function fx_cell(_gx, _gy) {
    return [_gx * TILE + TILE * 0.5, _gy * TILE + TILE * 0.5];
}

function fx_player() {
    if (!instance_exists(obj_player)) return undefined;
    return [obj_player.x + TILE * 0.5, obj_player.y + TILE * 0.5];
}

function ghost_color(_tipo) {
    switch (_tipo) {
        case "vermelho": return make_color_rgb(255, 60, 60);
        case "laranja":  return make_color_rgb(255, 160, 40);
        case "rosa":     return make_color_rgb(255, 130, 200);
        case "verde":    return make_color_rgb(80, 240, 100);
        case "azul":     return make_color_rgb(80, 200, 255);
        case "roxo":     return make_color_rgb(170, 90, 255);
    }
    return c_white;
}

function sfx(_snd, _gain, _pitch_var) {
    var i = audio_play_sound(_snd, 5, false);
    audio_sound_gain(i, _gain * SFX_VOLUME, 0);
    audio_sound_pitch(i, 1 + random_range(-_pitch_var, _pitch_var));
    return i;
}

function fx_shake(_amt) { global.jx_shake = min(16, max(global.jx_shake, _amt)); }
function fx_flash(_col, _amt) { global.jx_flash = max(global.jx_flash, _amt); global.jx_flash_col = _col; }
function fx_zoom(_amt)  { global.jx_zoom = max(global.jx_zoom, _amt); }

function fx_part(_k, _x, _y, _vx, _vy, _drag, _g, _life, _size, _col, _txt, _w) {
    if (array_length(global.jx_parts) >= JUICE_MAX_PARTS) return;
    array_push(global.jx_parts, {
        k: _k, x: _x, y: _y, vx: _vx, vy: _vy, drag: _drag, g: _g,
        life: _life, max: _life, size: _size, col: _col, txt: _txt, w: _w
    });
}

function fx_burst(_x, _y, _col, _n, _speed, _life, _size) {
    repeat (_n) {
        var a = random(360);
        var v = _speed * random_range(0.35, 1);
        fx_part(0, _x, _y, lengthdir_x(v, a), lengthdir_y(v, a), 3.5, 0,
                _life * random_range(0.6, 1), _size * random_range(0.6, 1.2), _col, "", 0);
    }
}

function fx_ring(_x, _y, _col, _rmax, _life, _w) {
    fx_part(2, _x, _y, 0, 0, 0, 0, _life, _rmax, _col, "", _w);
}

function fx_text(_x, _y, _txt, _col, _scl) {
    fx_part(1, _x, _y, 0, -50, 2, 0, 0.8, _scl * 1.6, _col, _txt, 0);
}

function fx_dust(_cx, _cy, _dx, _dy) {
    repeat (4) {
        var a = point_direction(0, 0, -_dx, -_dy) + random_range(-50, 50);
        var v = random_range(40, 110);
        fx_part(0, _cx + random_range(-8, 8), _cy + random_range(-8, 8), lengthdir_x(v, a), lengthdir_y(v, a),
                4, 0, 0.35, 4, make_color_rgb(255, 240, 150), "", 0);
    }
}

function fx_update(_dt) {
    for (var i = array_length(global.jx_parts) - 1; i >= 0; i--) {
        var p = global.jx_parts[i];
        p.life -= _dt;
        if (p.life <= 0) { array_delete(global.jx_parts, i, 1); continue; }
        if (p.k == 2) continue;
        var d = max(0, 1 - p.drag * _dt);
        p.vx *= d;
        p.vy  = p.vy * d + p.g * _dt;
        p.x  += p.vx * _dt;
        p.y  += p.vy * _dt;
    }
    global.jx_shake = max(0, global.jx_shake - 45 * _dt);
    global.jx_flash = max(0, global.jx_flash - 3.2 * _dt);
    global.jx_zoom  = max(0, global.jx_zoom  - 5 * _dt);
}

function fx_draw_ring(_x, _y, _r, _w, _col, _alpha) {
    var n  = 40;
    var r1 = max(0, _r - _w * 0.5);
    var r2 = _r + _w * 0.5;
    draw_primitive_begin(pr_trianglestrip);
    for (var i = 0; i <= n; i++) {
        var a  = (i / n) * 2 * pi;
        var cs = cos(a);
        var sn = -sin(a);
        draw_vertex_color(_x + cs * r1, _y + sn * r1, _col, _alpha);
        draw_vertex_color(_x + cs * r2, _y + sn * r2, _col, _alpha);
    }
    draw_primitive_end();
}

function fx_draw() {
    var n = array_length(global.jx_parts);
    if (n == 0) return;

    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    for (var i = 0; i < n; i++) {
        var p = global.jx_parts[i];
        var t = clamp(p.life / p.max, 0, 1);
        switch (p.k) {
            case 0: {
                draw_set_alpha(min(1, t * 1.6));
                draw_set_color(p.col);
                draw_circle(p.x, p.y, p.size * (0.35 + 0.65 * t), false);
                break;
            }
            case 1: {
                var s = p.size * (1 + 0.6 * max(0, (t - 0.75) / 0.25));
                draw_set_alpha(min(1, t * 2));
                draw_set_color(c_black);
                draw_text_transformed(p.x + 2, p.y + 2, p.txt, s, s, 0);
                draw_set_color(p.col);
                draw_text_transformed(p.x, p.y, p.txt, s, s, 0);
                break;
            }
            case 2: {
                var u = 1 - t;
                var r = p.size * (1 - power(1 - u, 3));
                fx_draw_ring(p.x, p.y, r, max(1, p.w * t), p.col, t);
                break;
            }
        }
    }
    draw_set_alpha(1);
    draw_set_color(c_white);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
}

function draw_sprite_squash(_spr, _img, _tx, _ty, _sx, _sy, _col, _alpha, _angle) {
    var w  = sprite_get_width(_spr);
    var h  = sprite_get_height(_spr);
    var f  = TILE / max(w, h);
    var xs = f * _sx;
    var ys = f * _sy;
    var cx = (w * 0.5 - sprite_get_xoffset(_spr)) * xs;
    var cy = (h * 0.5 - sprite_get_yoffset(_spr)) * ys;
    var rx =  cx * dcos(_angle) + cy * dsin(_angle);
    var ry = -cx * dsin(_angle) + cy * dcos(_angle);
    draw_sprite_ext(_spr, _img, _tx + TILE * 0.5 - rx, _ty + TILE * 0.5 - ry, xs, ys, _angle, _col, _alpha);
}

function juice_pellet(_cx, _cy, _n, _pontos) {
    fx_burst(_cx, _cy, power_has("gold") ? c_orange : c_yellow, 3 + _n * 2, 150, 0.3, 3);
    if (_pontos > 0) fx_text(_cx, _cy - 30, "+" + string(_pontos), power_has("gold") ? c_orange : c_white, 0.75);
    var s = sfx(snd_pellet, 0.55, 0);
    audio_sound_pitch(s, 1 + min(global.combo, 24) * 0.025);
}

function juice_ghost_dead(_cx, _cy, _col) {
    fx_burst(_cx, _cy, _col, 22, 320, 0.55, 5);
    fx_burst(_cx, _cy, c_white, 8, 220, 0.35, 3);
    fx_ring(_cx, _cy, _col, TILE * 1.3, 0.35, 8);
    fx_text(_cx, _cy - 34, "NOM!", _col, 1.1);
    fx_shake(6);
    fx_zoom(0.6);
    sfx(snd_ghost, 0.9, 0.05);
}

function juice_player_dead(_cx, _cy) {
    fx_burst(_cx, _cy, c_yellow, 44, 420, 0.95, 6);
    fx_burst(_cx, _cy, c_white, 12, 260, 0.6, 4);
    fx_ring(_cx, _cy, c_yellow, TILE * 2.6, 0.7, 12);
    fx_flash(c_red, 0.9);
    fx_shake(16);
    fx_zoom(1);
    sfx(snd_die, 1, 0);
}

function juice_orb(_cx, _cy) {
    var cores = [c_yellow, c_aqua, c_fuchsia, c_lime, c_white];
    for (var i = 0; i < array_length(cores); i++) fx_burst(_cx, _cy, cores[i], 7, 300, 0.7, 4);
    fx_ring(_cx, _cy, c_yellow, TILE * 2, 0.5, 8);
    fx_flash(c_yellow, 0.45);
    fx_shake(5);
    fx_zoom(0.5);
    sfx(snd_orb, 0.9, 0);
}

function juice_orb_sparkle(_cx, _cy) {
    fx_part(0, _cx + random_range(-18, 18), _cy + random_range(-18, 18), random_range(-12, 12), -random_range(25, 55),
            1, 0, 0.7, 3, choose(c_yellow, c_white, c_aqua), "", 0);
}

function juice_power(_cx, _cy, _col) {
    fx_burst(_cx, _cy, _col, 18, 340, 0.5, 4);
    fx_flash(_col, 0.25);
    fx_shake(4);
    fx_zoom(0.4);
    sfx(snd_power, 0.8, 0.04);
}

function juice_acerto(_cx, _cy, _err) {
    if (abs(_err) <= JUICE_PERFEITO) {
        fx_text(_cx, _cy - 48, "PERFECT!", c_yellow, 0.85);
        fx_burst(_cx, _cy, c_yellow, 6, 180, 0.35, 3);
    }
    else {
        var cedo = (_err < 0);
        fx_text(_cx, _cy - 48, "GOOD", c_white, 0.7);
        fx_text(_cx, _cy - 30, cedo ? "early" : "late", cedo ? c_aqua : c_orange, 0.6);
    }
}

function juice_miss(_cx, _cy, _err) {
    fx_text(_cx, _cy - 44, "MISS", c_red, 0.95);
    fx_text(_cx, _cy - 26, (_err < 0) ? "early" : "late", (_err < 0) ? c_aqua : c_orange, 0.6);
    fx_burst(_cx, _cy, c_red, 8, 150, 0.35, 3);
    fx_flash(c_red, 0.22);
    fx_shake(3.5);
    sfx(snd_miss, 0.65, 0.03);
}

function juice_volume_up(_vol) {
    var p = fx_player();
    if (!is_undefined(p)) {
        fx_text(p[0], p[1] - 70, "VOL " + string(_vol) + "!", c_yellow, 1.2);
        fx_burst(p[0], p[1], c_yellow, 14, 300, 0.5, 4);
    }
    fx_flash(c_yellow, 0.3);
    fx_shake(_vol >= VOL_MAX ? 12 : 4);
    fx_zoom(_vol >= VOL_MAX ? 1 : 0.5);
    sfx(snd_levelup, 0.8, 0);
}

function juice_volume_down() {
    fx_flash(c_red, 0.35);
    fx_shake(7);
}

function juice_combo(_n) {
    var p = fx_player();
    if (!is_undefined(p)) fx_text(p[0], p[1] - 92, "COMBO " + string(_n) + "!", c_aqua, 1.1);
}
