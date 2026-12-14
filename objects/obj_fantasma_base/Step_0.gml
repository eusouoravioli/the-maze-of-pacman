x = lerp(x, gx * TILE, 0.35);
y = lerp(y, gy * TILE, 0.35);

if      (dir_x > 0) sprite_index = spr_dir[0];
else if (dir_x < 0) sprite_index = spr_dir[1];
else if (dir_y < 0) sprite_index = spr_dir[2];
else                sprite_index = spr_dir[3];
