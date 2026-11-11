depth = -9999;
// =========================================================================
// oGameUI - Draw GUI (SOLO textbox, sin barras)
// =========================================================================
draw_set_font(MainFont);
draw_set_colour(c_white);
draw_set_alpha(1);
var cam_x = camera_get_view_x(view_camera[0]);
var cam_y = camera_get_view_y(view_camera[0]);

var _tb_sep = 77;   // separación horizontal entre textboxes

// --- Recolectar jugadores (oPlayer) ordenados por player_index ---
var _lista_tb = ds_list_create();

var _np = instance_number(oPlayer);
for (var i = 0; i < _np; i++) {
    var _p = instance_find(oPlayer, i);
    if (instance_exists(_p)) ds_list_add(_lista_tb, _p);
}

// --- NUEVO: Recolectar rivales (oRival) ---
var _nr = instance_number(oRival);
for (var i = 0; i < _nr; i++) {
    var _r = instance_find(oRival, i);
    if (instance_exists(_r)) ds_list_add(_lista_tb, _r);
}

// Ordenar por player_index (burbuja, n pequeño)
var _n = ds_list_size(_lista_tb);
for (var i = 0; i < _n - 1; i++) {
    for (var j = 0; j < _n - 1 - i; j++) {
        var _a = ds_list_find_value(_lista_tb, j);
        var _b = ds_list_find_value(_lista_tb, j + 1);
        var _ia = variable_instance_exists(_a, "player_index") ? _a.player_index : 999;
        var _ib = variable_instance_exists(_b, "player_index") ? _b.player_index : 999;
        if (_ia > _ib) {
            ds_list_replace(_lista_tb, j, _b);
            ds_list_replace(_lista_tb, j + 1, _a);
        }
    }
}

// --- Dibujar un textbox por jugador ---
for (var i = 0; i < _n; i++) {
    if (i >= 4) break;

    var _ent = ds_list_find_value(_lista_tb, i);
    if (!instance_exists(_ent)) continue;

    // Datos reales del personaje
    var _char_id = variable_instance_exists(_ent, "character_id") ? _ent.character_id : 0;
    var _hp_txt  = variable_instance_exists(_ent, "hp")     ? floor(_ent.hp) : 0;
    var _maxhp   = variable_instance_exists(_ent, "max_hp") ? _ent.max_hp    : 100;
    var _tp_txt  = variable_instance_exists(_ent, "mp")     ? floor(_ent.mp) : 0;
    var _maxtp   = variable_instance_exists(_ent, "max_mp") ? _ent.max_mp    : 100;

    var _nombre_txt = "???";
    var _color_tb   = c_white;
    if (_char_id >= 0 && _char_id <= 4) {
        var _datos = obtener_datos_personaje(_char_id);
        if (_datos != noone && variable_struct_exists(_datos, "nombre")) {
            _nombre_txt = _datos.nombre;
            _color_tb   = _datos.color_prueba;
        }
    }

    // --- NUEVO: rojo permanente mientras HP <= 0 ---
    var _en_rojo = (_hp_txt <= 0);

    // ==========================================================
    // AQUÍ ESTÁ EL CAMBIO DE DISTRIBUCIÓN DINÁMICA EN X
    // ==========================================================
    // Calculamos el ancho total que ocupan los textboxes y lo centramos
    var _total_width = (_n - 1) * _tb_sep;
    var _start_x = (320 - _total_width) / 2; // 320 es la mitad de la cámara (640/2) asumiendo 640 de ancho
    var _dx = _start_x + (i * _tb_sep) - 45.42538; // Restamos la compensación base para que calce perfecto
    // ==========================================================

    // --- Textbox ---
    draw_sprite_ext(sprTextbox, 0,
        cam_x + 45.42538 + _dx, cam_y + 216, 1.149254,0.8428572, 0, _color_tb, 1);

    // --- Icono del personaje (rojo si HP <= 0) ---
    var _icon_frame = 0;
    if (sprite_get_number(sprFireworkFaces) > _char_id && _char_id >= 0) {
        _icon_frame = _char_id;
	}
    draw_sprite_ext(sprFireworkFaces, _icon_frame,
        cam_x + 22.75 + _dx, cam_y + 201.3783,0.4868419,0.4868419, 0, c_white, 1);

    // --- Nombre ---
    draw_text_transformed(cam_x + 30 + _dx, cam_y + 195.5, _nombre_txt, 0.4125092,0.4125092, 0);

    // --- HP ---
    draw_set_colour(_en_rojo ? c_red : c_white);
    draw_text_transformed(cam_x + 15 + _dx, cam_y + 209,
        "HP:" + string(_hp_txt) + "/" + string(_maxhp),0.3919343,0.3919343, 0);

    // --- TP ---
    draw_set_colour(_en_rojo ? c_red : c_white);
    draw_text_transformed(cam_x + 15 + _dx, cam_y + 222.5,
        "TP:" + string(_tp_txt) + "/" + string(_maxtp), 0.3919343, 0.3919343, 0);

    // Restaurar color para el siguiente textbox
    draw_set_colour(c_white);
}

ds_list_destroy(_lista_tb);