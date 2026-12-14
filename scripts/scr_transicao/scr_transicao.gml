#macro TR_CELEBRACAO  2.6
#macro TR_WIPE_FECHA  0.85
#macro TR_WIPE_ABRE   0.95
#macro TR_LOJA_SAIDA  0.40

function trans_init() {
    global.tr_t           = 0;
    global.tr_confete     = 0;
    global.wipe_m         = 0;
    global.wipe_p         = 0;
    global.wipe_dest      = "";
    global.fase_score_ini = 0;
    global.fase_ganho     = 0;
}

function tr_suave(_t)        { _t = clamp(_t, 0, 1); return _t * _t * (3 - 2 * _t); }
function tr_saida_cubica(_t) { _t = clamp(_t, 0, 1); return 1 - power(1 - _t, 3); }
function tr_back(_t)         { _t = clamp(_t, 0, 1) - 1; return 1 + 2.70158 * _t * _t * _t + 1.70158 * _t * _t; }

function jogo_congelado() {
    return (global.estado == "loja" || global.estado == "fim_fase" || global.estado == "saindo_loja" || global.estado == "revelando" || global.estado == "calibrando" || global.estado == "titulo");
}

function fase_concluida() {
    global.estado     = "fim_fase";
    global.tr_t       = 0;
    global.tr_confete = 0;
    global.fase_ganho = max(0, global.score - global.fase_score_ini);

    audio_sound_gain(global.conductor.music, 0, 1600);
    sfx(snd_levelup, 1, 0);
    fx_flash(c_white, 0.9);
    fx_shake(8);
    fx_zoom(0.7);

    var p = fx_player();
    if (!is_undefined(p)) {
        fx_ring(p[0], p[1], c_yellow, TILE * 5, 1.0, 14);
        fx_ring(p[0], p[1], c_white,  TILE * 3, 0.7, 8);
        fx_burst(p[0], p[1], c_yellow, 40, 480, 1.0, 6);
    }
}

function trans_sair_loja() {
    global.estado     = "saindo_loja";
    global.loja_saida = 0;
    sfx(snd_power, 0.8, 0.03);
}

function wipe_fechar(_dest) {
    global.wipe_m    = 1;
    global.wipe_p    = 0;
    global.wipe_dest = _dest;
}

function trans_step(_dt) {

    if (global.estado == "fim_fase") {
        global.tr_t += _dt;

        global.tr_confete -= _dt;
        if (global.tr_confete <= 0 && global.tr_t < TR_CELEBRACAO - 0.4) {
            global.tr_confete = 0.28;
            var cores = [c_yellow, c_aqua, c_lime, c_fuchsia, c_orange, c_white];
            repeat (2) {
                fx_burst(random_range(150, room_width - 150), random_range(120, room_height * 0.65),
                         cores[irandom(array_length(cores) - 1)], 16, 340, 0.9, 5);
            }
        }

        if (global.tr_t >= TR_CELEBRACAO && global.wipe_m == 0) wipe_fechar("loja");
    }

    else if (global.estado == "saindo_loja") {
        global.loja_saida = min(1, global.loja_saida + _dt / TR_LOJA_SAIDA);
        if (global.loja_saida >= 1 && global.wipe_m == 0) wipe_fechar("fase");
    }

    if (global.wipe_m == 1) {
        global.wipe_p += _dt / TR_WIPE_FECHA;
        if (global.wipe_p >= 1) {

            if (global.wipe_dest == "loja") loja_abrir();
            else                            loja_fechar();
            global.wipe_m = 2;
            global.wipe_p = 0;
        }
    }
    else if (global.wipe_m == 2) {
        global.wipe_p += _dt / TR_WIPE_ABRE;
        if (global.wipe_p >= 1) {
            global.wipe_m = 0;
            global.wipe_p = 0;
            if (global.estado == "revelando") global.estado = "jogando";
        }
    }
}

