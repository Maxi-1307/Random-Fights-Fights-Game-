// ==========================================
// oViento - STEP
// ==========================================
// --- ACTUALIZAR PÉTALOS DEL TORBELLINO ---
for (var i = 0; i < petalos_count; i++) {
    // Girar alrededor del centro
    petalos_angulo[i] += petalos_vel_ang[i];
    if (petalos_angulo[i] > 360) petalos_angulo[i] -= 360;
    if (petalos_angulo[i] < 0)   petalos_angulo[i] += 360;

    // Subir
    petalos_altura[i] += petalos_vel_subida[i];

    // El radio va creciendo ligeramente con la altura (forma de embudo)
    var _t = petalos_altura[i] / torbellino_altura_max; // 0 abajo, 1 arriba
    var _radio_actual = petalos_radio[i] * (0.3 + 0.7 * _t);

    // Cambiar frame ocasionalmente para animar
    if (irandom(10) == 0) {
        petalos_frame[i] = irandom(sprite_get_number(sprPetals) - 1);
    }

    // Si sale por arriba, reiniciar abajo
    if (petalos_altura[i] > torbellino_altura_max) {
        petalos_altura[i] = 0;
        petalos_angulo[i] = random(360);
        petalos_radio[i]  = random_range(10, torbellino_radio_max);
        petalos_vel_ang[i] = random_range(2, 5) * choose(-1, 1);
        petalos_vel_subida[i] = random_range(0.8, 2.0);
        petalos_alpha[i] = random_range(0.5, 1);
    }
}

// --- COLISIÓN CON JUGADOR ---
var _player = instance_place(x, y, oPlayer);
if (instance_exists(_player)) {
    if (jugador_afectado != _player) {
        jugador_afectado = _player;
        _player.v_speed = fuerza_v;
        if (fuerza_h != 0) _player.h_speed_push = fuerza_h;
    }
} else {
    jugador_afectado = noone;
}

// --- COLISIÓN CON RIVAL ---
var _rival = instance_place(x, y, oRival);
if (instance_exists(_rival)) {
    if (jugador_afectado != _rival) {
        jugador_afectado = _rival;
        _rival.v_speed = fuerza_v;
        if (fuerza_h != 0) _rival.h_speed_push = fuerza_h;
    }
} else {
    if (!instance_exists(oPlayer) && !instance_exists(oRival)) jugador_afectado = noone;
}

// --- SISTEMA DE SONIDO ---
var _cerca = false;
var _distancia = 99999;

// Comprobar si hay algún jugador/rival cerca
with (oPlayer) {
    var _d = point_distance(x, y, other.x, other.y);
    if (_d < other.distancia_sonido) {
        _cerca = true;
        if (_d < _distancia) _distancia = _d;
    }
}
with (oRival) {
    var _d = point_distance(x, y, other.x, other.y);
    if (_d < other.distancia_sonido) {
        _cerca = true;
        if (_d < _distancia) _distancia = _d;
    }
}

// Reproducir/detener sonido según cercanía
if (_cerca && !sonando) {
    // Empezar a sonar
    if (audio_exists(sfxWindPetals)) {
        sfx_viento = audio_play_sound(sfxWindPetals, 10, true); // true = loop
        sonando = true;
    }
} 
else if (!_cerca && sonando) {
    // Dejar de sonar
    if (sfx_viento != -1) {
        audio_stop_sound(sfx_viento);
        sfx_viento = -1;
    }
    sonando = false;
}

// Ajustar volumen según distancia (opcional)
if (sonando && sfx_viento != -1) {
    var _volumen = 1 - (_distancia / distancia_sonido);
    _volumen = clamp(_volumen, 0.2, 1);
    audio_sound_gain(sfx_viento, _volumen, 0);
}