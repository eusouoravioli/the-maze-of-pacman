#macro OVERDRIVE_BATIDAS      10
#macro OVERDRIVE_VOLUME_APOS  5
#macro OVERDRIVE_PONTOS       2
#macro OVERDRIVE_PITCH        0.06

function overdrive_init() {
    global.overdrive       = 0;
    global.overdrive_total = OVERDRIVE_BATIDAS;
}

function power_eat_ativo() {
    return power_has("eat") || (global.overdrive > 0);
}

function overdrive_mult() {
    return (global.overdrive > 0) ? OVERDRIVE_PONTOS : 1;
}

function overdrive_start() {
    global.overdrive       = OVERDRIVE_BATIDAS;
    global.overdrive_total = OVERDRIVE_BATIDAS;
    global.medidor_eleven  = 2;
    fx_flash(c_white, 0.7);
    fx_shake(8);
    fx_zoom(0.7);
    var pf = fx_player();
    if (!is_undefined(pf)) {
        fx_ring(pf[0], pf[1], c_yellow, TILE * 3, 0.6, 12);
        fx_burst(pf[0], pf[1], c_white, 24, 380, 0.6, 4);
    }
    sfx(snd_levelup, 1, 0);
}

function overdrive_tick() {
    if (global.overdrive <= 0) exit;
    global.overdrive--;
    var pf = fx_player();
    if (!is_undefined(pf)) fx_ring(pf[0], pf[1], make_color_hsv(irandom(255), 200, 255), TILE * 1.8, 0.35, 6);
    if (global.overdrive <= 0) overdrive_fim();
}

function overdrive_fim() {
    global.volume            = OVERDRIVE_VOLUME_APOS;
    global.vol_hits          = 0;
    global.medidor_eleven    = 0;
    global.medidor_flash     = 1;
    global.medidor_flash_col = c_red;
    juice_volume_down();
    var pf = fx_player();
    if (!is_undefined(pf)) fx_text(pf[0], pf[1] - 52, "OVERDRIVE OVER", c_orange, 0.9);
}

function overdrive_draw_gui() {
    if (global.overdrive <= 0) exit;
    var gw  = display_get_gui_width();
    var gh  = display_get_gui_height();
    var pl  = power(1 - global.conductor.beat_phase, 3);
    var col = make_color_hsv((current_time * 0.25) mod 256, 200, 255);
    var e   = 6;

    draw_set_color(col);
    draw_set_alpha(0.3 + 0.35 * pl);
    draw_rectangle(0, 0, gw, e, false);
    draw_rectangle(0, gh - e, gw, gh, false);
    draw_rectangle(0, 0, e, gh, false);
    draw_rectangle(gw - e, 0, gw, gh, false);

    var bw = 240;
    var bx = gw * 0.5 - bw * 0.5;
    var by = 100;
    draw_set_alpha(0.7);
    draw_set_color(c_black);
    draw_rectangle(bx - 2, by - 2, bx + bw + 2, by + 12, false);
    draw_set_alpha(1);
    draw_set_color(col);
    draw_rectangle(bx, by, bx + bw * global.overdrive / global.overdrive_total, by + 10, false);

    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_set_color(c_white);
    draw_text_transformed(gw * 0.5, by - 14, "OVERDRIVE", 1.5, 1.5, 0);

    draw_set_alpha(1);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
}
