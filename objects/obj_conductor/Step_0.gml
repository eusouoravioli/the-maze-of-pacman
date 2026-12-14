offset = offset_base + global.latencia;

// Navegador: o Chrome/Firefox/Safari bloqueiam o audio ate o jogador clicar ou apertar uma tecla.
// Enquanto bloqueado, o GameMaker deixa o som "tocando" na fila (audio_is_playing devolve true!),
// mas a posicao da faixa nao anda. Por isso o teste correto e: a posicao esta avancando?
// Se nao, na primeira tecla/clique (que libera o audio) a musica e reiniciada do zero.
if (os_browser != browser_not_a_browser && !audio_ok) {
    if (audio_sound_get_track_position(music) > 0.05) {
        audio_ok = true;                       // o audio esta realmente rodando
    } else {
        if (audio_retry > 0) audio_retry--;
        if (audio_retry <= 0
            && (keyboard_check_pressed(vk_anykey) || mouse_check_button_pressed(mb_left))) {
            audio_stop_sound(music);
            music = audio_play_sound(global.musicas[global.musica_atual].snd, 1, true);
            audio_sound_pitch(music, global.vol_pitch);
            beat_index  = -1;
            audio_retry = 30;                  // espera ~0,5 s antes de tentar de novo
        }
    }
}

power_menu_step();

if (global.estado == "calibrando" || global.estado == "titulo") {
    global.vol_pitch = 1;
    audio_sound_pitch(music, 1);
    var cpos = audio_sound_get_track_position(music) - offset;
    beat_phase = frac(cpos / beat_len);
    beat_index = floor(cpos / beat_len);
    flash = max(0, flash - 0.08);
    exit;
}
if (global.choosing || jogo_congelado()) exit;

medidor_step();

var pos = audio_sound_get_track_position(music) - offset;
var b   = floor(pos / beat_len);

if (b < beat_index) beat_index = -1;

if (b != beat_index) {
    beat_index = b;
    with (obj_fantasma_base) event_user(0);
    with (obj_boss) event_user(0);
    power_tick();
    overdrive_tick();
}

beat_phase = frac(pos / beat_len);
flash = max(0, flash - 0.08);
