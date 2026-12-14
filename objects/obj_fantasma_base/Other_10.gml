if (!instance_exists(obj_player)) exit;

if (stun > 0) { stun--; exit; }

beat_counter++;
if (beat_counter mod period != 0) exit;

var px    = obj_player.gx;
var py    = obj_player.gy;
var fugir = power_eat_ativo();
var gw    = ds_grid_width(global.map);
var gh    = ds_grid_height(global.map);

if (!fugir && grid_touching(px, py, gx, gy)) {
    dir_x = sign(px - gx);
    dir_y = sign(py - gy);
    if (abs(px - gx) > 1) { dir_x = -dir_x; }
    if (power_has("shield")) {
        shield_pop(px, py);
        exit;
    }
    if (global.vidas > 0) {
        vida_pop(px, py);
        exit;
    }
    with (obj_player) instance_destroy();
    exit;
}

if (tipo == "roxo") {
    var sx = sign(px - gx);
    var sy = sign(py - gy);
    if (fugir) { sx = -sx; sy = -sy; }
    var opcoes = (abs(px - gx) >= abs(py - gy)) ? [[sx, 0], [0, sy]] : [[0, sy], [sx, 0]];
    for (var o = 0; o < 2; o++) {
        var mx = opcoes[o][0];
        var my = opcoes[o][1];
        if (mx == 0 && my == 0) continue;
        var nx = gx + mx;
        var ny = gy + my;
        if (nx < 0 || ny < 0 || nx >= gw || ny >= gh) continue;
        if (nx == px && ny == py)                     continue;
        if (ghost_at(nx, ny) != noone)                continue;
        gx = nx;
        gy = ny;
        dir_x = mx;
        dir_y = my;
        break;
    }
    exit;
}

var passos = 1;
if (tipo == "verde") {
    if (fugir) {
        aviso = false;
    } else {
        acao++;
        if (acao mod 3 == 2) { aviso = true; exit; }
        aviso = false;
        if (acao mod 3 == 0) passos = 2;
    }
}

var tx = px;
var ty = py;
if (!fugir) {
    switch (tipo) {
        case "rosa": {
            if (abs(px - gx) + abs(py - gy) > 2) {
                var frente = grid_ahead(px, py, obj_player.facing_x, obj_player.facing_y, 4);
                tx = frente[0];
                ty = frente[1];
            }
            break;
        }
        case "azul": {
            var vm = instance_find(obj_fantasma_vermelho, 0);
            if (vm != noone) {
                var pvx = px + obj_player.facing_x * 2;
                var pvy = py + obj_player.facing_y * 2;
                tx = pvx * 2 - vm.gx;
                ty = pvy * 2 - vm.gy;
            }
            break;
        }
        case "laranja": {
            if (abs(px - gx) + abs(py - gy) <= 6) {
                tx = home_x;
                ty = home_y;
            }
            break;
        }
    }
    var livre = grid_free_near(tx, ty);
    tx = livre[0];
    ty = livre[1];
    if (tx == gx && ty == gy) exit;
}

repeat (passos) {
    var passo = ghost_pick_step(gx, gy, tx, ty, fugir);
    if (passo[0] == 0 && passo[1] == 0) break;
    var nbg = grid_neighbor(gx, gy, passo[0], passo[1]);
    gx = nbg[0];
    gy = nbg[1];
    if (nbg[2]) tunnel_visual(id, passo[0], passo[1]);
    dir_x = passo[0];
    dir_y = passo[1];
}
