#macro TITULO_W   1920
#macro TITULO_H   1024
#macro PLAY_X1    670
#macro PLAY_Y1    515
#macro PLAY_X2    1250
#macro PLAY_Y2    802

function titulo_init() {
    global.titulo_hover = false;
    if (!variable_global_exists("titulo_visto")) global.titulo_visto = false;
}

function titulo_layout() {
    var gw = display_get_gui_width();
    var gh = display_get_gui_height();
    var s  = min(gw / TITULO_W, gh / TITULO_H);
    return { s: s, ox: (gw - TITULO_W * s) * 0.5, oy: (gh - TITULO_H * s) * 0.5 };
}

function titulo_iniciar(_tutorial = false) {
    global.titulo_visto = true;
    global.fase_banner  = 2.5;
    sfx(snd_orb, 0.9, 0);
    fx_flash(c_white, 0.35);
    if (_tutorial || !global.tutorial_feito) tutorial_abrir();
    else global.estado = "jogando";
    if (!global.cal_feita) calib_abrir();
}

function titulo_step() {
    var L  = titulo_layout();
    var mx = (device_mouse_x_to_gui(0) - L.ox) / L.s;
    var my = (device_mouse_y_to_gui(0) - L.oy) / L.s;
    global.titulo_hover = (mx >= PLAY_X1 && mx <= PLAY_X2 && my >= PLAY_Y1 && my <= PLAY_Y2);

    if (keyboard_check_pressed(ord("H"))) {
        titulo_iniciar(true);
    }
    else if (keyboard_check_pressed(vk_enter) || keyboard_check_pressed(vk_space)
        || (global.titulo_hover && mouse_check_button_pressed(mb_left))) {
        titulo_iniciar();
    }
}

function titulo_draw() {
    var gw = display_get_gui_width();
    var gh = display_get_gui_height();
    var L  = titulo_layout();
    var pl = power(1 - global.conductor.beat_phase, 3);

    draw_set_alpha(1);
    draw_set_color(c_black);
    draw_rectangle(0, 0, gw, gh, false);

    var s  = L.s * (1 + 0.012 * pl);
    var cx = gw * 0.5;
    var cy = gh * 0.5;
    draw_sprite_ext(Stitulo, 0, cx - TITULO_W * 0.5 * s, cy - TITULO_H * 0.5 * s, s, s, 0, c_white, 1);

    var x1 = cx + (PLAY_X1 - TITULO_W * 0.5) * s;
    var y1 = cy + (PLAY_Y1 - TITULO_H * 0.5) * s;
    var x2 = cx + (PLAY_X2 - TITULO_W * 0.5) * s;
    var y2 = cy + (PLAY_Y2 - TITULO_H * 0.5) * s;
    draw_set_color(c_white);
    draw_set_alpha(global.titulo_hover ? 0.2 + 0.1 * pl : 0.04 + 0.06 * pl);
    draw_roundrect_ext(x1, y1, x2, y2, 40 * s, 40 * s, false);

    draw_set_alpha(0.45 + 0.3 * pl);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_set_color(c_ltgray);
    draw_text_transformed(cx, cy + (900 - TITULO_H * 0.5) * s, "ENTER or click PLAY        H: tutorial", 2 * s, 2 * s, 0);

    draw_set_alpha(1);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_color(c_white);
}
