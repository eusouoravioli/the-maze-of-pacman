#macro TILE_PAREDE 20

function grid_neighbor(_gx, _gy, _dx, _dy) {
    var w  = ds_grid_width(global.map);
    var h  = ds_grid_height(global.map);
    var nx = _gx + _dx;
    var ny = _gy + _dy;
    var passou = false;

    if (nx < 0)       { nx = w - 1; passou = true; }
    else if (nx >= w) { nx = 0;     passou = true; }
    if (ny < 0)       { ny = h - 1; passou = true; }
    else if (ny >= h) { ny = 0;     passou = true; }

    return [nx, ny, passou];
}

function grid_touching(_ax, _ay, _bx, _by) {
    if (abs(_ax - _bx) + abs(_ay - _by) == 1) return true;

    var w = ds_grid_width(global.map);
    if (_ay == _by && abs(_ax - _bx) == w - 1) {
        return !place_meeting_grid(_ax, _ay) && !place_meeting_grid(_bx, _by);
    }
    return false;
}

function tunnel_visual(_inst, _dx, _dy) {
    _inst.x = _inst.gx * TILE - _dx * TILE;
    _inst.y = _inst.gy * TILE - _dy * TILE;
}

function mapa_embaralhar(_arr) {
    var a = _arr;
    for (var i = array_length(a) - 1; i > 0; i--) {
        var j = irandom(i);
        var tmp = a[i];
        a[i] = a[j];
        a[j] = tmp;
    }
    return a;
}

