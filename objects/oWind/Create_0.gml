// ==========================================
// oViento - CREATE
// ==========================================
dir = 1;
fuerza_v = -17;
fuerza_h = 0;
jugador_afectado = noone;
image_speed = 0.5;
depth = -100;

// --- PARTÍCULAS DE PÉTALOS (TORBELLINO ASCENDENTE) ---
petalos_count = 25;

// Ángulo, radio y altura de cada pétalo
petalos_angulo = array_create(petalos_count, 0);
petalos_radio  = array_create(petalos_count, 0);
petalos_altura = array_create(petalos_count, 0);
petalos_vel_ang = array_create(petalos_count, 0);
petalos_vel_subida = array_create(petalos_count, 0);
petalos_frame  = array_create(petalos_count, 0);
petalos_alpha  = array_create(petalos_count, 1);

var _radio_max = 50;
var _altura_max = 150;

for (var i = 0; i < petalos_count; i++) {
    petalos_angulo[i] = random(360);
    petalos_radio[i]  = random_range(10, _radio_max);
    petalos_altura[i] = random_range(0, _altura_max);
    petalos_vel_ang[i] = random_range(2, 5) * choose(-1, 1);
    petalos_vel_subida[i] = random_range(0.8, 2.0);
    petalos_frame[i] = irandom(sprite_get_number(sprPetals) - 1);
    petalos_alpha[i] = random_range(0.5, 1);
}

// Constantes del torbellino
torbellino_radio_max = _radio_max;
torbellino_altura_max = _altura_max;

// --- SISTEMA DE SONIDO ---
distancia_sonido = 250;        // Distancia a la que empieza a sonar
sfx_viento = -1;              // ID del sonido actual
sonando = false;              // Si el sonido está activo