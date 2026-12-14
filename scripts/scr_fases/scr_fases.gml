#macro FASE_SEGUNDOS 45

function fases_init() {

    global.fases_cfg = [

        { fantasmas: [obj_fantasma_vermelho, obj_fantasma_laranja],
          periodo: 2, tuneis_min: 1, tuneis_max: 2, loops: 0.18 },

        { fantasmas: [obj_fantasma_vermelho, obj_fantasma_verde, obj_fantasma_rosa],
          periodo: 2, tuneis_min: 2, tuneis_max: 2, loops: 0.12 },

        { fantasmas: [obj_fantasma_vermelho, obj_fantasma_azul, obj_fantasma_rosa, obj_fantasma_roxo],
          periodo: 2, tuneis_min: 2, tuneis_max: 3, loops: 0.06 },

        { fantasmas: [obj_fantasma_vermelho, obj_fantasma_laranja, obj_fantasma_verde, obj_fantasma_azul],
          periodo: 2, tuneis_min: 1, tuneis_max: 2, loops: 0.10 },

        { fantasmas: [obj_fantasma_vermelho, obj_fantasma_rosa, obj_fantasma_azul, obj_fantasma_verde, obj_fantasma_roxo],
          periodo: 2, tuneis_min: 2, tuneis_max: 3, loops: 0.06 },

        { fantasmas: [obj_fantasma_vermelho, obj_fantasma_laranja, obj_fantasma_verde, obj_fantasma_rosa, obj_fantasma_azul, obj_fantasma_roxo],
          periodo: 2, tuneis_min: 2, tuneis_max: 3, loops: 0.04 },

        { boss: true, fantasmas: [],
          periodo: 2, tuneis_min: 0, tuneis_max: 0, loops: 0 }
    ];
    global.fases_total = array_length(global.fases_cfg);

    global.paredes_spr = [Sparedes_linhas, Sparedes_f2, Sparedes_f3, Sparedes_f4,       Sparedes_f5,    Sparedes_f6,    Sparedes_f6];

    global.paredes_cor = [make_color_rgb(110, 120, 255), make_color_rgb(90, 220, 110),  make_color_rgb(150, 90, 230),
                          make_color_rgb(235, 115, 85),  make_color_rgb(200, 90, 230),  make_color_rgb(235, 60, 105),  make_color_rgb(255, 90, 200)];
    global.paleta = 0;
    global.tunel_rows  = [];
}

function fase_cfg(_i) {
    return global.fases_cfg[clamp(_i, 0, array_length(global.fases_cfg) - 1)];
}

function grid_free_near(_x, _y) {
    var w = ds_grid_width(global.map);
    var h = ds_grid_height(global.map);
    _x = clamp(_x, 0, w - 1);
    _y = clamp(_y, 0, h - 1);
    if (!place_meeting_grid(_x, _y)) return [_x, _y];

    for (var r = 1; r < max(w, h); r++) {
        for (var ox = -r; ox <= r; ox++) {
            for (var oy = -r; oy <= r; oy++) {
                if (max(abs(ox), abs(oy)) != r) continue;
                if (!place_meeting_grid(_x + ox, _y + oy)) return [_x + ox, _y + oy];
            }
        }
    }
    return [_x, _y];
}

function grid_ahead(_x, _y, _dx, _dy, _n) {
    var cx = _x;
    var cy = _y;
    repeat (_n) {
        var nb = grid_neighbor(cx, cy, _dx, _dy);
        if (place_meeting_grid(nb[0], nb[1])) break;
        cx = nb[0];
        cy = nb[1];
    }
    return [cx, cy];
}

function ghost_pick_step(_gx, _gy, _tx, _ty, _flee) {
    var w    = ds_grid_width(global.map);
    var h    = ds_grid_height(global.map);
    var dist = ds_grid_create(w, h);
    var fila = ds_queue_create();
    var dxs  = [1, -1, 0, 0];
    var dys  = [0, 0, 1, -1];

    ds_grid_clear(dist, -1);
    dist[# _tx, _ty] = 0;
    ds_queue_enqueue(fila, _tx, _ty);
    while (!ds_queue_empty(fila)) {
        var cx = ds_queue_dequeue(fila);
        var cy = ds_queue_dequeue(fila);
        for (var k = 0; k < 4; k++) {
            var nb = grid_neighbor(cx, cy, dxs[k], dys[k]);
            var nx = nb[0];
            var ny = nb[1];
            if (place_meeting_grid(nx, ny)) continue;
            if (dist[# nx, ny] != -1)       continue;
            dist[# nx, ny] = dist[# cx, cy] + 1;
            ds_queue_enqueue(fila, nx, ny);
        }
    }

    var melhor   = [0, 0];
    var melhor_d = _flee ? -1 : 999999;
    for (var k = 0; k < 4; k++) {
        var nb2 = grid_neighbor(_gx, _gy, dxs[k], dys[k]);
        var tx  = nb2[0];
        var ty  = nb2[1];
        if (place_meeting_grid(tx, ty))                                         continue;
        if (instance_exists(obj_player) && tx == obj_player.gx && ty == obj_player.gy) continue;
        if (ghost_at(tx, ty) != noone)                                          continue;
        var d = dist[# tx, ty];
        if (d < 0)                                                              continue;
        if (_flee ? (d > melhor_d) : (d < melhor_d)) {
            melhor_d = d;
            melhor   = [dxs[k], dys[k]];
        }
    }

    ds_queue_destroy(fila);
    ds_grid_destroy(dist);
    return melhor;
}