function mapa_grau(_cx, _cy) {
    var x0 = 2 * _cx + 1;
    var y0 = 2 * _cy + 1;
    var n  = 0;
    if (global.map[# x0 + 1, y0] == 0) n++;
    if (global.map[# x0 - 1, y0] == 0) n++;
    if (global.map[# x0, y0 + 1] == 0) n++;
    if (global.map[# x0, y0 - 1] == 0) n++;
    return n;
}

function mapa_gerar(_cfg) {
    var w   = ds_grid_width(global.map);
    var h   = ds_grid_height(global.map);
    var ccx = (w div 2) div 2;
    var ccy = (h - 2) div 2;
    var dxs = [1, -1, 0, 0];
    var dys = [0, 0, 1, -1];

    ds_grid_clear(global.map, 1);
    for (var cy = 0; cy < ccy; cy++) {
        for (var cx = 0; cx < ccx; cx++) {
            global.map[# 2 * cx + 1, 2 * cy + 1] = 0;
        }
    }

    var quer = irandom_range(_cfg.tuneis_min, _cfg.tuneis_max);
    var cand = [];
    for (var r = 3; r <= h - 5; r += 2) array_push(cand, r);
    cand = mapa_embaralhar(cand);

    var tun = [];
    for (var i = 0; i < array_length(cand); i++) {
        if (array_length(tun) >= quer) break;
        var ok = true;
        for (var t = 0; t < array_length(tun); t++) {
            if (abs(cand[i] - tun[t]) < 4) ok = false;
        }
        if (ok) array_push(tun, cand[i]);
    }
    for (var t2 = 0; t2 < array_length(tun); t2++) global.map[# 0, tun[t2]] = 0;
    global.tunel_rows = tun;

    var vis = array_create(ccx * ccy, false);
    var pil_x = [];
    var pil_y = [];
    var sx = irandom(ccx - 1);
    var sy = irandom(ccy - 1);
    vis[sy * ccx + sx] = true;
    array_push(pil_x, sx);
    array_push(pil_y, sy);

    while (array_length(pil_x) > 0) {
        var topo = array_length(pil_x) - 1;
        var ax   = pil_x[topo];
        var ay   = pil_y[topo];

        var opts = [];
        for (var k = 0; k < 4; k++) {
            var bx = ax + dxs[k];
            var by = ay + dys[k];
            if (bx < 0 || by < 0 || bx >= ccx || by >= ccy) continue;
            if (vis[by * ccx + bx]) continue;
            array_push(opts, k);
        }

        if (array_length(opts) == 0) {
            array_pop(pil_x);
            array_pop(pil_y);
            continue;
        }

        var esc = opts[irandom(array_length(opts) - 1)];
        global.map[# 2 * ax + 1 + dxs[esc], 2 * ay + 1 + dys[esc]] = 0;
        var cxn = ax + dxs[esc];
        var cyn = ay + dys[esc];
        vis[cyn * ccx + cxn] = true;
        array_push(pil_x, cxn);
        array_push(pil_y, cyn);
    }

    var ponte_x = 2 * (ccx - 1) + 2;
    var pontes  = 0;
    for (var cy2 = 0; cy2 < ccy; cy2++) {
        if (random(1) < 0.55) {
            global.map[# ponte_x, 2 * cy2 + 1] = 0;
            pontes++;
        }
    }
    if (pontes < 2) {
        var linhas = [];
        for (var q = 0; q < ccy; q++) array_push(linhas, q);
        linhas = mapa_embaralhar(linhas);
        global.map[# ponte_x, 2 * linhas[0] + 1] = 0;
        global.map[# ponte_x, 2 * linhas[1] + 1] = 0;
    }

    for (var passada = 0; passada < 50; passada++) {
        var mudou  = false;
        var ordem  = [];
        for (var n = 0; n < ccx * ccy; n++) array_push(ordem, n);
        ordem = mapa_embaralhar(ordem);

        for (var o = 0; o < array_length(ordem); o++) {
            var dcx = ordem[o] mod ccx;
            var dcy = ordem[o] div ccx;
            if (mapa_grau(dcx, dcy) > 1) continue;

            var fechadas = [];
            for (var k2 = 0; k2 < 4; k2++) {
                var ex = 2 * dcx + 1 + dxs[k2];
                var ey = 2 * dcy + 1 + dys[k2];
                if (global.map[# ex, ey] == 0)          continue;
                if (k2 == 1 && dcx == 0)                continue;
                if (k2 == 3 && dcy == 0)                continue;
                if (k2 == 2 && dcy == ccy - 1)          continue;
                array_push(fechadas, k2);
            }
            if (array_length(fechadas) == 0) continue;

            var pref = [];
            for (var m = 0; m < array_length(fechadas); m++) {
                var vx = dcx + dxs[fechadas[m]];
                var vy = dcy + dys[fechadas[m]];
                if (vx >= 0 && vy >= 0 && vx < ccx && vy < ccy && mapa_grau(vx, vy) <= 1) array_push(pref, fechadas[m]);
            }
            var lista = (array_length(pref) > 0) ? pref : fechadas;
            var kk    = lista[irandom(array_length(lista) - 1)];
            global.map[# 2 * dcx + 1 + dxs[kk], 2 * dcy + 1 + dys[kk]] = 0;
            mudou = true;
        }
        if (!mudou) break;
    }

    for (var lcy = 0; lcy < ccy; lcy++) {
        for (var lcx = 0; lcx < ccx; lcx++) {
            for (var lk = 0; lk < 3; lk += 2) {
                if (lk == 2 && lcy == ccy - 1) continue;
                var lx = 2 * lcx + 1 + dxs[lk];
                var ly = 2 * lcy + 1 + dys[lk];
                if (global.map[# lx, ly] == 1 && random(1) < _cfg.loops) global.map[# lx, ly] = 0;
            }
        }
    }

    for (var yy = 0; yy < h; yy++) {
        for (var xx = 0; xx < w div 2; xx++) {
            global.map[# w - 1 - xx, yy] = global.map[# xx, yy];
        }
    }
}

function mapa_pintar_tiles() {
    var lay = layer_get_id("Paredes");
    if (lay == -1) exit;
    var tm = layer_tilemap_get_id(lay);
    if (tm == -1) exit;

    var w = ds_grid_width(global.map);
    var h = ds_grid_height(global.map);
    for (var i = 0; i < w; i++) {
        for (var j = 0; j < h; j++) {
            tilemap_set(tm, (global.map[# i, j] == 1) ? TILE_PAREDE : 0, i, j);
        }
    }
    layer_set_visible(lay, false);
}

function mapa_popular(_cfg) {
    var w = ds_grid_width(global.map);
    var h = ds_grid_height(global.map);
    var ocupado = ds_grid_create(w, h);
    ds_grid_clear(ocupado, 0);

    var pp = grid_free_near((w div 2) - 2, h - 3);
    ocupado[# pp[0], pp[1]] = 1;
    instance_create_layer(pp[0] * TILE, pp[1] * TILE, "Instances", obj_player);

    var vagas = [[1, 1], [w - 2, 1], [(w div 2) - 2, 1], [w - 2, 7], [1, 7], [(w div 2) + 1, 1]];
    var nf = array_length(_cfg.fantasmas);
    for (var i = 0; i < nf; i++) {
        var v  = vagas[min(i, array_length(vagas) - 1)];
        var fp = grid_free_near(v[0], v[1]);
        ocupado[# fp[0], fp[1]] = 1;
        instance_create_layer(fp[0] * TILE, fp[1] * TILE, "Instances", _cfg.fantasmas[i]);
    }

    var pares = 1 + global.orbes_prox;
    for (var pr = 0; pr < pares; pr++) {
        var ox = 3;
        var oy = 3;
        for (var tent = 0; tent < 12; tent++) {
            ox = 2 * irandom_range(1, 4) + 1;
            oy = 2 * irandom_range(1, 5) + 1;
            if (ocupado[# ox, oy] == 0) break;
        }
        var orbs = [[ox, oy], [w - 1 - ox, oy]];
        for (var o = 0; o < 2; o++) {
            var op = grid_free_near(orbs[o][0], orbs[o][1]);
            ocupado[# op[0], op[1]] = 1;
            instance_create_layer(op[0] * TILE, op[1] * TILE, "Instances", obj_orb);
        }
    }

    for (var gi = 1; gi < w - 1; gi++) {
        for (var gj = 1; gj < h - 1; gj++) {
            if (place_meeting_grid(gi, gj)) continue;
            if (ocupado[# gi, gj] == 1)     continue;
            instance_create_layer(gi * TILE, gj * TILE, "Instances", obj_pellet);
        }
    }

    ds_grid_destroy(ocupado);
}
