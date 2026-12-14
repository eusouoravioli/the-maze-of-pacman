#macro TILE 64

#macro HIT_ANTES_EXTRA 0.06

function on_beat() {
    var e = beat_offset();
    var c = global.conductor;
    return (e >= -(c.hit_window + HIT_ANTES_EXTRA)) && (e <= c.hit_window);
}

function acao_periodo() {
    var c   = global.conductor;
    var pos = audio_sound_get_track_position(c.music) - c.offset;
    return floor((pos + c.hit_window + HIT_ANTES_EXTRA) / c.beat_len);
}

#macro GHOST_PONTOS   200
#macro GHOST_SEQ_MS   5000

function ghost_derrotar(_g) {
    if (_g.object_index == obj_boss) { boss_hit(_g); return; }
    if (current_time - global.ghost_seq_t > GHOST_SEQ_MS) global.ghost_seq = 0;
    global.ghost_seq_t = current_time;

    var seq = min(global.ghost_seq, 3);
    var pts = floor(GHOST_PONTOS * power(2, seq) * medidor_mult() * rush_mult() * overdrive_mult() * (synergy_on("eat", "gold") ? 2 : 1) + 0.5);
    global.ghost_seq++;
    global.score += pts;

    var gx_ = _g.x + TILE * 0.5;
    var gy_ = _g.y + TILE * 0.5;
    fx_text(gx_, gy_ - 72, "+" + string(pts), ghost_color(_g.tipo), 1 + 0.15 * seq);
    with (_g) instance_destroy();
}

