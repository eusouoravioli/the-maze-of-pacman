dup = false;
if (instance_number(obj_game) > 1) {
    dup = true;
    instance_destroy();
    exit;
}
persistent = true;
depth = 50;

init_game_globals();
global.score       = 0;
global.estado      = "jogando";
global.fase        = 0;
global.fase_tempo  = 0;
global.fase_banner = 0;
global.powers      = [];
global.power_sel   = "";
global.choosing    = false;
global.combo       = 0;
global.map         = ds_grid_create(1, 1);
fases_init();
boss_init();
loja_init();
trans_init();
medidor_init();
calib_init();
titulo_init();
tutorial_init();
if (!global.titulo_visto) global.estado = "titulo";
else if (!global.cal_feita) calib_abrir();
