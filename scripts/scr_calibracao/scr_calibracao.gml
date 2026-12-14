#macro CAL_ARQUIVO       "config.ini"
#macro CAL_TOQUES_MIN    8
#macro CAL_TOQUES_MAX    12
#macro CAL_LAT_MAX       0.30
#macro CAL_PASSO_FINO    0.005

function calib_init() {
    if (variable_global_exists("latencia")) exit;
    ini_open(CAL_ARQUIVO);
    global.latencia  = clamp(ini_read_real("ritmo", "latencia", 0), -CAL_LAT_MAX, CAL_LAT_MAX);
    global.cal_feita = (ini_read_real("ritmo", "calibrado", 0) == 1);
    ini_close();
    global.cal_toques   = [];
    global.cal_ultimo   = 0;
    global.cal_ultimo_t = 0;
    global.cal_flash    = 0;
    global.cal_lat_ini  = 0;
    global.cal_volta    = "jogando";
}

function calib_salvar() {
    ini_open(CAL_ARQUIVO);
    ini_write_real("ritmo", "latencia", global.latencia);
    ini_write_real("ritmo", "calibrado", 1);
    ini_close();
}

function calib_abrir() {
    global.cal_volta    = global.estado;
    global.estado       = "calibrando";
    global.cal_toques   = [];
    global.cal_ultimo   = 0;
    global.cal_ultimo_t = 0;
    global.cal_flash    = 0;
    global.cal_lat_ini  = global.latencia;
}

function calib_fechar(_salvar) {
    if (!_salvar) global.latencia = global.cal_lat_ini;
    global.cal_feita = true;
    calib_salvar();
    global.estado = global.cal_volta;
    if (global.estado == "jogando" && global.fase_tempo <= 0.01) global.fase_banner = 2.5;
}

function calib_mediana(_arr) {
    var n = array_length(_arr);
    var a = array_create(n, 0);
    array_copy(a, 0, _arr, 0, n);
    array_sort(a, true);
    return (n mod 2 == 1) ? a[n div 2] : (a[n div 2 - 1] + a[n div 2]) * 0.5;
}

function calib_step() {
    var dt = min(delta_time / 1000000, 0.1);
    global.cal_ultimo_t = max(0, global.cal_ultimo_t - dt);
    global.cal_flash    = max(0, global.cal_flash - dt * 2.5);

    if (keyboard_check_pressed(vk_space)) {
        var e   = beat_offset();
        var cru = e + global.latencia;
        array_push(global.cal_toques, cru);
        if (array_length(global.cal_toques) > CAL_TOQUES_MAX) array_delete(global.cal_toques, 0, 1);
        global.cal_ultimo   = cru;
        global.cal_ultimo_t = 1.2;
        global.cal_flash    = 1;
        if (array_length(global.cal_toques) >= 3) {
            global.latencia = clamp(calib_mediana(global.cal_toques), -CAL_LAT_MAX, CAL_LAT_MAX);
        }
        sfx(snd_move, 0.5, 0);
    }

    var f = keyboard_check_pressed(vk_right) - keyboard_check_pressed(vk_left);
    if (f != 0) {
        global.latencia = clamp(global.latencia + f * CAL_PASSO_FINO, -CAL_LAT_MAX, CAL_LAT_MAX);
        global.cal_toques = [];
    }

    if (keyboard_check_pressed(ord("R"))) { global.cal_toques = []; global.latencia = 0; global.cal_ultimo_t = 0; }
    if (keyboard_check_pressed(vk_enter))  calib_fechar(true);
    else if (keyboard_check_pressed(vk_escape)) calib_fechar(false);
}

function calib_ms(_s) {
    var ms = round(_s * 1000);
    return ((ms >= 0) ? "+" : "") + string(ms) + " ms";
}

