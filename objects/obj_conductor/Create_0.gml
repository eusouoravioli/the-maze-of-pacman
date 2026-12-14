if (instance_number(obj_conductor) > 1) {
    instance_destroy();
    exit;
}
persistent = true;

musica_init();                      // lista de faixas e qual toca em cada fase (scr_musica)
bpm        = global.musicas[0].bpm;     // a fase 1 comeca na faixa 0 (os outros BPMs entram a cada fase)
beat_len   = 60 / bpm;
offset_base = global.musicas[0].off;
offset      = offset_base;
hit_window = 0.10;
beat_index = -1;
beat_phase = 0;

lead_beats = 4;
flash      = 0;
flash_col  = c_white;

init_game_globals();

music = audio_play_sound(global.musicas[0].snd, 1, true);
audio_ok    = (os_browser == browser_not_a_browser);   // no navegador, so vale depois do 1o clique/tecla
audio_retry = 0;
global.conductor = id;
