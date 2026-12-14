var dt = min(delta_time / 1000000, 0.1);
global.fase_banner = max(0, global.fase_banner - dt);
fx_update(dt);
trans_step(dt);

if (global.estado == "jogando" && !global.choosing && keyboard_check_pressed(ord("C"))) calib_abrir();

if (global.estado == "jogando") {
    if (!instance_exists(obj_player)) {
        global.estado = "perdeu";
    }
    else if (!global.choosing) {
        if (global.boss_on) {
            boss_step(dt);
        }
        else {
            global.fase_tempo += dt;
            extras_step(dt);
            if (global.fase_tempo >= FASE_SEGUNDOS) {
                if (global.fase < global.fases_total - 1) {
                    fase_concluida();
                } else {
                    global.estado = "venceu";
                }
            }
        }
    }
}
else if (global.estado == "loja") {
    loja_step();
}
else if (global.estado == "titulo") {
    titulo_step();
}
else if (global.estado == "tutorial") {
    tutorial_step();
}
else if (global.estado == "calibrando") {
    calib_step();
}
else if ((global.estado == "perdeu" || global.estado == "venceu") && keyboard_check_pressed(ord("R"))) {
    audio_stop_all();
    game_restart();
}
