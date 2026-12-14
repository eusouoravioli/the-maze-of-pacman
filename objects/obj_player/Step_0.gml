if (!global.choosing && !jogo_congelado()) {
    var dx = keyboard_check_pressed(vk_right) - keyboard_check_pressed(vk_left);
    var dy = keyboard_check_pressed(vk_down)  - keyboard_check_pressed(vk_up);
    if (dx != 0) dy = 0;

    if (dx != 0 || dy != 0) { facing_x = dx; facing_y = dy; }

    if (keyboard_check_pressed(vk_tab) || keyboard_check_pressed(ord("Q"))) power_space_cycle();

    var pk  = power_space_key();
    var use = keyboard_check_pressed(vk_space) && pk != "";

    var periodo = acao_periodo();
    if ((dx != 0 || dy != 0 || use) && acao_ult != periodo) {
        acao_ult = periodo;

        if (on_beat()) {
            var ogx = gx;
            var ogy = gy;
            if (use) {
                if (pk == "dash") {
                    var steps = 0;
                    repeat (synergy_on("dash", "eat") ? 5 : 3) {
                        var nbd = grid_neighbor(gx, gy, facing_x, facing_y);
                        var tx  = nbd[0];
                        var ty  = nbd[1];
                        if (dash_wall(tx, ty)) break;

                        var alvo = ghost_at(tx, ty);
                        if (alvo != noone && alvo.object_index == obj_boss) { boss_dash_hit(alvo); steps++; break; }
                        if (alvo != noone) ghost_derrotar(alvo);

                        gx = tx;
                        gy = ty;
                        if (nbd[2]) tunnel_visual(id, facing_x, facing_y);
                        pellet_eat(gx, gy);
                        fruta_comer(gx, gy);
                        var jcd = fx_cell(gx, gy);
                        fx_burst(jcd[0], jcd[1], c_yellow, 5, 160, 0.4, 4);
                        steps++;
                    }
                    if (steps > 0) {
                        power_use("dash");
                        if (synergy_on("dash", "shock")) { shock_area(gx, gy, 2, 4); shock_fx = 1; fx_col = c_aqua; }
                        var jcd2 = fx_cell(gx, gy);
                        juice_power(jcd2[0], jcd2[1], c_yellow);
                    }
                }
                else if (pk == "shock") {
                    shock_area(gx, gy, 2, synergy_on("shock", "freeze") ? 8 : 4);
                    shock_fx = 1;
                    fx_col   = c_aqua;
                    power_use("shock");
                    var jcs = fx_cell(gx, gy);
                    juice_power(jcs[0], jcs[1], c_aqua);
                }
                else if (pk == "teleport") {

                    var destino = player_teleport_target(gx, gy);
                    if (!is_undefined(destino)) {
                        if (synergy_on("teleport", "shock")) shock_area(gx, gy, 2, 4);
                        var jt0 = fx_cell(gx, gy);
                        fx_burst(jt0[0], jt0[1], c_fuchsia, 18, 300, 0.5, 4);
                        gx = destino[0];
                        gy = destino[1];
                        x  = gx * TILE;
                        y  = gy * TILE;
                        shock_fx = 1;
                        fx_col   = c_fuchsia;
                        if (synergy_on("teleport", "shock")) shock_area(gx, gy, 2, 4);
                        power_use("teleport");
                        var jt1 = fx_cell(gx, gy);
                        juice_power(jt1[0], jt1[1], c_fuchsia);
                    }
                }
                else if (pk == "freeze") {

                    freeze_all(synergy_on("shock", "freeze") ? 10 : 6);
                    shock_fx = 1;
                    fx_col   = c_white;
                    power_use("freeze");
                    var jcf = fx_cell(gx, gy);
                    juice_power(jcf[0], jcf[1], make_color_rgb(170, 235, 255));
                }
            }
            else {
                var nbm = grid_neighbor(gx, gy, dx, dy);
                var nx  = nbm[0];
                var ny  = nbm[1];
                var g   = ghost_at(nx, ny);

                if (g != noone) {
                    if (g.object_index == obj_boss) {
                        if (power_eat_ativo()) boss_hit(g);
                    }
                    else if (power_eat_ativo() && !player_wall(nx, ny)) {
                        ghost_derrotar(g);
                        gx = nx;
                        gy = ny;
                        if (nbm[2]) tunnel_visual(id, dx, dy);
                    }

                }
                else if (!player_wall(nx, ny)) {
                    gx = nx;
                    gy = ny;
                    if (nbm[2]) tunnel_visual(id, dx, dy);
                }
            }

            var moved = (gx != ogx || gy != ogy);
            var jcell = fx_cell(gx, gy);
            if (use) {
                squash = max(squash, 0.8);
            }
            else if (moved) {
                squash = 1;
                var jold = fx_cell(ogx, ogy);
                fx_dust(jold[0], jold[1], facing_x, facing_y);
                sfx(snd_move, 0.5, 0.03);
            }
            else {
                squash = -0.6;
                fx_shake(1.5);
                sfx(snd_move, 0.3, 0.03);
            }
            juice_acerto(jcell[0], jcell[1], beat_offset());

            medidor_acerto();
            global.conductor.flash     = 1;
            global.conductor.flash_col = c_lime;
        } else {
            medidor_erro();
            var jmiss = fx_cell(gx, gy);
            juice_miss(jmiss[0], jmiss[1], beat_offset());
            wobble = 1;
            global.conductor.flash     = 1;
            global.conductor.flash_col = c_red;
        }
    }
}

pellet_eat(gx, gy);
fruta_comer(gx, gy);

if (power_has("magnet")) pellet_eat_area(gx, gy, magnet_radius());

shock_fx = max(0, shock_fx - 0.06);
squash   *= 0.75;
wobble    = max(0, wobble - 0.05);

x = lerp(x, gx * TILE, 0.35);
y = lerp(y, gy * TILE, 0.35);
