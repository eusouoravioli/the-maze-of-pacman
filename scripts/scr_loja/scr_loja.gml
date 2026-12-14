#macro LOJA_REROLL_PRECO 1000

function loja_init() {

    global.loja_itens = [

        { key: "vida",   nome: "Extra Life",       icone: Sicone_vida,    base: 1350, cresce: 450, max: 0,
          desc: "Survive a ghost hit and stun the ghosts nearby. Max 3." },
        { key: "lentos", nome: "Sleepy Ghosts", icone: Sicone_lentos, base: 900, cresce: 0, max: 0,
          desc: "Ghosts move slower next stage." },
        { key: "gelo",   nome: "Frozen Start",    icone: Sicone_freeze,  base: 450, cresce: 0,   max: 0,
          desc: "Ghosts start the next stage frozen for 8 beats." },

        { key: "janela", nome: "Hit Window", icone: Sicone_janela,  base: 900, cresce: 675, max: 3,
          desc: "The beat accepts 0.02s more margin. Up to 3 levels." },
        { key: "perdao", nome: "Combo Forgiveness",  icone: Sicone_perdao,  base: 800, cresce: 0,   max: 0,
          desc: "Forgives 3 missed beats: combo and volume don't drop." },

        { key: "mult",   nome: "More Points",      icone: Sicone_mult,    base: 1125, cresce: 575, max: 4,
          desc: "Each pellet is worth 25% more. Up to 4 levels." },
        { key: "tempo",  nome: "More Time",       icone: Sicone_tempo,   base: 1025, cresce: 675, max: 3,
          desc: "+10 seconds on every stage. Up to 3 levels." },

        { key: "reroll", nome: "Reroll Cards",    icone: Sicone_reroll,  base: 350, cresce: 0,   max: 0,
          desc: "+2 rerolls: press R in the power menu to draw again." },
        { key: "longos", nome: "Long Powers",   icone: Sicone_longos,  base: 1025, cresce: 675, max: 2,
          desc: "Powers last +3 beats or +1 use. Up to 2 levels." },
        { key: "orbes",  nome: "Extra Orbs",     icone: Sicone_orbes,   base: 675, cresce: 0,   max: 0,
          desc: "+1 pair of power orbs next stage." },

        { key: "poder",  nome: "Starting Shield",   icone: Sicone_shield,  base: 575, cresce: 0,   max: 0, poder: "shield",
          desc: "Start the next stage with the Shield power." },
        { key: "poder",  nome: "Starting Gold",     icone: Sicone_gold,    base: 675, cresce: 0,   max: 0, poder: "gold",
          desc: "Start the next stage with Gold: pellets worth 3x." },
        { key: "poder",  nome: "Starting Magnet",      icone: Sicone_magnet,  base: 575, cresce: 0,   max: 0, poder: "magnet",
          desc: "Start the next stage with Magnet: attracts pellets." },
        { key: "poder",  nome: "Starting Dash",     icone: Sicone_dash,    base: 675, cresce: 0,   max: 0, poder: "dash",
          desc: "Start the next stage with Dash (SPACE key)." },
        { key: "poder",  nome: "Starting Shockwave",     icone: Sicone_shock,   base: 800, cresce: 0,   max: 0, poder: "shock",
          desc: "Start the next stage with Shockwave (SPACE)." }
    ];

    global.vidas        = 0;
    global.rerolls      = 0;
    global.pellet_mult  = 1;
    global.power_bonus  = 0;
    global.tempo_bonus  = 0;
    global.perdoes      = 0;
    global.poder_inicio = "";
    global.inicio_freeze = false;
    global.lentos_prox  = false;
    global.orbes_prox   = 0;

    global.loja_nivel   = array_create(array_length(global.loja_itens), 0);
    global.loja_ofertas = [];
    global.loja_vendido = [];
    global.loja_sel     = 0;
    global.loja_msg     = "";
    global.loja_msg_t   = 0;
    global.loja_t       = 0;
    global.loja_saida   = 0;
}

