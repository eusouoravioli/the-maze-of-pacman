// ============================================================================
//  MUSICAS DAS FASES
//  Cada faixa tem o seu andamento. "bpm" e o PULSO do jogo (uma batida = um passo), que nao e
//  necessariamente o BPM do DAW. Todas as faixas foram cortadas para:
//    - a 1a batida ficar em 0,000 s (por isso "off" e 0)
//    - durar um numero exato de batidas (o loop nao escorrega)
//  Se trocar um arquivo de audio, e so refazer esse corte e ajustar "bpm" e "off" aqui.
//
//    faixa             arquivo             pulso      batida      batidas
//    0 primeira        snd_music           76,67 BPM  0,783 s     120
//    1 segunda         snd_music_f2        65    BPM  0,923 s      98
//    2 terceira        snd_music_f3        75    BPM  0,800 s     112
//    3 chefe           snd_music_boss      80    BPM  0,750 s     120
// ============================================================================

function musica_init() {
    global.musicas = [
        { nome: "primeira", snd: snd_music,      bpm: 115 * 2 / 3, off: 0 },
        { nome: "segunda",  snd: snd_music_f2,   bpm: 65,          off: 0 },
        { nome: "terceira", snd: snd_music_f3,   bpm: 75,          off: 0 },
        { nome: "chefe",    snd: snd_music_boss, bpm: 80,          off: 0 }
    ];

    // Qual faixa toca em cada fase (a lista tem uma entrada por fase: as 6 normais e o chefe).
    // Os numeros sao posicoes da lista de cima. Fases sem faixa propria repetem as outras em ciclo.
    //                      fase: 1  2  3  4  5  6  chefe
    global.musica_fase  = [        0, 1, 2, 0, 1, 2, 3 ];
    global.musica_atual = 0;
}

// Qual faixa toca nesta fase
function musica_da_fase(_fase) {
    return global.musica_fase[clamp(_fase, 0, array_length(global.musica_fase) - 1)];
}

// Passa o maestro para o andamento da faixa _idx (sem mexer no que esta tocando)
function musica_ajustar_maestro(_idx) {
    var c = global.conductor;
    var m = global.musicas[_idx];
    c.bpm         = m.bpm;
    c.beat_len    = 60 / m.bpm;
    c.offset_base = m.off;
    c.beat_index  = -1;
}

// Troca a faixa: para a que esta tocando, comeca a nova do zero e ajusta o BPM
function musica_tocar(_idx) {
    var c = global.conductor;
    audio_stop_sound(c.music);
    c.music = audio_play_sound(global.musicas[_idx].snd, 1, true);
    audio_sound_pitch(c.music, global.vol_pitch);          // mantem a aceleracao do volume
    musica_ajustar_maestro(_idx);
    global.musica_atual = _idx;
}

// Chamada ao sair da loja: a fase nova usa a mesma faixa (continua de onde parou) ou outra (troca).
// Em os dois casos a musica volta com fade-in.
function musica_entrar_fase(_fase) {
    var idx = musica_da_fase(_fase);
    if (idx != global.musica_atual) musica_tocar(idx);
    else                            audio_resume_sound(global.conductor.music);
    audio_sound_gain(global.conductor.music, 0, 0);
    audio_sound_gain(global.conductor.music, 1, 900);
}
