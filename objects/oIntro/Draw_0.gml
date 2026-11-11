// ==========================================
// oIntro - DRAW
// ==========================================
draw_set_font(NumericFont);
draw_set_halign(fa_center);

if (fade_alpha > 0) {
    draw_set_alpha(fade_alpha);
    draw_set_color(c_black);
    draw_rectangle(0, 0, room_width, room_height, false);
    draw_set_alpha(1);
}

// Cartas (FASE 2 y SOLO si hay jugadores)
if (fase == 2 && cantidad > 0) {
    for (var i = 0; i < cantidad; i++) {
        var _p = jugadores[i];
        
        // SEGURIDAD EXTREMA: Si no hay datos, saltar
        if (!variable_struct_exists(_p, "datos")) continue;
        if (_p.datos == noone) continue;
        if (!variable_struct_exists(_p.datos, "color_ui")) continue;
        
        var _datos = _p.datos;
        var _card_w = 100;
        var _card_h = 120;
        
        draw_set_color(c_dkgray);
        draw_rectangle(_p.pos_x - _card_w/2, _p.pos_y - _card_h/2, _p.pos_x + _card_w/2, _p.pos_y + _card_h/2, false);
        
        draw_set_color(_datos.color_ui);
        draw_rectangle(_p.pos_x - _card_w/2, _p.pos_y - _card_h/2, _p.pos_x + _card_w/2, _p.pos_y + _card_h/2, true);
        
        draw_set_color(c_white);
        draw_text_transformed(_p.pos_x, _p.pos_y - 40, string_upper(_datos.nombre), 0.8, 0.8, 0);
        
        draw_sprite_ext(sprFireworkFaces, _datos.icono_index, _p.pos_x, _p.pos_y + 10, 1.5, 1.5, 0, c_white, _p.alpha);
    }
}

// Countdown (Fase 3 y 4)
if (fase == 3 || fase == 4) {
    var _count = 3 - floor(timer / 60);
    var _cam_x = camera_get_view_x(view_camera[0]);
    var _cam_y = camera_get_view_y(view_camera[0]);
    var _cam_w = camera_get_view_width(view_camera[0]);
    var _cam_h = camera_get_view_height(view_camera[0]);
    
    if (_count > 0 && fase == 3) {
        draw_set_color(c_white);
        draw_text_transformed(_cam_x + _cam_w/2 + (oPlayer.image_index * 10), _cam_y + _cam_h/2, string(_count), 1, 1, 0);
    } else {
        draw_set_color(c_red);
        draw_text_transformed(_cam_x + _cam_w/2 + (oPlayer.image_index * 10), _cam_y + _cam_h/2, "FIGHT!", 1, 1, 0);
    }
}

draw_set_halign(fa_left);