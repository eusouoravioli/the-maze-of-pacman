var gw = display_get_gui_width();
var gh = display_get_gui_height();

if (global.jx_flash > 0) {
    draw_set_alpha(global.jx_flash * 0.35);
    draw_set_color(global.jx_flash_col);
    draw_rectangle(0, 0, gw, gh, false);
    draw_set_alpha(1);
    draw_set_color(c_white);
}

var total = global.fases_total;

var restante = max(0, ceil(FASE_SEGUNDOS - global.fase_tempo));
var seg      = restante mod 60;
var tempo    = string(restante div 60) + ":" + ((seg < 10) ? "0" : "") + string(seg);

draw_set_halign(fa_center);
draw_set_valign(fa_top);
draw_set_color(c_white);
if (global.boss_on) {
    boss_hud();
} else if (global.estado != "tutorial") {
    draw_text_transformed(gw * 0.5, 10, "STAGE " + string(global.fase + 1) + "/" + string(total) + "   " + tempo, 2, 2, 0);
}

if ((global.estado == "jogando" || global.estado == "revelando") && global.fase_banner > 0) {
    draw_set_alpha(min(1, global.fase_banner));
    draw_set_valign(fa_middle);
    draw_set_color(c_black);
    draw_rectangle(0, gh * 0.5 - 80, gw, gh * 0.5 + 80, false);
    draw_set_color(global.boss_on ? make_color_hsv((current_time * 0.2) mod 256, 200, 255) : c_yellow);
    var pulo = 5 + 4 * (1 - tr_saida_cubica((2.5 - global.fase_banner) / 0.4));
    draw_text_transformed(gw * 0.5, gh * 0.5, global.boss_on ? "FINAL BOSS!" : ("STAGE " + string(global.fase + 1)), pulo, pulo, 0);
    draw_set_alpha(1);
}

extras_draw_gui();
trans_draw_celebra();

if (global.estado == "perdeu" || global.estado == "venceu") {
    draw_set_alpha(0.75);
    draw_set_color(c_black);
    draw_rectangle(0, 0, gw, gh, false);
    draw_set_alpha(1);

    draw_set_valign(fa_middle);
    draw_set_color((global.estado == "venceu") ? c_lime : c_red);
    draw_text_transformed(gw * 0.5, gh * 0.5 - 70, (global.estado == "venceu") ? (global.boss_on ? "BOSS DEFEATED!" : "YOU WIN!") : "GAME OVER", 5, 5, 0);
    draw_set_color(c_white);
    draw_text_transformed(gw * 0.5, gh * 0.5 + 20, "SCORE: " + string(global.score), 3, 3, 0);
    draw_text_transformed(gw * 0.5, gh * 0.5 + 90, "Press R to play again", 2, 2, 0);
}

draw_set_halign(fa_left);
draw_set_valign(fa_top);
draw_set_color(c_white);
