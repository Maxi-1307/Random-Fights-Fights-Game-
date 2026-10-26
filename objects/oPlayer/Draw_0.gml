// =========================================================================
// oPlayer - Draw
// =========================================================================

if (estado_muerte && respawn_timer > 0) {
    var _cam_x = camera_get_view_x(view_camera[0]);
    var _cam_y = camera_get_view_y(view_camera[0]);
    var _cam_w = camera_get_view_width(view_camera[0]);
    var _cam_h = camera_get_view_height(view_camera[0]);
    var _segundos = ceil(respawn_timer / 60);

    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_set_color(c_white);
    draw_set_font(-1);
    draw_text_transformed(_cam_x + _cam_w/2, _cam_y + _cam_h/2, string(_segundos), 4, 4, 0);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    exit;
}

var _hud_color = datos_personaje.color_prueba;
var _off_x = variable_struct_exists(datos_personaje, "offset_flecha_x") ? datos_personaje.offset_flecha_x : 0;
var _off_y = variable_struct_exists(datos_personaje, "offset_flecha_y") ? datos_personaje.offset_flecha_y : -49;
var _flecha_x = x + (_off_x * image_xscale);
var _flecha_y = y + _off_y + (sin(current_time / 250) * 1.5);

if (state == ESTADO.OMEGA_POWERUP
    || state == ESTADO.OMEGA_JARONA
    || state == ESTADO.OMEGA_DEFLECT) {

    var _spr_base = -1;
    var _spr_ovl  = -1;

    if (state == ESTADO.OMEGA_POWERUP) {
        _spr_base = datos_personaje.omega_spr_powerup;
        _spr_ovl  = datos_personaje.omega_ovl_powerup;
    } else if (state == ESTADO.OMEGA_JARONA) {
        _spr_base = datos_personaje.omega_spr_jarona;
        _spr_ovl  = datos_personaje.omega_ovl_jarona;
    } else {
        _spr_base = datos_personaje.omega_spr_deflect;
        _spr_ovl  = datos_personaje.omega_ovl_deflect;
    }

    var _alpha_max = datos_personaje.omega_trail_alpha_max;
    var _hue_vel   = datos_personaje.omega_hue_velocidad;

    for (var _i = omega_trail_count - 1; _i >= 0; _i--) {
        var _a = _alpha_max * (1 - (_i / omega_trail_count));
        if (_a <= 0.02) continue;

        var _hue = ((current_time / _hue_vel) + (_i * 25)) mod 255;
        var _col = make_colour_hsv(_hue, 255, 255);

        draw_sprite_ext(_spr_base, 0, omega_trail_x[_i], omega_trail_y[_i],
                        image_xscale, image_yscale, 0, c_white, _a);
        draw_sprite_ext(_spr_ovl, 0, omega_trail_x[_i], omega_trail_y[_i],
                        image_xscale, image_yscale, 0, _col, _a);
    }

    var _hue_main = (current_time / _hue_vel) mod 255;
    var _col_main = make_colour_hsv(_hue_main, 255, 255);

    draw_sprite_ext(_spr_ovl, image_index, x, y, image_xscale, image_yscale, 0, _col_main, 1);
    gpu_set_fog(true, c_white, 0, 1);
    draw_sprite_ext(_spr_base, image_index, x, y, image_xscale, image_yscale, 0, c_white, 1);
    gpu_set_fog(false, c_white, 0, 1);
}
else {
    var _frame_fijo = image_index; 
    var _spr_fijo   = sprite_index; 
    
    // BORDE BLANCO MAGIA
    if (variable_instance_exists(id, "magia_activa_timer") && magia_activa_timer > 0) {
        gpu_set_fog(true, c_white, 0, 1);
        draw_sprite_ext(_spr_fijo, _frame_fijo, x - 2, y, image_xscale, image_yscale, 0, c_white, 1);
        draw_sprite_ext(_spr_fijo, _frame_fijo, x + 2, y, image_xscale, image_yscale, 0, c_white, 1);
        draw_sprite_ext(_spr_fijo, _frame_fijo, x, y - 2, image_xscale, image_yscale, 0, c_white, 1);
        draw_sprite_ext(_spr_fijo, _frame_fijo, x, y + 2, image_xscale, image_yscale, 0, c_white, 1);
        gpu_set_fog(false, c_white, 0, 1);
    }
    
    // BORDE DE COLOR (Habilidad V)
    if (variable_instance_exists(id, "habilidad_v_activa") && habilidad_v_activa) {
        var _col_borde = datos_personaje.color_prueba;
        gpu_set_fog(true, _col_borde, 0, 1);
        draw_sprite_ext(_spr_fijo, _frame_fijo, x - 2, y, image_xscale, image_yscale, 0, _col_borde, 1);
        draw_sprite_ext(_spr_fijo, _frame_fijo, x + 2, y, image_xscale, image_yscale, 0, _col_borde, 1);
        draw_sprite_ext(_spr_fijo, _frame_fijo, x, y - 2, image_xscale, image_yscale, 0, _col_borde, 1);
        draw_sprite_ext(_spr_fijo, _frame_fijo, x, y + 2, image_xscale, image_yscale, 0, _col_borde, 1);
        gpu_set_fog(false, c_white, 0, 1);
    }
    
    // TRAIL MULTICOLOR DE FLOWERY
     if (state == ESTADO.HABILIDAD && datos_personaje.habilidad_tipo == HABILIDAD.FLOWERY_RUSH && flowery_fase == 1) {
        for (var _i = array_length(flowery_trail_x) - 1; _i >= 0; _i--) {
            var _alpha = 1 - (_i / array_length(flowery_trail_x));
            var _col = make_colour_hsv((current_time / 5 + _i * 20) mod 255, 255, 255);
            draw_sprite_ext(datos_personaje.habilidad_anim, 0, flowery_trail_x[_i], flowery_trail_y[_i], image_xscale, image_yscale, 0, _col, _alpha * 0.6);
        }
    }
    
    // SPRITE NORMAL
    if (flash_timer > 0 && (flash_timer div 3) mod 2 == 0) {
        gpu_set_fog(true, c_white, 0, 1);
        draw_sprite_ext(_spr_fijo, _frame_fijo, x, y, image_xscale, image_yscale, 0, c_white, 1);
        gpu_set_fog(false, c_white, 0, 1);
    } else {
        draw_sprite_ext(_spr_fijo, _frame_fijo, x, y, image_xscale, image_yscale, 0, c_white, 1);
    }
}

var _heart_index = clamp(3 - vidas, 0, 2);
draw_sprite_ext(sprPlayerArrow, _heart_index, _flecha_x, _flecha_y, 0.6, 0.6, 0, _hud_color, 1);

draw_set_halign(fa_center);
draw_set_valign(fa_bottom);
draw_set_color(c_black);
draw_set_font(NumericFont);
draw_text_transformed(_flecha_x + 1, _flecha_y - 6, "P" + string(player_index), 0.2, 0.2, 0);

draw_set_halign(fa_left);
draw_set_valign(fa_top);
draw_set_color(c_white);
draw_set_font(-1);
draw_text(10, 10, "HP: " + string(round(hp)) + "/" + string(round(max_hp)));
draw_text(10, 30, "Vidas: " + string(vidas));