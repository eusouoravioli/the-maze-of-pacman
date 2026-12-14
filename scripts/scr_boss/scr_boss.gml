#macro BOSS_HP            6
#macro BOSS_PERIODO       2
#macro BOSS_PERIODO_MEDO  3
#macro BOSS_INV_BATIDAS   5
#macro BOSS_EAT_BATIDAS   20
#macro BOSS_PILULA_VOLTA  14
#macro BOSS_ORBE_VOLTA    26
#macro BOSS_PONTOS_HIT    500
#macro BOSS_PONTOS_FIM    5000

function boss_init() {
    global.boss_on   = false;
    global.boss_hz   = [];
    global.boss_slots = [];
    global.boss_pinv = 0;
}

function fase_boss(_i) {
    var c = fase_cfg(_i);
    return variable_struct_exists(c, "boss") && c.boss;
}

function boss_arena_gerar() {
    var w = ds_grid_width(global.map);
    var h = ds_grid_height(global.map);
    ds_grid_clear(global.map, 0);

    for (var i = 0; i < w; i++) { global.map[# i, 0] = 1; global.map[# i, h - 1] = 1; }
    for (var j = 0; j < h; j++) { global.map[# 0, j] = 1; global.map[# w - 1, j] = 1; }

    var pilares = [[5, 3], [w - 7, 3], [5, h - 5], [w - 7, h - 5], [(w div 2) - 1, (h div 2) - 1]];
    for (var p = 0; p < array_length(pilares); p++) {
        for (var ox = 0; ox < 2; ox++) {
            for (var oy = 0; oy < 2; oy++) global.map[# pilares[p][0] + ox, pilares[p][1] + oy] = 1;
        }
    }
    global.tunel_rows = [];
}

function boss_arena_popular() {
    var w = ds_grid_width(global.map);
    var h = ds_grid_height(global.map);

    var pp = grid_free_near((w div 2) - 1, h - 3);
    instance_create_layer(pp[0] * TILE, pp[1] * TILE, "Instances", obj_player);
    instance_create_layer(((w div 2) - 1) * TILE, 2 * TILE, "Instances", obj_boss);

    global.boss_slots = [];
    var pilulas = [[2, 2], [w - 3, 2], [2, h - 3], [w - 3, h - 3]];
    for (var i = 0; i < array_length(pilulas); i++) {
        array_push(global.boss_slots, { gx: pilulas[i][0], gy: pilulas[i][1], tipo: "pilula", inst: noone, cd: 0 });
    }
    var orbes = [[8, 7], [w - 9, h - 8]];
    for (var k = 0; k < array_length(orbes); k++) {
        array_push(global.boss_slots, { gx: orbes[k][0], gy: orbes[k][1], tipo: "orbe", inst: noone, cd: 0 });
    }
    for (var s = 0; s < array_length(global.boss_slots); s++) boss_slot_criar(global.boss_slots[s]);

    global.boss_hz   = [];
    global.boss_pinv = 0;
}

function boss_slot_criar(_s) {
    _s.inst = instance_create_layer(_s.gx * TILE, _s.gy * TILE, "Instances", (_s.tipo == "pilula") ? obj_pilula : obj_orb);
}

function boss_slots_tick() {
    for (var i = 0; i < array_length(global.boss_slots); i++) {
        var s = global.boss_slots[i];
        if (instance_exists(s.inst)) continue;
        if (instance_exists(obj_player) && obj_player.gx == s.gx && obj_player.gy == s.gy) continue;
        s.cd++;
        if (s.cd >= ((s.tipo == "pilula") ? BOSS_PILULA_VOLTA : BOSS_ORBE_VOLTA)) {
            s.cd = 0;
            boss_slot_criar(s);
            var c = fx_cell(s.gx, s.gy);
            fx_burst(c[0], c[1], (s.tipo == "pilula") ? c_yellow : c_aqua, 8, 160, 0.4, 3);
        }
    }
}

function boss_livre(_ax, _ay) {
    return !place_meeting_grid(_ax, _ay)     && !place_meeting_grid(_ax + 1, _ay)
        && !place_meeting_grid(_ax, _ay + 1) && !place_meeting_grid(_ax + 1, _ay + 1);
}

function boss_dist(_gx, _gy) {
    var d = 999;
    with (obj_boss) {
        var ddx = max(gx - _gx, 0, _gx - (gx + 1));
        var ddy = max(gy - _gy, 0, _gy - (gy + 1));
        d = min(d, max(ddx, ddy));
    }
    return d;
}

function boss_stun_near(_px, _py, _r, _beats) {
    with (obj_boss) {
        var ddx = max(gx - _px, 0, _px - (gx + 1));
        var ddy = max(gy - _py, 0, _py - (gy + 1));
        if (max(ddx, ddy) <= _r) stun = max(stun, _beats);
    }
}

function boss_encosta(_b, _px, _py) {
    var dentro_x = (_px >= _b.gx && _px <= _b.gx + 1);
    var dentro_y = (_py >= _b.gy && _py <= _b.gy + 1);
    return (dentro_x && (_py == _b.gy - 1 || _py == _b.gy + 2)) || (dentro_y && (_px == _b.gx - 1 || _px == _b.gx + 2));
}

function boss_fantasma_em(_ax, _ay) {
    with (obj_fantasma_base) {
        if (gx >= _ax && gx <= _ax + 1 && gy >= _ay && gy <= _ay + 1) return true;
    }
    return false;
}

function boss_passo(_b, _px, _py, _fugir) {
    var w    = ds_grid_width(global.map);
    var h    = ds_grid_height(global.map);
    var dist = ds_grid_create(w, h);
    var fila = ds_queue_create();
    var dxs  = [1, -1, 0, 0];
    var dys  = [0, 0, 1, -1];
    ds_grid_clear(dist, -1);

    for (var ox = -1; ox <= 0; ox++) {
        for (var oy = -1; oy <= 0; oy++) {
            var ax = _px + ox;
            var ay = _py + oy;
            if (!boss_livre(ax, ay)) continue;
            dist[# ax, ay] = 0;
            ds_queue_enqueue(fila, ax, ay);
        }
    }
    while (!ds_queue_empty(fila)) {
        var cx = ds_queue_dequeue(fila);
        var cy = ds_queue_dequeue(fila);
        for (var k = 0; k < 4; k++) {
            var nx = cx + dxs[k];
            var ny = cy + dys[k];
            if (!boss_livre(nx, ny))   continue;
            if (dist[# nx, ny] != -1)  continue;
            dist[# nx, ny] = dist[# cx, cy] + 1;
            ds_queue_enqueue(fila, nx, ny);
        }
    }

    var melhor = [0, 0];
    var atual  = dist[# _b.gx, _b.gy];
    if (atual >= 0) {
        var md = atual;
        for (var k2 = 0; k2 < 4; k2++) {
            var mx = _b.gx + dxs[k2];
            var my = _b.gy + dys[k2];
            if (!boss_livre(mx, my))                                          continue;
            if (_px >= mx && _px <= mx + 1 && _py >= my && _py <= my + 1)     continue;
            if (boss_fantasma_em(mx, my))                                     continue;
            var dd = dist[# mx, my];
            if (dd < 0) continue;
            if (_fugir ? (dd > md) : (dd < md)) {
                md     = dd;
                melhor = [dxs[k2], dys[k2]];
            }
        }
    }

    ds_queue_destroy(fila);
    ds_grid_destroy(dist);
    return melhor;
}

function boss_hurt_player() {
    if (!instance_exists(obj_player)) return;
    if (global.overdrive > 0) return;
    if (global.boss_pinv > 0) return;
    global.boss_pinv = 2;

    var px = obj_player.gx;
    var py = obj_player.gy;
    if (power_has("shield")) { shield_pop(px, py); return; }
    if (global.vidas > 0)         { vida_pop(px, py);   return; }
    with (obj_player) instance_destroy();
}

function boss_hz_add(_tipo, _a, _b, _t) {
    array_push(global.boss_hz, { tipo: _tipo, a: _a, b: _b, t: _t, t0: _t, fire: false, grace: 0, hue: irandom(255) });
}

function boss_hz_cobre(_hz, _gx, _gy) {
    switch (_hz.tipo) {
        case "h":     return (_gy == _hz.a);
        case "v":     return (_gx == _hz.a);
        case "bomba": return (abs(_gx - _hz.a) <= 1 && abs(_gy - _hz.b) <= 1);
    }
    return false;
}

function boss_zona_em(_gx, _gy) {
    for (var i = 0; i < array_length(global.boss_hz); i++) {
        if (boss_hz_cobre(global.boss_hz[i], _gx, _gy)) return true;
    }
    return false;
}

function boss_casa_livre_perto(_cx, _cy, _dmin, _dmax) {
    var w = ds_grid_width(global.map);
    var h = ds_grid_height(global.map);
    repeat (80) {
        var tx = _cx + irandom_range(-_dmax, _dmax);
        var ty = _cy + irandom_range(-_dmax, _dmax);
        if (tx < 1 || ty < 1 || tx > w - 2 || ty > h - 2) continue;
        if (place_meeting_grid(tx, ty))                    continue;
        if (abs(tx - _cx) + abs(ty - _cy) < _dmin)         continue;
        return [tx, ty];
    }
    return [_cx, _cy];
}

function boss_hz_tick() {
    for (var i = 0; i < array_length(global.boss_hz); i++) {
        var hz = global.boss_hz[i];
        if (hz.fire) continue;
        hz.t--;
        if (hz.t <= 0) {
            hz.fire  = true;
            hz.grace = 0.14;
            boss_hz_boom_fx(hz);
        }
    }
}

function boss_hz_step(_dt) {
    for (var i = array_length(global.boss_hz) - 1; i >= 0; i--) {
        var hz = global.boss_hz[i];
        if (!hz.fire) continue;
        hz.grace -= _dt;
        if (hz.grace > 0) continue;
        if (instance_exists(obj_player) && boss_hz_cobre(hz, obj_player.gx, obj_player.gy)) {
            if (power_has("phase")) {
                var cph = fx_cell(obj_player.gx, obj_player.gy);
                fx_text(cph[0], cph[1] - 44, "PHASED!", make_color_rgb(190, 120, 255), 1.0);
                fx_ring(cph[0], cph[1], make_color_rgb(190, 120, 255), TILE * 1.4, 0.4, 6);
            }
            else boss_hurt_player();
        }
        array_delete(global.boss_hz, i, 1);
    }
}

function boss_hz_boom_fx(_hz) {
    var cores = [c_red, c_orange, c_yellow, c_lime, c_aqua, c_fuchsia];
    var w = ds_grid_width(global.map);
    var h = ds_grid_height(global.map);
    for (var ix = 1; ix < w - 1; ix++) {
        for (var iy = 1; iy < h - 1; iy++) {
            if (place_meeting_grid(ix, iy) || !boss_hz_cobre(_hz, ix, iy)) continue;
            if (irandom(2) != 0) continue;
            var c = fx_cell(ix, iy);
            fx_burst(c[0], c[1], cores[irandom(array_length(cores) - 1)], 3, 220, 0.45, 4);
        }
    }
    fx_shake(5);
    sfx(snd_boom, 0.8, 0.05);
}

function boss_hz_draw() {
    var w  = ds_grid_width(global.map);
    var h  = ds_grid_height(global.map);
    var pl = power(1 - global.conductor.beat_phase, 3);

    for (var i = 0; i < array_length(global.boss_hz); i++) {
        var hz  = global.boss_hz[i];
        var urg = 1 - clamp(hz.t / hz.t0, 0, 1);
        for (var ix = 1; ix < w - 1; ix++) {
            for (var iy = 1; iy < h - 1; iy++) {
                if (place_meeting_grid(ix, iy) || !boss_hz_cobre(hz, ix, iy)) continue;
                var px = ix * TILE;
                var py = iy * TILE;
                if (hz.fire) {
                    draw_set_alpha(0.8);
                    draw_set_color(c_white);
                    draw_rectangle(px, py, px + TILE, py + TILE, false);
                } else {
                    var cor = make_color_hsv((hz.hue + ix * 9 + iy * 9 + current_time * 0.15) mod 256, 200, 255);
                    draw_set_alpha(0.16 + 0.30 * urg + 0.14 * pl);
                    draw_set_color(cor);
                    draw_rectangle(px + 2, py + 2, px + TILE - 2, py + TILE - 2, false);
                    if (hz.t <= 1) {
                        draw_set_alpha(0.55 + 0.45 * pl);
                        draw_set_color(c_red);
                        draw_rectangle(px + 3, py + 3, px + TILE - 3, py + TILE - 3, true);
                        draw_rectangle(px + 4, py + 4, px + TILE - 4, py + TILE - 4, true);
                    }
                }
            }
        }
    }
    draw_set_alpha(1);
    draw_set_color(c_white);
}

function boss_fase(_b) {
    var r = _b.hp / BOSS_HP;
    return (r <= 0.34) ? 3 : ((r <= 0.67) ? 2 : 1);
}

function boss_atacar(_b) {
    if (!instance_exists(obj_player)) return;
    var p  = obj_player;
    var ph = boss_fase(_b);
    var t  = (ph == 1) ? 4 : 3;
    _b.atk_n++;

    var c = [_b.x + TILE, _b.y + TILE];

    if (ph >= 2 && _b.atk_n mod 3 == 0 && instance_number(obj_fantasma_base) < 3) {
        boss_invocar(_b);
        return;
    }

    if (irandom(99) < 55) {

        boss_hz_add("h", p.gy, 0, t);
        boss_hz_add("v", p.gx, 0, t);
        if (ph == 3) {
            var q = boss_casa_livre_perto(p.gx, p.gy, 4, 7);
            boss_hz_add("h", q[1], 0, t + 1);
            boss_hz_add("v", q[0], 0, t + 1);
        }
        fx_text(c[0], c[1] - 100, "CROSS!", c_yellow, 1.1);
    } else {

        var n = (ph == 1) ? 3 : ((ph == 2) ? 4 : 5);
        boss_hz_add("bomba", p.gx, p.gy, t);
        repeat (n - 1) {
            var q2 = boss_casa_livre_perto(p.gx, p.gy, 2, 6);
            boss_hz_add("bomba", q2[0], q2[1], t);
        }
        fx_text(c[0], c[1] - 100, "BOMBS!", c_orange, 1.1);
    }

    _b.cast = 1;
    fx_burst(c[0], c[1], c_fuchsia, 12, 260, 0.5, 4);
    fx_shake(3);
    sfx(snd_boss_aviso, 0.7, 0.03);
}

function boss_invocar(_b) {
    var tipos  = [obj_fantasma_vermelho, obj_fantasma_azul, obj_fantasma_rosa];
    var feitos = 0;
    repeat (60) {
        if (feitos >= 2 || instance_number(obj_fantasma_base) >= 3) break;
        var tx = _b.gx + irandom_range(-1, 2);
        var ty = _b.gy + irandom_range(-1, 2);
        if (tx >= _b.gx && tx <= _b.gx + 1 && ty >= _b.gy && ty <= _b.gy + 1) continue;
        if (place_meeting_grid(tx, ty)) continue;
        if (instance_exists(obj_player) && tx == obj_player.gx && ty == obj_player.gy) continue;
        if (ghost_at(tx, ty) != noone) continue;

        var m = instance_create_layer(tx * TILE, ty * TILE, "Instances", tipos[irandom(array_length(tipos) - 1)]);
        m.period = 2 + m.period_extra;
        m.stun   = 2;
        var c = fx_cell(tx, ty);
        fx_burst(c[0], c[1], ghost_color(m.tipo), 12, 240, 0.45, 4);
        fx_ring(c[0], c[1], ghost_color(m.tipo), TILE * 1.1, 0.4, 6);
        feitos++;
    }
    _b.cast = 1;
    fx_text(_b.x + TILE, _b.y - 20, "MINIONS!", c_fuchsia, 1.1);
    fx_shake(4);
    sfx(snd_boss_aviso, 0.7, 0.03);
}

function boss_hit(_b) {
    if (_b.dying) return;
    var cx = _b.x + TILE;
    var cy = _b.y + TILE;

    if (_b.inv > 0) {
        fx_text(cx, cy - 90, "ARMORED!", c_aqua, 1.0);
        fx_burst(cx, cy, c_aqua, 8, 200, 0.3, 3);
        fx_shake(2);
        sfx(snd_miss, 0.5, 0.03);
        return;
    }

    _b.hp--;
    _b.inv       = BOSS_INV_BATIDAS;
    _b.stun      = 1;
    _b.flash_hit = 1;
    var pts_hit = BOSS_PONTOS_HIT * (power_has("gold") ? 3 : 1) * (synergy_on("eat", "gold") ? 2 : 1);
    global.score += pts_hit;

    var cores = [c_red, c_orange, c_yellow, c_lime, c_aqua, c_fuchsia];
    for (var i = 0; i < array_length(cores); i++) fx_burst(cx, cy, cores[i], 9, 400, 0.7, 5);
    fx_ring(cx, cy, c_white,  TILE * 3.0, 0.5, 10);
    fx_ring(cx, cy, c_yellow, TILE * 2.0, 0.4, 8);
    fx_text(cx, cy - 90, "-1", c_red, 1.8);
    fx_text(cx, cy - 130, "+" + string(pts_hit), c_yellow, 1.0);
    fx_flash(c_white, 0.7);
    fx_shake(12);
    fx_zoom(1);
    sfx(snd_ghost, 1, 0.02);
    sfx(snd_boom, 0.7, 0.04);

    if (_b.hp <= 0) boss_morrer(_b);
}

function boss_dash_hit(_b) {
    if (_b.dying) return;
    if (power_eat_ativo() || _b.stun > 0) {
        boss_hit(_b);
    }
    else {
        var cx = _b.x + TILE;
        var cy = _b.y + TILE;
        fx_text(cx, cy - 90, "STUN IT FIRST!", c_aqua, 1.0);
        fx_burst(cx, cy, c_white, 6, 180, 0.3, 3);
        fx_shake(3);
        sfx(snd_miss, 0.5, 0.03);
    }
}

function boss_morrer(_b) {
    _b.dying = true;
    _b.die_t = 0;
    global.boss_hz = [];
    with (obj_fantasma_base) instance_destroy();
    fx_flash(c_white, 1);
    fx_shake(16);
    fx_zoom(1);
}

function boss_vitoria(_b) {
    var cx = _b.x + TILE;
    var cy = _b.y + TILE;
    var cores = [c_red, c_orange, c_yellow, c_lime, c_aqua, c_fuchsia, c_white];
    for (var i = 0; i < array_length(cores); i++) fx_burst(cx, cy, cores[i], 14, 560, 1.0, 6);
    fx_ring(cx, cy, c_white,  TILE * 7, 0.9, 16);
    fx_ring(cx, cy, c_yellow, TILE * 5, 0.7, 12);
    fx_ring(cx, cy, c_fuchsia, TILE * 3, 0.5, 8);
    fx_flash(c_white, 1);
    fx_shake(16);
    fx_zoom(1);
    sfx(snd_boom, 1, 0);
    sfx(snd_levelup, 1, 0);
    if (global.estado == "jogando") {
        global.score += BOSS_PONTOS_FIM;
        global.estado = "venceu";
    }
}

function juice_pilula(_cx, _cy) {
    fx_burst(_cx, _cy, c_yellow, 22, 340, 0.6, 5);
    fx_burst(_cx, _cy, c_white, 8, 220, 0.4, 3);
    fx_ring(_cx, _cy, c_yellow, TILE * 2.2, 0.5, 8);
    fx_flash(c_aqua, 0.4);
    fx_shake(5);
    fx_text(_cx, _cy - 50, "HUNT THE BOSS!", c_aqua, 1.1);
    sfx(snd_orb, 1, 0);
}

function boss_step(_dt) {
    boss_hz_step(_dt);
}

function boss_hud() {
    var gw = display_get_gui_width();
    var b  = instance_find(obj_boss, 0);
    var hp = (b != noone) ? b.hp : 0;

    draw_set_halign(fa_center);
    draw_set_valign(fa_top);
    draw_set_color(make_color_hsv((current_time * 0.1) mod 256, 150, 255));
    draw_text_transformed(gw * 0.5, 8, "BOSS   PRISMA", 2, 2, 0);

    var sw    = 46;
    var gap   = 6;
    var total = BOSS_HP * (sw + gap) - gap;
    var x0    = gw * 0.5 - total * 0.5;
    var pl    = power(1 - global.conductor.beat_phase, 3);
    for (var i = 0; i < BOSS_HP; i++) {
        var xx = x0 + i * (sw + gap);
        if (i < hp) {
            draw_set_color(make_color_hsv((i * 40 + current_time * 0.1) mod 256, 200, 255));
            draw_rectangle(xx, 50 - 2 * pl, xx + sw, 72, false);
        } else {
            draw_set_color(c_dkgray);
            draw_rectangle(xx, 50, xx + sw, 72, false);
        }
        draw_set_color(c_white);
        draw_rectangle(xx, 50, xx + sw, 72, true);
    }
    draw_set_halign(fa_left);
    draw_set_color(c_white);
}
