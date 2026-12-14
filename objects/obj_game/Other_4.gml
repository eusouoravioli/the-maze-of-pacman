global.fase_score_ini = global.score;
juice_reset();
extras_reset();

global.fase_tempo  = -global.tempo_bonus;
global.fase_banner = 2.5;
var cfg = fase_cfg(global.fase);
global.boss_on = fase_boss(global.fase);
global.paleta = global.fase;

if (ds_exists(global.map, ds_type_grid)) ds_grid_destroy(global.map);
var w = room_width div TILE;
var h = room_height div TILE;
global.map = ds_grid_create(w, h);
ds_grid_clear(global.map, 0);

if (global.boss_on) {

    boss_arena_gerar();
    mapa_pintar_tiles();
    boss_arena_popular();
    fx_flash(c_fuchsia, 0.6);
    fx_shake(6);
    sfx(snd_boss_aviso, 1, 0);
}
else if (room == RoomProc) {

    mapa_gerar(cfg);
    mapa_pintar_tiles();
    mapa_popular(cfg);
}
else {

    global.tunel_rows = [];

    for (var i = 0; i < w; i++) { global.map[# i, 0] = 1; global.map[# i, h-1] = 1; }
    for (var j = 0; j < h; j++) { global.map[# 0, j] = 1; global.map[# w-1, j] = 1; }

    var camadas = layer_get_all();
    for (var k = 0; k < array_length(camadas); k++) {
        var tm = layer_tilemap_get_id(camadas[k]);
        if (tm == -1) continue;
        if (tilemap_get_tileset(tm) != Tparedes_linhas) continue;

        for (var i = 0; i < w; i++) {
            for (var j = 0; j < h; j++) {
                var td = tilemap_get_at_pixel(tm, i * TILE + TILE * 0.5, j * TILE + TILE * 0.5);
                if (td > 0) global.map[# i, j] = 1;
            }
        }
        layer_set_visible(camadas[k], false);
    }
}

var livres = 0;
for (var i = 0; i < w; i++) for (var j = 0; j < h; j++) if (global.map[# i, j] == 0) livres++;
show_debug_message("stage " + string(global.fase + 1) + ": free tiles = " + string(livres) + ", tunnels on rows " + string(global.tunel_rows));

with (obj_fantasma_base) period = cfg.periodo + period_extra + (global.lentos_prox ? 1 : 0);
global.lentos_prox = false;
global.orbes_prox  = 0;

if (global.poder_inicio != "" && power_count() < POWER_SLOTS) {
    power_set(global.poder_inicio);
    global.poder_inicio = "";
}
if (global.inicio_freeze) {
    with (obj_fantasma_base) stun = 8;
    global.inicio_freeze = false;
}
