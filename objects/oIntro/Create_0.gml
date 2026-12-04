// ==========================================
// oIntro - CREATE
// ==========================================
depth = -9999;
fase = 0;
timer = 0;
fade_alpha = 1;
sfx_reproducido = false;

// ==========================================
// Sistema de cartas de presentación
// ==========================================
// Fase actual:
//   0 = FADE IN
//   1 = PAUSA
//   2 = CARTAS ENTRANDO (una por una)
//   3 = CARTAS EN POSICIÓN (hold)
//   4 = CARTAS SALIENDO (una por una)
//   5 = COUNTDOWN 3,2,1
//   6 = FIGHT!
//   7 = FIN (destroy)

carta_actual = 0;         // índice de la carta que está entrando/saliendo
carta_timer = 0;          // timer de la carta actual
carta_hold_timer = 0;     // timer del hold en posición fija
cartas_entrando = true;   // true = entrando, false = saliendo

// Constantes de posición (según especificación)
CARTA_W = 100;
CARTA_H = 120;
CARTA_BASE_X = 39.61193;
CARTA_BASE_Y = 120;
CARTA_ESCALA_X = 1.201493;
CARTA_ESCALA_Y = 3.428571;
CARTA_SEPARACION_X = 120.1119 - 39.61193;  // ≈ 80.5

P_BASE_X = 19.21268;
P_BASE_Y = 164;
P_ESCALA = 1;
P_SEPARACION_X = 104.7127 - 19.21268;      // ≈ 85.5

NOMBRE_BASE_X = 6.412678;
NOMBRE_BASE_Y = 208.2;
NOMBRE_ESCALA = 0.6;
NOMBRE_SEPARACION_X = 88.71268 - 6.412678; // ≈ 76.3

SPRITE_CARTA_BASE_Y = 149;
SPRITE_CARTA_ESCALA = 2;

// Carta: entrada/salida
CARTA_ENTRADA_DURACION = 60;    // frames para entrar
CARTA_HOLD_DURACION = 120;       // frames en posición fija
CARTA_SALIDA_DURACION = 30;     // frames para salir
CARTA_OFFSET_ENTRADA = 400;     // píxeles fuera de pantalla al entrar/salir

// ==========================================
// Jugadores
// ==========================================
jugadores = [];
var _chars = [-1, -1, -1, -1, -1];

if (variable_global_exists("game_player_chars")) {
    _chars = global.game_player_chars;
}

for (var i = 0; i < 5; i++) {
    var _char_id = _chars[i];
    if (_char_id >= 0) {
        var _datos_personaje = obtener_datos_personaje(_char_id);

        if (typeof(_datos_personaje) == "struct") {
            if (variable_struct_exists(_datos_personaje, "color_ui")) {
                // Posición final (una vez asentada)
                var _carta_x_final = CARTA_BASE_X + (i * CARTA_SEPARACION_X);
                var _p_x_final = P_BASE_X + (i * (104.7127 - 19.21268));
                var _nombre_x_final = NOMBRE_BASE_X + (i * NOMBRE_SEPARACION_X);
				var sprite_x_final = 39.21268 + (i *  (119.7127 - 39.21268));

                // Dirección de entrada: pares desde arriba, impares desde abajo
                var _desde_arriba = (i % 2 == 0);

                array_push(jugadores, {
                    char_id: _char_id,
                    datos: _datos_personaje,
                    indice: i,
                    desde_arriba: _desde_arriba,

                    // Carta
                    carta_x: _carta_x_final,
                    carta_y: CARTA_BASE_Y,
                    carta_y_off: _desde_arriba ? -CARTA_OFFSET_ENTRADA : CARTA_OFFSET_ENTRADA,
                    carta_alpha: 0,

                    // P#
                    p_x: _p_x_final,
                    p_y: P_BASE_Y,
                    p_alpha: 0,

                    // Nombre
                    nombre_x: _nombre_x_final,
                    nombre_y: NOMBRE_BASE_Y,
                    nombre_alpha: 0,

                    // Sprite del personaje
                    spr_x: sprite_x_final,
                    spr_y: SPRITE_CARTA_BASE_Y,
                    spr_alpha: 0
                });
            }
        }
    }
}
cantidad = array_length(jugadores);

if (cantidad == 0) {
    instance_destroy();
    exit;
}

// Congelar jugadores
with (oPlayer) {
    state = ESTADO.HURT;
    h_speed = 0; v_speed = 0; grav = 0;
}
with (oRival) {
    state = ESTADO_RIVAL.NORMAL;
    h_speed = 0; v_speed = 0; grav = 0;
}