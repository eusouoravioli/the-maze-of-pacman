#macro VOL_MAX               11
#macro VOL_ACERTOS_POR_NIVEL 3
#macro VOL_PERDA             3
#macro VOL_PITCH_POR_NIVEL   0.012
#macro VOL_PONTOS_POR_NIVEL  0.10

#macro MEDIDOR_X             16
#macro MEDIDOR_Y             52
#macro MEDIDOR_ALPHA         0.85

#macro MEDIDOR_ANG_0         135
#macro MEDIDOR_ANG_11        -135

function medidor_init() {
    global.volume        = 0;
    global.vol_hits      = 0;
    global.combo         = 0;
    global.combo_max     = 0;
    global.vol_pitch     = 1;
    global.medidor_shown = 0;
    global.medidor_prog  = 0;
    global.medidor_flash = 0;
    global.medidor_flash_col = c_yellow;
    global.medidor_punch = 0;
    global.medidor_eleven = 0;
    overdrive_init();
}

function medidor_acerto() {
    global.combo++;
    global.combo_max     = max(global.combo_max, global.combo);
    global.medidor_punch = 1;

    if (global.volume < VOL_MAX) {
        global.vol_hits++;
        if (global.vol_hits >= VOL_ACERTOS_POR_NIVEL) medidor_subir();
    }

    if (global.combo > 0 && global.combo mod 10 == 0) juice_combo(global.combo);
}

function medidor_subir() {
    if (global.volume >= VOL_MAX) exit;
    global.vol_hits = 0;
    global.volume++;
    global.medidor_flash     = 1;
    global.medidor_flash_col = c_yellow;
    if (global.volume >= VOL_MAX) global.medidor_eleven = 1.5;
    juice_volume_up(global.volume);
    if (global.volume >= VOL_MAX) overdrive_start();
}

function medidor_erro() {
    if (global.perdoes > 0) {
        global.perdoes--;
        global.medidor_flash     = 1;
        global.medidor_flash_col = c_aqua;
        var pf = fx_player();
        if (!is_undefined(pf)) fx_text(pf[0], pf[1] - 44, "FORGIVEN!", c_aqua, 1.2);
        return;
    }
    global.combo    = 0;
    global.vol_hits = 0;
    if (global.volume > 0 && global.overdrive <= 0) {
        global.volume = max(0, global.volume - VOL_PERDA);
        global.medidor_flash     = 1;
        global.medidor_flash_col = c_red;
        juice_volume_down();
    }
    global.medidor_eleven = 0;
}

function medidor_mult() {
    return 1 + global.volume * VOL_PONTOS_POR_NIVEL;
}

function medidor_step() {
    var dt = min(delta_time / 1000000, 0.1);

    var alvo = (global.estado == "jogando") ? 1 + global.volume * VOL_PITCH_POR_NIVEL + ((global.overdrive > 0) ? OVERDRIVE_PITCH : 0) : 1;
    global.vol_pitch = lerp(global.vol_pitch, alvo, 0.05);
    if (audio_is_playing(global.conductor.music)) audio_sound_pitch(global.conductor.music, global.vol_pitch);

    global.medidor_shown = lerp(global.medidor_shown, global.volume, 0.2);
    var prog = (global.volume >= VOL_MAX) ? 1 : global.vol_hits / VOL_ACERTOS_POR_NIVEL;
    global.medidor_prog   = lerp(global.medidor_prog, prog, 0.3);
    global.medidor_flash  = max(0, global.medidor_flash - dt * 3);
    global.medidor_punch  = max(0, global.medidor_punch - dt * 5);
    global.medidor_eleven = max(0, global.medidor_eleven - dt);
}

function medidor_draw() {
    var gw  = display_get_gui_width();
    var gh  = display_get_gui_height();
    var vol = global.volume;
    var t   = vol / VOL_MAX;
    var batida = power(1 - global.conductor.beat_phase, 3);

    var k  = max(1, floor(gh / 300));
    var R  = sprite_get_width(Smedidor) * 0.5 * k;
    var cx = MEDIDOR_X + R + 10;
    var cy = MEDIDOR_Y + R + 10;

    var tr = max(0, vol - 8) * 0.25;
    cx += random_range(-tr, tr);
    cy += random_range(-tr, tr);

    if (vol >= 9) {
        draw_set_alpha((0.06 + 0.14 * batida) * (vol - 8) / 3);
        draw_set_color(merge_colour(c_orange, c_red, t));
        draw_circle(cx, cy, R + 12 + 3 * batida, false);
    }

    for (var i = 0; i <= VOL_MAX; i++) {
        var a  = MEDIDOR_ANG_0 - (i / VOL_MAX) * (MEDIDOR_ANG_0 - MEDIDOR_ANG_11);
        var dx = -dsin(a);
        var dy = -dcos(a);
        var col, al;
        if (i <= vol)            { col = (i >= 9) ? c_red : c_white; al = 1; }
        else if (i == vol + 1)   { col = c_yellow;                   al = 0.25 + 0.75 * global.medidor_prog; }
        else                     { col = c_gray;                     al = 0.35; }
        draw_set_alpha(al * MEDIDOR_ALPHA);
        draw_set_color(col);
        draw_line_width(cx + dx * (R + 2 * k), cy + dy * (R + 2 * k), cx + dx * (R + 4.5 * k), cy + dy * (R + 4.5 * k), max(2, k));
    }

    var ang = MEDIDOR_ANG_0 - (global.medidor_shown / VOL_MAX) * (MEDIDOR_ANG_0 - MEDIDOR_ANG_11);
    var ks  = k * (1 + 0.04 * t * batida);
    draw_set_alpha(MEDIDOR_ALPHA);
    draw_sprite_ext(Smedidor, 0, cx, cy, ks, ks, ang, c_white, MEDIDOR_ALPHA);

    if (global.medidor_flash > 0) {
        draw_set_alpha(global.medidor_flash * 0.8);
        draw_set_color(global.medidor_flash_col);
        draw_circle(cx, cy, R + 4 * k + (1 - global.medidor_flash) * 8, true);
    }

    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_set_alpha(MEDIDOR_ALPHA);
    draw_set_color((vol >= VOL_MAX) ? c_red : c_white);
    draw_text_transformed(cx, cy, string(vol), 0.8 * k, 0.8 * k, 0);

    var tx = cx + R + 9 * k;
    draw_set_halign(fa_left);
    draw_set_alpha(((global.combo > 0) ? 1 : 0.35) * MEDIDOR_ALPHA);
    draw_set_color(c_ltgray);
    draw_text_transformed(tx, cy - 6 * k, "COMBO", 0.45 * k, 0.45 * k, 0);
    var cs = 0.7 * k + 0.5 * global.medidor_punch;
    draw_set_color(merge_colour(c_white, c_yellow, global.medidor_punch));
    draw_text_transformed(tx, cy + 5 * k, "x" + string(global.combo), cs, cs, 0);

    if (global.medidor_eleven > 0) {
        draw_set_alpha(min(1, global.medidor_eleven) * 0.8);
        draw_set_halign(fa_center);
        draw_set_color(c_red);
        var es = 2.5 + 0.5 * batida;
        draw_text_transformed(gw * 0.5, gh * 0.2, (global.overdrive > 0) ? "OVERDRIVE!" : "ELEVEN!", es, es, 0);
    }

    overdrive_draw_gui();

    draw_set_alpha(1);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_color(c_white);
}
