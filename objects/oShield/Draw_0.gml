// =========================================================================
// oShield - Draw
// =========================================================================

if (flash_timer > 0 && (flash_timer div 3) mod 2 == 0) {
    gpu_set_fog(true, c_white, 0, 1);
    draw_self();
    gpu_set_fog(false, c_white, 0, 1);
} else {
    draw_self();
}

// Barra de HP del escudo
var _bar_w = sprite_width;
var _bar_h = 4;
var _bar_x = x - (_bar_w / 2);
var _bar_y = y - (sprite_height / 2) - 8;

draw_rectangle_color(_bar_x, _bar_y, _bar_x + _bar_w, _bar_y + _bar_h,
                    c_black, c_black, c_black, c_black, false);

var _pct = clamp(hp / hp_max, 0, 1);
draw_rectangle_color(_bar_x, _bar_y, _bar_x + (_bar_w * _pct), _bar_y + _bar_h,
                    c_aqua, c_aqua, c_blue, c_blue, false);