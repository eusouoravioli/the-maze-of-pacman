#macro TUT_PASSOS          5
#macro TUT_COMBO_META      4
#macro TUT_PASTILHAS_META  3

function tutorial_init() {
    if (variable_global_exists("tutorial_feito")) exit;
    ini_open(CAL_ARQUIVO);
    global.tutorial_feito = (ini_read_real("ritmo", "tutorial", 0) == 1);
    ini_close();
    global.tut_i   = 0;
    global.tut_t   = 0;
    global.tut_ref = 0;
}

function tutorial_salvar() {
    ini_open(CAL_ARQUIVO);
    ini_write_real("ritmo", "tutorial", 1);
    ini_close();
}

function tutorial_abrir() {
    global.estado = "tutorial";
    tutorial_entrar(0);
    with (obj_fantasma_base) stun = 99999;
}

function tutorial_entrar(_i) {
    global.tut_i = _i;
    global.tut_t = 0;
    switch (_i) {
        case 1:
            global.tut_ref = instance_number(obj_pellet);
            break;
        case 3:
            power_set("dash");
            var d = power_get("dash");
            global.tut_ref = is_undefined(d) ? 0 : d.left;
            break;
    }
}

function tutorial_proximo() {
    sfx(snd_levelup, 0.7, 0.03);
    fx_flash(c_lime, 0.25);
    var pf = fx_player();
    if (!is_undefined(pf)) {
        fx_text(pf[0], pf[1] - 60, "NICE!", c_lime, 1.2);
        fx_burst(pf[0], pf[1], c_lime, 12, 240, 0.5, 4);
    }
    tutorial_entrar(global.tut_i + 1);
}

function tutorial_fim() {
    tutorial_salvar();
    global.tutorial_feito = true;
    global.score          = 0;
    medidor_init();
    global.powers    = [];
    global.power_sel = "";
    global.estado    = "jogando";
    room_restart();
}

function tutorial_step() {
    if (keyboard_check_pressed(vk_escape)) {
        tutorial_fim();
        exit;
    }
    if (global.choosing) exit;

    global.tut_t += min(delta_time / 1000000, 0.1);
    var dash = power_get("dash");

    switch (global.tut_i) {
        case 0:
            if (global.combo >= TUT_COMBO_META) tutorial_proximo();
            break;
        case 1:
            if (global.tut_ref - instance_number(obj_pellet) >= TUT_PASTILHAS_META) tutorial_proximo();
            break;
        case 2:
            if (global.tut_t > 1.5 && keyboard_check_pressed(vk_enter)) tutorial_proximo();
            break;
        case 3:
            if (is_undefined(dash) || dash.left < global.tut_ref) tutorial_proximo();
            break;
        case 4:
            if (global.tut_t > 1.5 && keyboard_check_pressed(vk_enter)) tutorial_fim();
            break;
    }
}

function tutorial_texto(_i) {
    switch (_i) {
        case 0: return { titulo: "1/5   MOVE TO THE BEAT",
                         texto: "Everything in this game moves to the music. Look at the bar at the bottom: press an arrow key just as a pellet reaches the Pac-Man (the zone lights up green)." };
        case 1: return { titulo: "2/5   EAT PELLETS",
                         texto: "Walk over the pellets to score points. Keep every step on the beat!" };
        case 2: return { titulo: "3/5   COMBO AND VOLUME",
                         texto: "Hits in a row build your COMBO and raise the VOLUME (top left). Reach 11 for OVERDRIVE: invincible and double points! A miss makes it drop." };
        case 3: return { titulo: "4/5   POWERS",
                         texto: "You got DASH! Press SPACE on the beat to dash forward. Orbs give new powers: hold up to 3 at once and combine them for SYNERGIES." };
    }
    return { titulo: "5/5   GHOSTS",
             texto: "Ghosts are deadly (they are frozen here for training). Dodge them, or grab power orbs to fight back. Fruits raise the volume. Survive " + string(FASE_SEGUNDOS) + " seconds to clear each stage!" };
}

function tutorial_meta(_i) {
    switch (_i) {
        case 0: return "Hit the beat " + string(TUT_COMBO_META) + " times in a row:  " + string(min(global.combo, TUT_COMBO_META)) + " / " + string(TUT_COMBO_META);
        case 1: return "Eat " + string(TUT_PASTILHAS_META) + " pellets:  " + string(clamp(global.tut_ref - instance_number(obj_pellet), 0, TUT_PASTILHAS_META)) + " / " + string(TUT_PASTILHAS_META);
        case 2: return "Press ENTER to continue";
        case 3: return "Press SPACE on the beat to use the dash";
    }
    return "Press ENTER to start the game";
}

function tutorial_draw() {
    if (global.estado != "tutorial" || global.choosing) exit;

    var gw = display_get_gui_width();
    var gh = display_get_gui_height();
    var i  = global.tut_i;
    var pl = power(1 - global.conductor.beat_phase, 3);
    var pw = min(gw - 40, 920);
    var x1 = gw * 0.5 - pw * 0.5;
    var y1 = 12;
    var h  = 178;
    var t  = tutorial_texto(i);

    draw_set_alpha(0.82);
    draw_set_color(c_black);
    draw_roundrect_ext(x1, y1, x1 + pw, y1 + h, 24, 24, false);
    draw_set_alpha(1);
    draw_set_color(c_yellow);
    draw_roundrect_ext(x1, y1, x1 + pw, y1 + h, 24, 24, true);

    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_set_color(c_yellow);
    draw_text_transformed(gw * 0.5, y1 + 24, t.titulo, 2, 2, 0);

    draw_set_valign(fa_top);
    draw_set_color(c_white);
    draw_text_ext_transformed(gw * 0.5, y1 + 52, t.texto, -1, (pw - 60) / 1.4, 1.4, 1.4, 0);

    draw_set_valign(fa_middle);
    draw_set_color(c_lime);
    var ms = 1.8 + 0.15 * pl;
    draw_text_transformed(gw * 0.5, y1 + h - 26, tutorial_meta(i), ms, ms, 0);

    draw_set_color(c_gray);
    draw_text_transformed(gw * 0.5, y1 + h + 18, "ESC: skip tutorial", 1.2, 1.2, 0);

    if (i == 0) {
        var tx  = gw - 90;
        var cy  = gh - 70;
        var bob = 6 * pl;
        draw_set_color(c_yellow);
        draw_triangle(tx - 14, cy - 92 - bob, tx + 14, cy - 92 - bob, tx, cy - 64 - bob, false);
        draw_text_transformed(tx, cy - 112 - bob, "HIT HERE", 1.5, 1.5, 0);
    }

    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_color(c_white);
    draw_set_alpha(1);
}