function trans_draw_celebra() {
    if (global.estado != "fim_fase") return;

    var gw = display_get_gui_width();
    var gh = display_get_gui_height();
    var t  = global.tr_t;

    draw_set_alpha(0.35 * tr_suave(t / 0.4));
    draw_set_color(c_black);
    draw_rectangle(0, 0, gw, gh, false);

    var bh = gh * 0.13 * tr_saida_cubica(t / 0.45);
    draw_set_alpha(1);
    draw_set_color(c_black);
    draw_rectangle(0, 0, gw, bh, false);
    draw_rectangle(0, gh - bh, gw, gh, false);
    draw_set_color(c_yellow);
    draw_rectangle(0, bh - 3, gw, bh, false);
    draw_rectangle(0, gh - bh, gw, gh - bh + 3, false);

    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);

    var sc = 5 * tr_back(t / 0.5);
    if (sc > 0.05) {
        var txt = "STAGE " + string(global.fase + 1) + " COMPLETE!";
        draw_set_color(c_black);
        draw_text_transformed(gw * 0.5 + 5, gh * 0.42 + 5, txt, sc, sc, 0);
        draw_set_color(c_yellow);
        draw_text_transformed(gw * 0.5, gh * 0.42, txt, sc, sc, 0);
    }

    var u = clamp((t - 0.6) / 0.4, 0, 1);
    if (u > 0) {
        var valor = floor(global.fase_ganho * tr_saida_cubica((t - 0.7) / 1.0));
        draw_set_alpha(u);
        draw_set_color(c_white);
        draw_text_transformed(gw * 0.5, gh * 0.55, "STAGE SCORE", 2, 2, 0);
        draw_set_color(c_lime);
        draw_text_transformed(gw * 0.5, gh * 0.62, "+" + string(valor), 4, 4, 0);
    }

    draw_set_alpha(1);
    draw_set_color(c_white);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
}

function trans_draw_wipe() {
    if (global.wipe_m == 0) return;

    var gw = display_get_gui_width();
    var gh = display_get_gui_height();

    var ox = gw * 0.5;
    var oy = gh * 0.5;
    var da_fase = (global.wipe_m == 1) || (global.estado == "revelando");
    if (da_fase && instance_exists(obj_player)) {
        ox = clamp((obj_player.x + TILE * 0.5) / room_width,  0, 1) * gw;
        oy = clamp((obj_player.y + TILE * 0.5) / room_height, 0, 1) * gh;
    }
    var maxd = max(point_distance(ox, oy, 0, 0), point_distance(ox, oy, gw, 0),
                   point_distance(ox, oy, 0, gh), point_distance(ox, oy, gw, gh));

    var cols   = 32;
    var rows   = 18;
    var tw     = gw / cols;
    var th     = gh / rows;
    var spread = 0.8;
    var navy   = make_color_rgb(8, 8, 36);
    var p      = global.wipe_p;

    draw_set_alpha(1);
    for (var j = 0; j < rows; j++) {
        for (var i = 0; i < cols; i++) {
            var cx = (i + 0.5) * tw;
            var cy = (j + 0.5) * th;
            var d  = point_distance(cx, cy, ox, oy) / maxd;
            var s  = tr_suave(p * (1 + spread) - d * spread);
            if (global.wipe_m == 2) s = 1 - s;
            if (s <= 0.01) continue;

            var hw = tw * 0.5 * s;
            var hh = th * 0.5 * s;
            if (s >= 0.995) {
                draw_set_color(navy);
                draw_rectangle(cx - hw - 1, cy - hh - 1, cx + hw + 1, cy + hh + 1, false);
            } else {
                draw_set_color(c_yellow);
                draw_rectangle(cx - hw, cy - hh, cx + hw, cy + hh, false);
                if (hw > 5 && hh > 5) {
                    draw_set_color(navy);
                    draw_rectangle(cx - hw + 4, cy - hh + 4, cx + hw - 4, cy + hh - 4, false);
                }
            }
        }
    }
    draw_set_color(c_white);
}