function loja_disponivel(_i) {
    var it = global.loja_itens[_i];
    switch (it.key) {
        case "vida":   return global.vidas < 3;
        case "reroll": return global.rerolls < 9;
        case "poder":  return global.poder_inicio == "";
        case "gelo":   return !global.inicio_freeze;
        case "lentos": return !global.lentos_prox;
        case "orbes":  return global.orbes_prox < 2;
        case "perdao": return global.perdoes < 9;
    }
    return global.loja_nivel[_i] < it.max;
}

function loja_preco(_i) {
    var it = global.loja_itens[_i];
    return it.base + it.cresce * global.loja_nivel[_i];
}

function loja_sortear() {
    var pool = [];
    for (var i = 0; i < array_length(global.loja_itens); i++) {
        if (loja_disponivel(i)) array_push(pool, i);
    }
    pool = mapa_embaralhar(pool);

    global.loja_ofertas = [];
    global.loja_vendido = [];
    var poderes = 0;
    for (var k = 0; k < array_length(pool); k++) {
        if (array_length(global.loja_ofertas) >= 6) break;
        if (global.loja_itens[pool[k]].key == "poder") {
            if (poderes >= 2) continue;
            poderes++;
        }
        array_push(global.loja_ofertas, pool[k]);
        array_push(global.loja_vendido, false);
    }
}

function loja_aviso(_txt) {
    global.loja_msg   = _txt;
    global.loja_msg_t = 120;
}

function loja_abrir() {
    global.estado   = "loja";
    global.loja_sel = 0;
    global.loja_msg = "";
    global.loja_t     = 0;
    global.loja_saida = 0;
    loja_sortear();
    audio_pause_sound(global.conductor.music);
    audio_sound_gain(global.conductor.music, 1, 0);
}

function loja_fechar() {
    global.fase++;
    global.estado = "revelando";
    musica_entrar_fase(global.fase);           // mesma faixa continua; faixa nova troca o BPM (scr_musica)
    room_restart();
}

function loja_rerollar() {
    if (global.score < LOJA_REROLL_PRECO) { loja_aviso("Not enough points!"); exit; }

    global.score -= LOJA_REROLL_PRECO;
    loja_sortear();
    global.loja_t   = 0.3;
    global.loja_sel = array_length(global.loja_ofertas) + 1;
    sfx(snd_orb, 0.9, 0.03);
    loja_aviso("Cards rerolled!");
}

function loja_comprar(_slot) {
    if (_slot < 0 || _slot >= array_length(global.loja_ofertas)) exit;
    if (global.loja_vendido[_slot]) { loja_aviso("You already bought this item."); exit; }

    var i     = global.loja_ofertas[_slot];
    var it    = global.loja_itens[i];
    var preco = loja_preco(i);
    if (global.score < preco) { loja_aviso("Not enough points!"); exit; }

    global.score -= preco;
    global.loja_vendido[_slot] = true;
    global.loja_nivel[i]++;

    switch (it.key) {
        case "vida":   global.vidas++;                                  break;
        case "reroll": global.rerolls = min(9, global.rerolls + 2);     break;
        case "poder":  global.poder_inicio = it.poder;                  break;
        case "janela": global.conductor.hit_window += 0.02;             break;
        case "mult":   global.pellet_mult += 0.25;                      break;
        case "longos": global.power_bonus++;                            break;
        case "gelo":   global.inicio_freeze = true;                     break;
        case "tempo":  global.tempo_bonus += 10;                        break;
        case "perdao": global.perdoes = min(9, global.perdoes + 3);     break;
        case "lentos": global.lentos_prox = true;                       break;
        case "orbes":  global.orbes_prox++;                             break;
    }
    loja_aviso(it.nome + " purchased!");
}

