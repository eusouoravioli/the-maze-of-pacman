var gw = display_get_gui_width();
var gh = display_get_gui_height();

var cy       = gh - 70;
var start_x  = 40;
var target_x = gw - 90;

var pos        = audio_sound_get_track_position(music) - offset;
var px_per_sec = (target_x - start_x) / (lead_beats * beat_len);

if (RITMO_BARRA_ATIVA) {
    var pulso  = power(1 - beat_phase, 3);
    var win_px  = hit_window * px_per_sec;
    var win_pxe = (hit_window + HIT_ANTES_EXTRA) * px_per_sec;

    draw_set_alpha(0.20 + 0.20 * pulso);
    draw_set_color(c_lime);
    draw_rectangle(target_x - win_pxe, cy - 34, target_x + win_px, cy + 34, false);
    draw_set_alpha(0.9);
    draw_line_width(target_x - win_pxe, cy - 34, target_x - win_pxe, cy + 34, 2);
    draw_line_width(target_x + win_px, cy - 34, target_x + win_px, cy + 34, 2);
    draw_set_alpha(1);

    draw_set_color(c_gray);
    draw_rectangle(start_x, cy - 3, target_x, cy + 3, false);
    draw_set_color(c_white);

    var ps    = 2;
    var first = floor(pos / beat_len);
    for (var n = first; n <= first + lead_beats; n++) {
        var dt = n * beat_len - pos;
        if (dt <= 0) continue;

        var mx = target_x - dt * px_per_sec;
        var a  = clamp((mx - start_x) / 120, 0, 1);
        var pc = (dt <= hit_window + HIT_ANTES_EXTRA) ? c_lime : c_white;

        var pw = sprite_get_width(Spellet);
        var ph = sprite_get_height(Spellet);
        draw_sprite_ext(Spellet, 0, mx - pw * 0.5 * ps, cy - ph * 0.5 * ps, ps, ps, 0, pc, a);
    }

    var sc  = 1.1 * (1 + 0.12 * pulso);
    var frm = (beat_phase < 0.34) ? 0 : ((beat_phase < 0.67) ? 1 : 2);
    var col = merge_colour(c_white, flash_col, flash);

    var sw = sprite_get_width(Spacman)  * sc;
    var sh = sprite_get_height(Spacman) * sc;

    draw_sprite_ext(Spacman, frm, target_x + sw * 0.5, cy - sh * 0.5, -sc, sc, 0, col, 1);
}

draw_set_color(c_white);

if (global.estado == "jogando" || global.estado == "tutorial") medidor_draw();
if (global.estado == "jogando") calib_dica_draw();
power_menu_draw();
tutorial_draw();
if (global.estado == "loja" || global.estado == "saindo_loja") loja_draw();
if (global.estado == "titulo") titulo_draw();
if (global.estado == "calibrando") calib_draw();
trans_draw_wipe();
