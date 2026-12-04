// ==========================================
// oIntro - DRAW
// ==========================================
draw_set_font(NumericFont);
draw_set_halign(fa_center);
draw_set_valign(fa_middle);

// Coordenadas de la cámara
var _cam_x = camera_get_view_x(view_camera[0]);
var _cam_y = camera_get_view_y(view_camera[0]);
var _cam_w = camera_get_view_width(view_camera[0]);
var _cam_h = camera_get_view_height(view_camera[0]);

// ==========================================
// FADE IN negro (cubre toda la vista)
// ==========================================
if (fade_alpha > 0) {
    draw_set_alpha(fade_alpha);
    draw_set_color(c_black);
    draw_rectangle(_cam_x, _cam_y, _cam_x + _cam_w, _cam_y + _cam_h, false);
    draw_set_alpha(1);
}

// ==========================================
// CARTAS DE PRESENTACIÓN (fases 2, 3, 4)
// ==========================================
if (fase >= 2 && fase <= 4) {
	draw_set_font(MainFont);
	draw_set_halign(fa_left);
	draw_set_valign(fa_top);
    for (var i = 0; i < cantidad; i++) {
        var _j = jugadores[i];

        if (_j.carta_alpha <= 0.01) continue;
        if (!variable_struct_exists(_j, "datos")) continue;
        if (_j.datos == noone) continue;

        var _datos = _j.datos;

        // [FIX] Sumar _cam_x y _cam_y para dibujar en coordenadas de pantalla
        var _x = _cam_x + _j.carta_x;
        var _y = _cam_y + _j.carta_y;

        // -------- CARTA (sprTextbox) --------
        if (sprite_exists(sprTextbox)) {
            draw_sprite_ext(sprTextbox, 0,
                _x, _y,
                CARTA_ESCALA_X, CARTA_ESCALA_Y,
                0, c_white, _j.carta_alpha);
        }

        // -------- P# --------
        if (_j.p_alpha > 0.01) {
            draw_set_color(c_white);
            draw_set_alpha(_j.p_alpha);
            draw_text_transformed(_cam_x + _j.p_x, _cam_y + _j.p_y,
                "P" + string(_j.indice + 1),
                P_ESCALA, P_ESCALA, 0);
        }

        // -------- NOMBRE --------
        if (_j.nombre_alpha > 0.01) {
            draw_set_color(c_white);
            draw_set_alpha(_j.nombre_alpha);
            draw_text_transformed(_cam_x + _j.nombre_x, _cam_y + _j.nombre_y,
                string_upper(_datos.nombre),
                NOMBRE_ESCALA, NOMBRE_ESCALA, 0);
        }

        // -------- SPRITE DEL PERSONAJE --------
        if (_j.spr_alpha > 0.01) {
            var _spr_carta = -1;
            if (variable_struct_exists(_datos, "sprite_card") && _datos.sprite_card != -1 && sprite_exists(_datos.sprite_card)) {
                _spr_carta = _datos.sprite_card;
            } else {
                _spr_carta = _datos.sprite_idle;
            }

            if (sprite_exists(_spr_carta)) {
                draw_sprite_ext(_spr_carta, 0,
                    _cam_x + _j.spr_x, _cam_y + _j.spr_y,
                    SPRITE_CARTA_ESCALA, SPRITE_CARTA_ESCALA,
                    0, c_white, _j.spr_alpha);
            }
        }

    }
}
draw_set_alpha(1);
draw_set_halign(fa_center);
draw_set_valign(fa_middle);
draw_set_font(NumericFont);
// ==========================================
// COUNTDOWN 3, 2, 1 / FIGHT! (fases 5 y 6)
// ==========================================
if (fase == 5 || fase == 6) {
    if (fase == 5) {
        var _count = 3 - floor(timer / 60);
        if (_count > 0) {
            draw_set_color(c_white);
            draw_set_alpha(1);
            draw_text_transformed(_cam_x + _cam_w / 2, _cam_y + _cam_h / 2 - 60,
                string(_count), 1, 1, 0);
        }
    } else {
        draw_set_color(c_red);
        draw_set_alpha(1);
        draw_text_transformed(_cam_x + _cam_w / 2, _cam_y + _cam_h / 2 - 60,
            "FIGHT!", 1, 1, 0);
    }
}

draw_set_halign(fa_left);
draw_set_valign(fa_top);
draw_set_alpha(1);
draw_set_color(c_white);