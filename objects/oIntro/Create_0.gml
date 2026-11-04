// ==========================================
// oIntro - CREATE
// ==========================================
depth = -9999;
fase = 0; 
timer = 0;
fade_alpha = 1;
sfx_reproducido = false;

jugadores = [];
var _chars = [-1, -1, -1, -1, -1];

if (variable_global_exists("game_player_chars")) {
    _chars = global.game_player_chars;
}

for (var i = 0; i < 4; i++) {
    var _char_id = _chars[i];
    if (_char_id >= 0) {
        var _datos_personaje = obtener_datos_personaje(_char_id);
        
        // Usar typeof para evitar el crash con undefined
        if (typeof(_datos_personaje) == "struct") {
            if (variable_struct_exists(_datos_personaje, "color_ui")) {
                array_push(jugadores, {
                    char_id: _char_id,
                    datos: _datos_personaje,
                    pos_x: 0, pos_y: 0, target_x: 0, target_y: 0, alpha: 1,
                    offset_dir: (i % 2 == 0) ? -1 : 1
                });
            } else {
                show_debug_message("oIntro: struct sin color_ui para char_id = " + string(_char_id));
            }
        } else {
            show_debug_message("oIntro: Datos inválidos (tipo: " + typeof(_datos_personaje) + ") para char_id = " + string(_char_id));
        }
    }
}
cantidad = array_length(jugadores);

show_debug_message("oIntro creado. Cantidad: " + string(cantidad));

// SI NO HAY JUGADORES VÁLIDOS, DESTRUIR EL INTRO
if (cantidad == 0) {
    show_debug_message("oIntro destruido porque no hay jugadores válidos.");
    instance_destroy();
    exit;
}

// Pausar jugadores SIN cambiar el sprite
with (oPlayer) { 
    state = ESTADO.HURT; 
    h_speed = 0; v_speed = 0; grav = 0; 
}
with (oRival) { 
    state = ESTADO_RIVAL.NORMAL; 
    h_speed = 0; v_speed = 0; grav = 0; 
}