function loja_step() {
    global.loja_t += min(delta_time / 1000000, 0.1);
    if (global.wipe_m != 0) exit;

    var n  = array_length(global.loja_ofertas);
    var mv = keyboard_check_pressed(vk_right) - keyboard_check_pressed(vk_left);
    global.loja_sel = (global.loja_sel + mv + n + 2) mod (n + 2);

    if (keyboard_check_pressed(vk_up))                                  global.loja_sel = n;
    if (keyboard_check_pressed(vk_down) && global.loja_sel >= n && n > 0) global.loja_sel = 0;

    for (var k = 0; k < n; k++) {
        if (keyboard_check_pressed(ord("1") + k)) {
            global.loja_sel = k;
            loja_comprar(k);
        }
    }

    if (keyboard_check_pressed(ord("R"))) loja_rerollar();

    if (keyboard_check_pressed(vk_enter)) {
        if (global.loja_sel == n)          trans_sair_loja();
        else if (global.loja_sel == n + 1) loja_rerollar();
        else                               loja_comprar(global.loja_sel);
    }

    if (global.loja_msg_t > 0) global.loja_msg_t--;
}

function loja_tx(_x) { return global.loja_ox + _x * global.loja_s; }
function loja_ty(_y) { return global.loja_oy + _y * global.loja_s; }

function loja_texto(_x, _y, _str, _k) {
    draw_text_transformed(loja_tx(_x), loja_ty(_y), _str, _k * global.loja_s, _k * global.loja_s, 0);
}

function loja_texto_ext(_x, _y, _str, _k, _w) {
    draw_text_ext_transformed(loja_tx(_x), loja_ty(_y), _str, -1, _w / _k, _k * global.loja_s, _k * global.loja_s, 0);
}

function loja_ret(_x1, _y1, _x2, _y2, _borda) {
    draw_rectangle(loja_tx(_x1), loja_ty(_y1), loja_tx(_x2), loja_ty(_y2), _borda);
}

