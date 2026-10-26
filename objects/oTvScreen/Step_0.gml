var _rango_vertical = 80;
var _detectado = false;

// --- COMPROBAR JUGADOR ---
if (instance_exists(oPlayer)) {
    if (place_meeting(x, oPlayer.y, oPlayer)) {
        if (oPlayer.y >= y - _rango_vertical && oPlayer.y <= y + _rango_vertical) {
            _detectado = true;
        }
    }
}

// --- COMPROBAR RIVALES (En Red) ---
var _num_rivales = instance_number(oRival);
for (var i = 0; i < _num_rivales; i++) {
    var _riv = instance_find(oRival, i);
    if (instance_exists(_riv)) {
        if (place_meeting(x, _riv.y, _riv)) {
            if (_riv.y >= y - _rango_vertical && _riv.y <= y + _rango_vertical) {
                _detectado = true;
                break; // Si ya detectó a uno, no hace falta seguir
            }
        }
    }
}

// --- SUAVIZADO DEL FRAME ---
// Si detecta a alguien, el frame tiende a 1. Si no, tiende a 0.
var _frame_objetivo = _detectado ? 1 : 0;

// Aquí está la magia: interpolamos el image_index para que no salte de golpe
image_index = lerp(image_index, _frame_objetivo, 0.15); // 0.15 es la velocidad (más alto = más rápido)

// Ajuste fino: si está muy cerca del objetivo, lo fijamos exacto para que no se quede en 0.99
if (abs(image_index - _frame_objetivo) < 0.01) {
    image_index = _frame_objetivo;
}