function calib_draw() {
    var gw = display_get_gui_width();
    var gh = display_get_gui_height();
    var c  = global.conductor;
    var n  = array_length(global.cal_toques);

    draw_set_alpha(0.88);
    draw_set_color(c_black);
    draw_rectangle(0, 0, gw, gh, false);
    draw_set_alpha(1);

    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_set_color(c_yellow);
    draw_text_transformed(gw * 0.5, gh * 0.10, "RHYTHM CALIBRATION", 3.5, 3.5, 0);
    draw_set_color(c_white);
    draw_text_transformed(gw * 0.5, gh * 0.17, "Press SPACE together with the beat of the music", 2, 2, 0);

    var fase  = frac((audio_sound_get_track_position(c.music) - c.offset_base) / c.beat_len);
    var pulso = power(1 - fase, 3);
    var cx    = gw * 0.5;
    var cy    = gh * 0.34;
    var r     = gh * 0.07;
    draw_set_color(c_dkgray);
    draw_circle(cx, cy, r + 4, true);
    draw_set_alpha(0.15 + 0.85 * pulso);
    draw_set_color(c_lime);
    draw_circle(cx, cy, r * (0.75 + 0.35 * pulso), false);
    draw_set_alpha(1);
    if (global.cal_flash > 0) {
        draw_set_alpha(global.cal_flash);
        draw_set_color(c_white);
        draw_circle(cx, cy, r * (1.1 + (1 - global.cal_flash) * 0.9), true);
        draw_set_alpha(1);
    }

    var my   = gh * 0.56;
    var meia = gw * 0.30;
    draw_set_color(c_dkgray);
    draw_line_width(cx - meia, my, cx + meia, my, 3);
    for (var m = -4; m <= 4; m++) {
        draw_line_width(cx + m * meia / 4, my - 8, cx + m * meia / 4, my + 8, (m == 0) ? 3 : 1);
    }
    draw_set_color(c_white);
    draw_line_width(cx, my - 22, cx, my + 22, 3);
    draw_set_color(c_aqua);
    draw_text_transformed(cx - meia, my + 34, "EARLY", 1.5, 1.5, 0);
    draw_set_color(c_orange);
    draw_text_transformed(cx + meia, my + 34, "LATE", 1.5, 1.5, 0);
    for (var i = 0; i < n; i++) {
        draw_set_alpha(0.35 + 0.65 * (i + 1) / n);
        draw_set_color(c_lime);
        draw_circle(cx + clamp(global.cal_toques[i] / 0.2, -1, 1) * meia, my, 7, false);
    }
    draw_set_alpha(1);
    var lx = cx + clamp(global.latencia / 0.2, -1, 1) * meia;
    draw_set_color(c_yellow);
    draw_line_width(lx, my - 26, lx, my + 26, 3);

    draw_set_color(c_white);
    draw_text_transformed(cx, gh * 0.68, "Latency: " + calib_ms(global.latencia), 2.5, 2.5, 0);
    if (global.cal_ultimo_t > 0) {
        draw_set_alpha(min(1, global.cal_ultimo_t * 2));
        draw_set_color((global.cal_ultimo < 0) ? c_aqua : c_orange);
        draw_text_transformed(cx, gh * 0.74, ((global.cal_ultimo < 0) ? "EARLY " : "LATE ") + string(round(abs(global.cal_ultimo) * 1000)) + " ms", 2, 2, 0);
        draw_set_alpha(1);
    }
    if (n >= CAL_TOQUES_MIN) {
        draw_set_color(c_lime);
        draw_text_transformed(cx, gh * 0.80, "Done! Press ENTER to confirm (or keep tapping)", 2, 2, 0);
    } else {
        draw_set_color(c_ltgray);
        draw_text_transformed(cx, gh * 0.80, "Taps: " + string(n) + " / " + string(CAL_TOQUES_MIN), 2, 2, 0);
    }
    draw_set_color(c_gray);
    draw_text_transformed(cx, gh * 0.88, "Positive = you press after the beat; the game delays the beat to compensate", 1.3, 1.3, 0);
    draw_text_transformed(cx, gh * 0.93, "SPACE: tap    ARROWS: fine tune (5 ms)    R: redo    ENTER: confirm    ESC: cancel", 1.5, 1.5, 0);

    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_color(c_white);
    draw_set_alpha(1);
}

function calib_dica_draw() {
    if (global.choosing) exit;
    draw_set_alpha(0.45);
    draw_set_color(c_white);
    draw_set_halign(fa_left);
    draw_set_valign(fa_bottom);
    draw_text(12, display_get_gui_height() - 10, "[C] calibrate rhythm");
    draw_set_alpha(1);
    draw_set_valign(fa_top);
}
