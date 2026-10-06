// =========================================================================
// oGraze - Draw
// =========================================================================
if (flash_timer > 0) {
    var _alpha = flash_timer / flash_max;      // 1 → 0
    var _scale = 1 + (1 - _alpha) * 0.4;       // crece un poco al desvanecerse
    draw_sprite_ext(sprGraze, 0, x, y, _scale, _scale, 0, c_white, _alpha);
}