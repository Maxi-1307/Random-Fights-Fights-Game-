// =========================================================================
// oPlayer - Draw
// =========================================================================

if (estado_muerte && respawn_timer > 0) {
    var _cam_x = camera_get_view_x(view_camera[0]);
    var _cam_y = camera_get_view_y(view_camera[0]);
    var _cam_w = camera_get_view_w(view_camera[0]);
    var _cam_h = camera_get_view_h(view_camera[0]);

    var _segundos = ceil(respawn_timer / 60);

    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_set_color(c_white);
    draw_set_font(-1);

    draw_text_transformed(
        _cam_x + _cam_w / 2,
        _cam_y + _cam_h / 2,
        string(_segundos),
        4, 4, 0
    );

    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    exit;
}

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

draw_set_color(c_white);
draw_set_font(-1);
draw_text(10, 10, "HP: " + string(round(hp)) + "/" + string(round(max_hp)));
draw_text(10, 30, "Vidas: " + string(vidas));