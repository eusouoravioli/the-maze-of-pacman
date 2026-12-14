if (dup) exit;
var s  = global.jx_shake * JUICE_TREMOR;
var ox = (s > 0) ? random_range(-s, s) : 0;
var oy = (s > 0) ? random_range(-s, s) : 0;
var z  = 1 + 0.018 * global.jx_zoom;
var cx = room_width  * 0.5;
var cy = room_height * 0.5;
matrix_set(matrix_world, matrix_build(ox + cx * (1 - z), oy + cy * (1 - z), 0, 0, 0, 0, z, z, 1));
