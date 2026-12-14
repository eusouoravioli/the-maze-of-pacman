if (dying) exit;
if (!instance_exists(obj_player)) exit;

global.boss_pinv = max(0, global.boss_pinv - 1);
if (inv > 0) inv--;
boss_slots_tick();
boss_hz_tick();

var medo = power_eat_ativo();

if (!medo && stun <= 0) {
    atk_cd--;
    if (atk_cd <= 0) {
        boss_atacar(id);
        var ph = boss_fase(id);
        atk_cd = (ph == 1) ? irandom_range(7, 9) : ((ph == 2) ? irandom_range(5, 7) : irandom_range(4, 5));
    }
}

if (stun > 0) { stun--; exit; }
beat_counter++;
if (beat_counter mod (medo ? BOSS_PERIODO_MEDO : BOSS_PERIODO) != 0) exit;

var px = obj_player.gx;
var py = obj_player.gy;

if (!medo && boss_encosta(id, px, py)) {
    boss_hurt_player();
    exit;
}

var d = boss_passo(id, px, py, medo);
gx += d[0];
gy += d[1];