function place_meeting_grid(_gx, _gy) {
    if (_gx < 0 || _gy < 0 || _gx >= ds_grid_width(global.map) || _gy >= ds_grid_height(global.map)) return true;
    return global.map[# _gx, _gy] == 1;
}

#macro POWER_SLOTS 3

function power_def(_key) {
    var n = array_length(global.power_defs);
    for (var i = 0; i < n; i++) {
        if (global.power_defs[i].key == _key) return global.power_defs[i];
    }
    return undefined;
}

function power_find(_key) {
    for (var i = 0; i < array_length(global.powers); i++) {
        if (global.powers[i].key == _key) return i;
    }
    return -1;
}

function power_has(_key)   { return power_find(_key) >= 0; }
function power_count()     { return array_length(global.powers); }
function power_get(_key) {
    var i = power_find(_key);
    return (i >= 0) ? global.powers[i] : undefined;
}

function power_set(_key, _left = -1) {
    var d = power_def(_key);
    if (is_undefined(d)) return;
    var dur = (_left >= 0) ? _left : d.dur + ((d.tipo == "batidas") ? 3 * global.power_bonus : global.power_bonus);

    var antes = synergy_active_names();

    var i = power_find(_key);
    if (i >= 0) {
        global.powers[i].left = max(global.powers[i].left, dur);
    }
    else {
        if (array_length(global.powers) >= POWER_SLOTS) {
            var pior = 0;
            var pior_r = 999;
            for (var k = 0; k < array_length(global.powers); k++) {
                var dk = power_def(global.powers[k].key);
                var r  = global.powers[k].left / max(1, is_undefined(dk) ? 1 : dk.dur);
                if (r < pior_r) { pior_r = r; pior = k; }
            }
            power_remove_at(pior);
        }
        array_push(global.powers, { key: _key, left: dur });
    }
    if (d.espaco) global.power_sel = _key;

    synergy_announce(antes);
}

function power_remove_at(_i) {
    var era = global.powers[_i].key;
    array_delete(global.powers, _i, 1);

    if (era == "phase" && instance_exists(obj_player)) {
        var l = grid_free_near(obj_player.gx, obj_player.gy);
        obj_player.gx = l[0];
        obj_player.gy = l[1];
    }
}

function power_remove(_key) {
    var i = power_find(_key);
    if (i >= 0) power_remove_at(i);
}

function power_use(_key) {
    var p = power_get(_key);
    if (is_undefined(p)) return;
    p.left--;
    if (p.left <= 0) power_remove(_key);
}

function power_tick() {
    for (var i = array_length(global.powers) - 1; i >= 0; i--) {
        var p = global.powers[i];
        var d = power_def(p.key);
        if (is_undefined(d) || d.tipo != "batidas") continue;
        p.left--;
        if (p.left <= 0) power_remove_at(i);
    }
}

function power_space_list() {
    var l = [];
    for (var i = 0; i < array_length(global.powers); i++) {
        var d = power_def(global.powers[i].key);
        if (!is_undefined(d) && d.espaco) array_push(l, global.powers[i].key);
    }
    return l;
}

function power_space_key() {
    var l = power_space_list();
    if (array_length(l) == 0) { global.power_sel = ""; return ""; }
    if (!power_has(global.power_sel)) global.power_sel = l[0];
    var d = power_def(global.power_sel);
    if (is_undefined(d) || !d.espaco) global.power_sel = l[0];
    return global.power_sel;
}

function power_uses_space() {
    return array_length(power_space_list()) > 0;
}

function power_space_cycle() {
    var l = power_space_list();
    if (array_length(l) < 2) return;
    var cur = power_space_key();
    var idx = 0;
    for (var i = 0; i < array_length(l); i++) if (l[i] == cur) idx = i;
    global.power_sel = l[(idx + 1) mod array_length(l)];
    sfx(snd_move, 0.5, 0.05);
}

function synergies_init() {
    global.synergies = [
        { a: "dash",     b: "phase",  nome: "Wall Breaker",  desc: "Dash goes through walls." },
        { a: "dash",     b: "shock",  nome: "Shock Dash",    desc: "Dash ends with a shockwave." },
        { a: "dash",     b: "eat",    nome: "Rampage",       desc: "Dash goes 5 tiles." },
        { a: "shock",    b: "freeze", nome: "Deep Freeze",   desc: "Stuns and freezes last 4 beats longer." },
        { a: "shield",   b: "freeze", nome: "Cryo Shield",   desc: "A popped shield freezes every ghost." },
        { a: "teleport", b: "shock",  nome: "Blink Blast",   desc: "Teleporting shocks both ends." },
        { a: "magnet",   b: "gold",   nome: "Midas Magnet",  desc: "Magnet range grows to 5 tiles." },
        { a: "eat",      b: "gold",   nome: "Golden Feast",  desc: "Ghosts are worth double." }
    ];
}

function synergy_on(_a, _b) {
    return power_has(_a) && power_has(_b);
}

function synergy_active_names() {
    var l = [];
    for (var i = 0; i < array_length(global.synergies); i++) {
        var s = global.synergies[i];
        if (synergy_on(s.a, s.b)) array_push(l, s.nome);
    }
    return l;
}

function synergy_preview(_key) {
    var l = [];
    for (var i = 0; i < array_length(global.synergies); i++) {
        var s = global.synergies[i];
        var outro = (s.a == _key) ? s.b : ((s.b == _key) ? s.a : "");
        if (outro != "" && power_has(outro) && !power_has(_key)) array_push(l, s.nome);
    }
    return l;
}

function synergy_announce(_antes) {
    var agora = synergy_active_names();
    for (var i = 0; i < array_length(agora); i++) {
        var ja = false;
        for (var k = 0; k < array_length(_antes); k++) if (_antes[k] == agora[i]) ja = true;
        if (ja) continue;
        var pf = fx_player();
        if (!is_undefined(pf)) {
            fx_text(pf[0], pf[1] - 78, "SYNERGY: " + agora[i], c_yellow, 1.1);
            fx_ring(pf[0], pf[1], c_yellow, TILE * 2.2, 0.5, 8);
            fx_burst(pf[0], pf[1], c_yellow, 14, 260, 0.5, 4);
        }
        fx_flash(c_yellow, 0.3);
        sfx(snd_levelup, 0.9, 0.05);
    }
}

function shock_area(_gx, _gy, _r, _beats) {
    with (obj_fantasma_base) {
        if (abs(gx - _gx) <= _r && abs(gy - _gy) <= _r) stun = _beats;
    }
    boss_stun_near(_gx, _gy, _r, 2);
}

function freeze_all(_beats) {
    with (obj_fantasma_base) stun = _beats;
    with (obj_boss) stun = max(stun, 3);
}

function wall_phase(_gx, _gy) {
    var borda = (_gx <= 0 || _gy <= 0 || _gx >= ds_grid_width(global.map) - 1 || _gy >= ds_grid_height(global.map) - 1);
    if (borda) return place_meeting_grid(_gx, _gy);
    return false;
}

function dash_wall(_gx, _gy) {
    return synergy_on("dash", "phase") ? wall_phase(_gx, _gy) : place_meeting_grid(_gx, _gy);
}

function player_wall(_gx, _gy) {
    return power_has("phase") ? wall_phase(_gx, _gy) : place_meeting_grid(_gx, _gy);
}

function player_teleport_target(_px, _py) {
    var w = ds_grid_width(global.map);
    var h = ds_grid_height(global.map);
    for (var tentativa = 0; tentativa < 300; tentativa++) {
        var tx = irandom_range(1, w - 2);
        var ty = irandom_range(1, h - 2);
        if (place_meeting_grid(tx, ty))                  continue;
        if (boss_dist(tx, ty) < 3)                       continue;
        if (boss_zona_em(tx, ty))                        continue;
        if (abs(tx - _px) + abs(ty - _py) < 3)           continue;
        var seguro = true;
        with (obj_fantasma_base) {
            if (abs(gx - tx) + abs(gy - ty) < 4) seguro = false;
        }
        if (seguro) return [tx, ty];
    }
    return undefined;
}

function magnet_radius() {
    return synergy_on("magnet", "gold") ? 5 : 3;
}

function shield_pop(_px, _py) {
    with (obj_fantasma_base) {
        if (abs(gx - _px) <= 2 && abs(gy - _py) <= 2) stun = 4;
    }
    boss_stun_near(_px, _py, 2, 2);
    power_use("shield");
    if (synergy_on("shield", "freeze")) freeze_all(6);
    var jc = fx_cell(_px, _py);
    juice_power(jc[0], jc[1], make_color_rgb(120, 220, 255));
    if (instance_exists(obj_player)) {
        obj_player.shock_fx = 1;
        obj_player.fx_col   = make_color_rgb(120, 220, 255);
    }
}

function ghost_at(_gx, _gy) {
    with (obj_fantasma_base) {
        if (gx == _gx && gy == _gy) return id;
    }
    with (obj_boss) {
        if (_gx >= gx && _gx <= gx + 1 && _gy >= gy && _gy <= gy + 1) return id;
    }
    return noone;
}

function draw_sprite_centered(_spr, _img, _tx, _ty, _scale, _col, _alpha, _angle) {
    if (is_undefined(_scale)) _scale = 1;
    if (is_undefined(_col))   _col   = c_white;
    if (is_undefined(_alpha)) _alpha = 1;
    if (is_undefined(_angle)) _angle = 0;

    var w = sprite_get_width(_spr);
    var h = sprite_get_height(_spr);

    if (_scale < 0) _scale = TILE / max(w, h);

    var cx = (w * 0.5 - sprite_get_xoffset(_spr)) * _scale;
    var cy = (h * 0.5 - sprite_get_yoffset(_spr)) * _scale;

    var rx =  cx * dcos(_angle) + cy * dsin(_angle);
    var ry = -cx * dsin(_angle) + cy * dcos(_angle);

    draw_sprite_ext(_spr, _img, _tx + TILE * 0.5 - rx, _ty + TILE * 0.5 - ry,
                    _scale, _scale, _angle, _col, _alpha);
}

function init_game_globals() {
    if (variable_global_exists("power_defs")) exit;

    global.combo      = 0;
    global.score      = 0;
    global.choosing   = false;
    global.choice_sel = 0;
    global.choice_lock = 0;
    global.powers     = [];
    global.power_sel  = "";

    randomize();
    juice_init();
    calib_init();
    extras_init();
    synergies_init();
    global.choice_idx = [0, 1, 2];

    global.power_defs = [
        { key: "dash",  nome: "Dash",  icone: Sicone_dash,  dur: 3,  tipo: "usos", espaco: true,
          desc: "SPACE on the beat: dash up to 3 tiles in the direction you face, defeating ghosts on the way. 3 uses." },
        { key: "shock", nome: "Shockwave",  icone: Sicone_shock,  dur: 3,  tipo: "usos", espaco: true,
          desc: "SPACE on the beat: stuns ghosts within 2 tiles for 4 beats. 3 uses." },
        { key: "eat",   nome: "Eat Ghosts",  icone: Sicone_eat,  dur: 16, tipo: "batidas", espaco: false,
          desc: "Ghosts flee and you destroy them by walking into their tile. Lasts 16 beats." },

        { key: "shield",   nome: "Shield",  icone: Sicone_shield,  dur: 1,  tipo: "usos", espaco: false,
          desc: "Blocks the next ghost attack and stuns the ghosts nearby. Lasts until used." },
        { key: "teleport", nome: "Teleport",  icone: Sicone_teleport,  dur: 2,  tipo: "usos", espaco: true,
          desc: "SPACE on the beat: jump to a free tile, far from the ghosts. 2 uses." },
        { key: "phase",    nome: "Wall Walk",  icone: Sicone_phase,  dur: 10, tipo: "batidas", espaco: false,
          desc: "Walk through walls (except the map border). Lasts 10 beats." },
        { key: "magnet",   nome: "Magnet",  icone: Sicone_magnet,  dur: 10, tipo: "batidas", espaco: false,
          desc: "Automatically eats the pellets within 3 tiles around you. Lasts 10 beats." },
        { key: "freeze",   nome: "Freeze",  icone: Sicone_freeze,  dur: 2,  tipo: "usos", espaco: true,
          desc: "SPACE on the beat: freezes every ghost on the map for 6 beats. 2 uses." },
        { key: "gold",     nome: "Gold",  icone: Sicone_gold,  dur: 12, tipo: "batidas", espaco: false,
          desc: "Each pellet is worth 30 points instead of 10. Lasts 12 beats." }
    ];
}

function carta_layout() {
    var gw  = display_get_gui_width();
    var gh  = display_get_gui_height();
    var gap = 40;
    var sc  = min((gh * 0.62) / 480, (gw * 0.92 - gap * 2) / (320 * 3));
    var cw  = 320 * sc;
    var ch  = 480 * sc;
    return {
        gap: gap, sc: sc, cw: cw, ch: ch,
        x0: (gw - (cw * 3 + gap * 2)) * 0.5,
        y0: gh * 0.5 - ch * 0.5 + 30
    };
}

function power_menu_sortear() {
    var pool = [];
    for (var k = 0; k < array_length(global.power_defs); k++) array_push(pool, k);
    global.choice_idx = [];
    repeat (3) {
        var r = irandom(array_length(pool) - 1);
        array_push(global.choice_idx, pool[r]);
        array_delete(pool, r, 1);
    }
}

function power_menu_open() {
    global.choosing    = true;
    global.choice_sel  = 0;
    global.choice_lock = 2;
    audio_pause_sound(global.conductor.music);

    power_menu_sortear();

    with (obj_carta) instance_destroy();
    for (var i = 0; i < 3; i++) {
        var c = instance_create_depth(0, 0, -10000, obj_carta);
        c.indice = i;
    }
}

function power_menu_step() {
    if (!global.choosing) exit;

    if (global.choice_lock > 0) { global.choice_lock--; exit; }

    var mv = keyboard_check_pressed(vk_right) - keyboard_check_pressed(vk_left);
    global.choice_sel = (global.choice_sel + mv + 3) mod 3;
    if (mv != 0) sfx(snd_move, 0.5, 0.02);

    if (keyboard_check_pressed(ord("R")) && global.rerolls > 0) {
        global.rerolls--;
        sfx(snd_power, 0.6, 0.04);
        power_menu_sortear();
    }

    var pick = -1;
    if (keyboard_check_pressed(ord("1"))) pick = 0;
    if (keyboard_check_pressed(ord("2"))) pick = 1;
    if (keyboard_check_pressed(ord("3"))) pick = 2;
    if (keyboard_check_pressed(vk_enter)) pick = global.choice_sel;

    if (pick >= 0) {
        power_set(global.power_defs[global.choice_idx[pick]].key);
        sfx(snd_levelup, 0.8, 0);
        fx_flash(c_white, 0.25);
        global.choosing = false;
        with (obj_carta) instance_destroy();
        audio_resume_sound(global.conductor.music);
    }
}

function power_menu_draw() {
    var gw = display_get_gui_width();
    var gh = display_get_gui_height();

    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_color(c_white);
    draw_text_transformed(10, 10, "SCORE: " + string(global.score), 2, 2, 0);
    var extra = "LIVES: " + string(global.vidas);
    if (global.rerolls > 0) extra += "    REROLLS: " + string(global.rerolls);
    if (global.perdoes > 0) extra += "    FORGIVES: " + string(global.perdoes);
    draw_text_transformed(10, 44, extra, 1.5, 1.5, 0);

    draw_set_halign(fa_right);
    draw_set_valign(fa_top);
    var yy     = 10;
    var np     = array_length(global.powers);
    var sel    = power_space_key();
    var nspace = array_length(power_space_list());
    if (np == 0) {
        draw_set_color(c_ltgray);
        draw_text(gw - 10, yy, "Powers: none");
        yy += 22;
    }
    for (var i = 0; i < np; i++) {
        var p  = global.powers[i];
        var pd = power_def(p.key);
        if (is_undefined(pd)) continue;
        var unid = (pd.tipo == "usos") ? ((p.left == 1) ? " use" : " uses") : " beats";
        var txt  = pd.nome + " (" + string(p.left) + unid + ")";
        if (pd.espaco) txt += " [SPACE]";
        var marcado = (pd.espaco && nspace > 1 && p.key == sel);
        if (marcado) txt = "> " + txt;
        draw_set_color(marcado ? c_yellow : c_white);
        draw_text(gw - 10, yy, txt);
        yy += 22;
    }
    for (var s = 0; s < array_length(global.synergies); s++) {
        var sy = global.synergies[s];
        if (!synergy_on(sy.a, sy.b)) continue;
        draw_set_color(c_aqua);
        draw_text(gw - 10, yy, "SYNERGY: " + sy.nome);
        yy += 22;
    }
    if (nspace > 1) {
        draw_set_color(c_gray);
        draw_text(gw - 10, yy, "TAB / Q: switch SPACE power");
    }
    draw_set_color(c_white);

    if (global.choosing) {
        var lay = carta_layout();

        draw_set_alpha(0.75);
        draw_set_color(c_black);
        draw_rectangle(0, 0, gw, gh, false);
        draw_set_alpha(1);

        draw_set_halign(fa_center);
        draw_set_valign(fa_middle);
        draw_set_color(c_white);
        draw_text_transformed(gw * 0.5, gh * 0.08, "CHOOSE A POWER", 2, 2, 0);
        draw_text(gw * 0.5, lay.y0 + lay.ch + 55, "Arrows to choose, ENTER or 1 / 2 / 3 to confirm");
        if (global.rerolls > 0) draw_text(gw * 0.5, lay.y0 + lay.ch + 85, "R: reroll the cards (" + string(global.rerolls) + " rerolls)");
    }

    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_color(c_white);
}

function wall_is(_gx, _gy) {
    if (_gx < 0 || _gy < 0 || _gx >= ds_grid_width(global.map) || _gy >= ds_grid_height(global.map)) return true;
    return global.map[# _gx, _gy] == 1;
}

function draw_wall_piece(_idx, _px, _py) {
    var sc  = TILE / 64;
    var spr = global.paredes_spr[min(global.paleta, array_length(global.paredes_spr) - 1)];
    draw_sprite_part_ext(spr, 0, (_idx mod 4) * 64, (_idx div 4) * 64, 64, 64,
                         _px, _py, sc, sc, c_white, 1);
}

function draw_wall_cell(_gx, _gy) {
    var n = !wall_is(_gx, _gy - 1);
    var e = !wall_is(_gx + 1, _gy);
    var s = !wall_is(_gx, _gy + 1);
    var w = !wall_is(_gx - 1, _gy);
    var px = _gx * TILE;
    var py = _gy * TILE;

    var m = n * 1 + e * 2 + s * 4 + w * 8;
    if (m > 0) draw_wall_piece(m, px, py);

    if (!n && !e && !wall_is(_gx + 1, _gy - 1)) draw_wall_piece(16, px, py);
    if (!e && !s && !wall_is(_gx + 1, _gy + 1)) draw_wall_piece(17, px, py);
    if (!s && !w && !wall_is(_gx - 1, _gy + 1)) draw_wall_piece(18, px, py);
    if (!w && !n && !wall_is(_gx - 1, _gy - 1)) draw_wall_piece(19, px, py);
}

function pellet_eat(_gx, _gy) {
    var n = 0;
    with (obj_pellet) {
        if (gx == _gx && gy == _gy) {
            instance_destroy();
            n++;
        }
    }
    global.score += pellet_value() * n;
    if (n > 0) {
        var jc = fx_cell(_gx, _gy);
        juice_pellet(jc[0], jc[1], n, pellet_value() * n);
    }
    return n;
}

function pellet_value() {
    var base = power_has("gold") ? 30 : 10;
    return floor(base * global.pellet_mult * medidor_mult() * rush_mult() * overdrive_mult() + 0.5);
}

function pellet_eat_area(_gx, _gy, _r) {
    var n = 0;
    with (obj_pellet) {
        if (abs(gx - _gx) <= _r && abs(gy - _gy) <= _r) {
            fx_burst(x + TILE * 0.5, y + TILE * 0.5, c_fuchsia, 4, 130, 0.3, 3);
            instance_destroy();
            n++;
        }
    }
    global.score += pellet_value() * n;
    if (n > 0) {
        var jc = fx_cell(_gx, _gy);
        juice_pellet(jc[0], jc[1], n, pellet_value() * n);
    }
    return n;
}

#macro RITMO_BARRA_ATIVA  true
