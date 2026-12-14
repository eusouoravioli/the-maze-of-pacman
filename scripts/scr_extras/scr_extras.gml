#macro FRUTA_VIDA      10.0
#macro FRUTA_PISCA     3.0
#macro FRUTA_DIST_MIN  5
#macro FRUTA_DIST_MAX  11
#macro RUSH_SEGUNDOS   10
#macro RUSH_MULT       2

function extras_init() {
    global.rush        = false;
    global.rush_banner = 0;
    global.fruta_n     = 0;
}

function extras_reset() {
    extras_init();
}

function fruta_def(_nivel) {
    switch (clamp(_nivel, 0, 3)) {
        case 0: return { spr: Scereja,  nome: "Cherry",  pts: 100 };
        case 1: return { spr: Smorango, nome: "Strawberry", pts: 300 };
        case 2: return { spr: Slaranja, nome: "Orange", pts: 500 };
    }
    return { spr: Smaca, nome: "Apple", pts: 700 };
}

function fruta_em(_gx, _gy) {
    with (obj_fruta) {
        if (gx == _gx && gy == _gy) return id;
    }
    return noone;
}

function fruta_spawn() {
    if (!instance_exists(obj_player)) return false;
    var w  = ds_grid_width(global.map);
    var h  = ds_grid_height(global.map);
    var px = obj_player.gx;
    var py = obj_player.gy;

    var alvo = undefined;
    repeat (60) {
        var gi = irandom_range(1, w - 2);
        var gj = irandom_range(1, h - 2);
        if (place_meeting_grid(gi, gj)) continue;
        var d = abs(gi - px) + abs(gj - py);
        if (d < FRUTA_DIST_MIN || d > FRUTA_DIST_MAX) continue;
        if (ghost_at(gi, gj) != noone) continue;
        if (fruta_em(gi, gj) != noone) continue;
        alvo = [gi, gj];
        break;
    }
    if (is_undefined(alvo)) return false;

    var f = instance_create_layer(alvo[0] * TILE, alvo[1] * TILE, "Instances", obj_fruta);
    f.nivel = global.fase;

    var c = fx_cell(alvo[0], alvo[1]);
    fx_burst(c[0], c[1], c_yellow, 10, 180, 0.4, 3);
    fx_ring(c[0], c[1], c_yellow, TILE * 1.1, 0.4, 6);
    fx_text(c[0], c[1] - 40, "FRUIT!", c_orange, 0.8);
    sfx(snd_power, 0.35, 0.05);
    return true;
}

function frutas_step() {
    if (global.fruta_n >= 2) exit;
    var quando = FASE_SEGUNDOS * ((global.fruta_n == 0) ? 0.25 : 0.62);
    if (global.fase_tempo >= quando && fruta_spawn()) global.fruta_n++;
}

function fruta_comer(_gx, _gy) {
    with (obj_fruta) {
        if (gx == _gx && gy == _gy) {
            var d   = fruta_def(nivel);
            var pts = floor(d.pts * medidor_mult() * rush_mult() * overdrive_mult() + 0.5);
            global.score += pts;
            juice_fruta(x + TILE * 0.5, y + TILE * 0.5, pts, d);
            medidor_subir();
            instance_destroy();
        }
    }
}

function juice_fruta(_cx, _cy, _pts, _def) {
    fx_burst(_cx, _cy, c_orange, 16, 300, 0.5, 4);
    fx_burst(_cx, _cy, c_white, 6, 200, 0.3, 3);
    fx_ring(_cx, _cy, c_yellow, TILE * 1.4, 0.4, 8);
    fx_text(_cx, _cy - 40, "+" + string(_pts), c_yellow, 1.2);
    fx_text(_cx, _cy - 66, _def.nome, c_orange, 0.8);
    fx_shake(3);
    fx_zoom(0.3);
    sfx(snd_orb, 0.8, 0.05);
}

function rush_mult() {
    return global.rush ? RUSH_MULT : 1;
}

function extras_step(_dt) {
    frutas_step();

    global.rush_banner = max(0, global.rush_banner - _dt);
    if (!global.rush && (FASE_SEGUNDOS - global.fase_tempo) <= RUSH_SEGUNDOS) {
        global.rush        = true;
        global.rush_banner = 2.2;
        fx_flash(c_red, 0.4);
        fx_shake(6);
        fx_zoom(0.5);
        sfx(snd_levelup, 0.7, 0);
    }
}

function extras_draw_gui() {
    if (global.estado != "jogando") exit;
    var gw = display_get_gui_width();
    var gh = display_get_gui_height();
    var pl = power(1 - global.conductor.beat_phase, 3);

    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);

    if (global.rush) {
        var s = 1.5 + 0.2 * pl;
        draw_set_color(c_red);
        draw_text_transformed(gw * 0.5, 58, "RUSH   POINTS x" + string(RUSH_MULT), s, s, 0);
    }

    if (global.rush_banner > 0) {
        var t  = 1 - clamp(global.rush_banner / 2.2, 0, 1);
        var sc = 4 + 3 * (1 - tr_saida_cubica(t * 6));
        draw_set_alpha(min(1, global.rush_banner));
        draw_set_color(c_black);
        draw_text_transformed(gw * 0.5 + 3, gh * 0.30 + 3, "RUSH!", sc, sc, 0);
        draw_set_color(c_red);
        draw_text_transformed(gw * 0.5, gh * 0.30, "RUSH!", sc, sc, 0);
        draw_set_color(c_white);
        draw_text_transformed(gw * 0.5, gh * 0.30 + 60, "double points until the end of the stage", 1.8, 1.8, 0);
        draw_set_alpha(1);
    }

    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_color(c_white);
}
