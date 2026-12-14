if (!global.choosing) exit;

var lay   = carta_layout();
var d     = global.power_defs[global.choice_idx[indice]];
var ativo = (indice == global.choice_sel);

var t = clamp(entrada * 1.6 - indice * 0.2, 0, 1);
var e = 1 - power(1 - t, 3);

var s   = lay.sc * (0.7 + 0.3 * e) * (1 + 0.08 * destaque);
var pcx = lay.x0 + indice * (lay.cw + lay.gap) + lay.cw * 0.5;
var pcy = lay.y0 + lay.ch * 0.5 - 12 * destaque + (1 - e) * 40;
var ox  = pcx - 160 * s;
var oy  = pcy - 240 * s;

if (ativo) {
    draw_set_alpha(0.35 * e);
    draw_set_color(c_yellow);
    draw_rectangle(ox - 10 * s, oy - 10 * s, ox + 330 * s, oy + 490 * s, false);
}

draw_set_alpha(e);
draw_sprite_ext(Scarta, 0, ox, oy, s, s, 0, ativo ? c_white : c_gray, e);

var ico = d.icone;
var iw  = sprite_get_width(ico);
var ih  = sprite_get_height(ico);
draw_sprite_ext(ico, 0, ox + (160 - iw * 0.5) * s, oy + (267 - ih * 0.5) * s, s, s, 0, ativo ? c_white : c_gray, e);

draw_set_halign(fa_center);
draw_set_valign(fa_middle);
draw_set_color(make_color_rgb(10, 10, 50));
var ns = min(1.5, 215 / max(1, string_width(d.nome)));
draw_text_transformed(ox + 160 * s, oy + 77 * s, d.nome, ns * s, ns * s, 0);

draw_set_valign(fa_top);
draw_set_color(c_white);
draw_text_ext_transformed(ox + 160 * s, oy + 372 * s, d.desc, 16, 250, s, s, 0);

var sn = synergy_preview(d.key);
if (array_length(sn) > 0) {
    var stxt = "SYNERGY: " + sn[0];
    for (var q = 1; q < array_length(sn); q++) stxt += ", " + sn[q];
    var ss = min(1.3, 320 / max(1, string_width(stxt)));
    draw_set_color(c_yellow);
    draw_text_transformed(ox + 160 * s, oy - 14 * s, stxt, ss * s, ss * s, 0);
}

draw_set_valign(fa_middle);
draw_set_color(ativo ? c_yellow : c_gray);
draw_text_transformed(ox + 160 * s, oy + 505 * s, "[" + string(indice + 1) + "]", 1.6 * s, 1.6 * s, 0);

draw_set_alpha(1);
draw_set_halign(fa_left);
draw_set_valign(fa_top);
draw_set_color(c_white);