function loja_draw() {
    var gw = display_get_gui_width();
    var gh = display_get_gui_height();

    global.loja_s  = min(gw / 1920, gh / 1080);
    global.loja_ox = (gw - 1920 * global.loja_s) * 0.5;
    global.loja_oy = (gh - 1080 * global.loja_s) * 0.5;

    draw_set_alpha(1);
    draw_set_color(c_black);
    draw_rectangle(0, 0, gw, gh, false);
    draw_sprite_ext(Sloja, 0, global.loja_ox, global.loja_oy, global.loja_s, global.loja_s, 0, c_white, 1);

    draw_set_halign(fa_left);
    draw_set_valign(fa_middle);
    draw_set_color(c_yellow);
    loja_texto(70, 80, "SHOP", 5);
    draw_set_color(c_white);
    loja_texto(70, 165, "Stage " + string(global.fase + 1) + " complete", 2.2);
    draw_set_color(c_lime);
    loja_texto(70, 215, "SCORE: " + string(global.score), 2.6);
    draw_set_color(c_gray);
    loja_texto(70, 268, "Arrows: select    ENTER: buy    1-6: buy directly    R: reroll cards", 1.5);

    if (global.loja_msg_t > 0) {
        draw_set_color(c_orange);
        loja_texto(470, 370, global.loja_msg, 2.2);
    } else {
        draw_set_color(c_ltgray);
        loja_texto(470, 370, "What'll it be today, dear?", 2.2);
    }

    var n   = array_length(global.loja_ofertas);
    var sw  = 224;
    var sh  = 468;
    var gap = 18;
    var x0  = 228 + (1465 - (n * sw + (n - 1) * gap)) * 0.5;
    var y0  = 519;

    for (var k = 0; k < n; k++) {

        var ent = tr_back((global.loja_t - 0.45 - k * 0.09) / 0.5);
        var yk  = y0 + (1 - ent) * 220 + power(global.loja_saida, 2) * 320;
        var i       = global.loja_ofertas[k];
        var it      = global.loja_itens[i];
        var vendido = global.loja_vendido[k];
        var preco   = loja_preco(i);
        var pode    = (!vendido && global.score >= preco);
        var sel     = (global.loja_sel == k);
        var cx0     = x0 + k * (sw + gap);
        var cxm     = cx0 + sw * 0.5;

        draw_set_color(sel ? make_color_rgb(80, 72, 10) : make_color_rgb(32, 30, 10));
        loja_ret(cx0, yk, cx0 + sw, yk + sh, false);
        draw_set_color(sel ? c_yellow : make_color_rgb(150, 140, 40));
        loja_ret(cx0, yk, cx0 + sw, yk + sh, true);
        if (sel) loja_ret(cx0 + 3, yk + 3, cx0 + sw - 3, yk + sh - 3, true);

        draw_set_halign(fa_left);
        draw_set_valign(fa_middle);
        draw_set_color(sel ? c_yellow : c_gray);
        loja_texto(cx0 + 12, yk + 22, "[" + string(k + 1) + "]", 1.4);

        var ico = it.icone;
        var isc = 0.85;
        draw_sprite_ext(ico, 0,
                        loja_tx(cxm - sprite_get_width(ico) * 0.5 * isc), loja_ty(yk + 100 - sprite_get_height(ico) * 0.5 * isc),
                        isc * global.loja_s, isc * global.loja_s, 0, vendido ? c_dkgray : c_white, 1);

        draw_set_halign(fa_center);
        draw_set_valign(fa_top);
        draw_set_color(vendido ? c_gray : c_white);
        loja_texto_ext(cxm, yk + 176, it.nome, 1.5, sw - 16);

        draw_set_color(vendido ? c_dkgray : c_ltgray);
        loja_texto_ext(cxm, yk + 244, it.desc, 1.15, sw - 24);

        draw_set_valign(fa_middle);
        if (it.max > 0) {
            draw_set_color(c_aqua);
            loja_texto(cxm, yk + sh - 112, "level " + string(global.loja_nivel[i]) + " / " + string(it.max), 1.3);
        }

        if (vendido) {
            draw_set_color(c_gray);
            loja_texto(cxm, yk + sh - 52, "PURCHASED", 1.7);
        } else {
            draw_set_color(pode ? c_lime : c_red);
            loja_texto(cxm, yk + sh - 52, string(preco) + " pts", 2.1);
        }
    }

    var bw   = 360;
    var bh   = 70;
    var bx   = 1060;
    var by   = 190;
    var bsel = (global.loja_sel == n);
    draw_set_color(bsel ? make_color_rgb(80, 72, 10) : make_color_rgb(32, 30, 10));
    loja_ret(bx, by, bx + bw, by + bh, false);
    draw_set_color(bsel ? c_yellow : make_color_rgb(150, 140, 40));
    loja_ret(bx, by, bx + bw, by + bh, true);
    if (bsel) loja_ret(bx + 3, by + 3, bx + bw - 3, by + bh - 3, true);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_set_color(bsel ? c_yellow : c_white);
    loja_texto(bx + bw * 0.5, by + bh * 0.5, "CONTINUE  >", 2.2);

    var rx    = bx;
    var ry    = 282;
    var rh    = 62;
    var rsel  = (global.loja_sel == n + 1);
    var rpode = (global.score >= LOJA_REROLL_PRECO);
    draw_set_color(rsel ? make_color_rgb(80, 72, 10) : make_color_rgb(32, 30, 10));
    loja_ret(rx, ry, rx + bw, ry + rh, false);
    draw_set_color(rsel ? c_yellow : make_color_rgb(150, 140, 40));
    loja_ret(rx, ry, rx + bw, ry + rh, true);
    if (rsel) loja_ret(rx + 3, ry + 3, rx + bw - 3, ry + rh - 3, true);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_set_color(rpode ? c_white : c_red);
    loja_texto(rx + bw * 0.5, ry + rh * 0.5, "REROLL CARDS  " + string(LOJA_REROLL_PRECO) + " pts", 1.6);

    if (global.loja_saida > 0) {
        draw_set_alpha(global.loja_saida * 0.55);
        draw_set_color(c_black);
        draw_rectangle(0, 0, gw, gh, false);
    }

    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_color(c_white);
    draw_set_alpha(1);
}

function vida_pop(_px, _py) {
    global.vidas--;
    boss_stun_near(_px, _py, 2, 2);
    var jc = fx_cell(_px, _py);
    juice_power(jc[0], jc[1], c_red);
    fx_shake(9);
    with (obj_fantasma_base) {
        if (abs(gx - _px) <= 2 && abs(gy - _py) <= 2) stun = 4;
    }
    if (instance_exists(obj_player)) {
        obj_player.shock_fx = 1;
        obj_player.fx_col   = c_red;
    }
}
