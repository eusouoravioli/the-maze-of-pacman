if (global.choosing) exit;

var alcance = (global.boss_on && power_has("magnet")) ? magnet_radius() : 0;
if (instance_exists(obj_player) && abs(obj_player.gx - gx) <= alcance && abs(obj_player.gy - gy) <= alcance) {
    juice_orb(x + TILE * 0.5, y + TILE * 0.5);
    power_menu_open();
    instance_destroy();
}
else if (irandom(30) == 0) {
    juice_orb_sparkle(x + TILE * 0.5, y + TILE * 0.5);
}
