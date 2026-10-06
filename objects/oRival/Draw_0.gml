// =========================================================================
// oRival - Draw
// =========================================================================

if (estado_muerte) exit;

var _hud_color = datos_personaje.color_prueba;

var _off_x = variable_struct_exists(datos_personaje, "offset_flecha_x") ? datos_personaje.offset_flecha_x : 0;
var _off_y = variable_struct_exists(datos_personaje, "offset_flecha_y") ? datos_personaje.offset_flecha_y : -49;

var _flecha_x = x + (_off_x * image_xscale);
var _flecha_y = y + _off_y + (sin(current_time / 250) * 1.5);

if (flash_timer > 0 && (flash_timer div 3) mod 2 == 0) {
    gpu_set_fog(true, c_white, 0, 1);
    draw_self();
    gpu_set_fog(false, c_white, 0, 1);
} else {
    draw_self();
}

var _heart_index = clamp(3 - vidas, 0, 2);

draw_sprite_ext(sprPlayerArrow, _heart_index, _flecha_x, _flecha_y, 0.6, 0.6, 0, _hud_color, 1);

draw_set_halign(fa_center);
draw_set_valign(fa_bottom);
draw_set_color(c_black);
draw_set_font(NumericFont);

var _texto_p = "P" + string(player_index);
draw_text_transformed(_flecha_x + 1, _flecha_y - 6, _texto_p, 0.2, 0.2, 0);

draw_set_halign(fa_left);
draw_set_valign(fa_top);

// Barra de HP sobre el rival
var _bar_w = 32;
var _bar_h = 4;
var _bar_x = x - (_bar_w / 2);
var _bar_y = y - 35;

draw_rectangle_color(_bar_x, _bar_y, _bar_x + _bar_w, _bar_y + _bar_h, c_black, c_black, c_black, c_black, false);

var _hp_percent = max(0, hp / max_hp);
var _color_bar = c_lime;

draw_rectangle_color(_bar_x, _bar_y, _bar_x + (_bar_w * _hp_percent), _bar_y + _bar_h, _color_bar, _color_bar, c_green, c_green, false);