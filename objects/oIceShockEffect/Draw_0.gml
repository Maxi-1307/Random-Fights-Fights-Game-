// Copos de nieve alrededor
if (sprite_exists(sprSnow)) {
    for (var i = 0; i < 8; i++) {
        var _ang = (i * 45) + (timer * 2);
        var _rad = 50 + (sin(timer/10) * 10);
        var _fx = x + lengthdir_x(_rad, _ang);
        var _fy = y + lengthdir_y(_rad, _ang);
        draw_sprite_ext(sprSnow, 0, _fx, _fy, 1, 1, _ang, c_white, 1);
    }
}

// Texto "FROZEN"
if (sprite_exists(sprTextFreeze)) {
    draw_sprite_ext(sprTextFreeze, 0, x, y - 50, 1, 1, 0, c_white, 1);
}