var _rango_vertical   = 80;
var _rango_horizontal = 80; // <--- NUEVO: Rango en X
var _detectado = false;

// --- COMPROBAR JUGADOR ---
if (instance_exists(oPlayer)) {
    if (oPlayer.x >= x - _rango_horizontal && oPlayer.x <= x + _rango_horizontal &&
        oPlayer.y >= y - _rango_vertical   && oPlayer.y <= y + _rango_vertical) {
        
        // Comprobación extra de colisión para no detectar a través de paredes
        if (place_meeting(x, oPlayer.y, oPlayer) || place_meeting(oPlayer.x, y, oPlayer)) {
            _detectado = true;
        }
    }
}

// --- COMPROBAR RIVALES (En Red) ---
var _num_rivales = instance_number(oRival);
for (var i = 0; i < _num_rivales; i++) {
    var _riv = instance_find(oRival, i);
    if (instance_exists(_riv)) {
        // Verificamos si el rival está dentro del área rectangular de detección
        if (_riv.x >= x - _rango_horizontal && _riv.x <= x + _rango_horizontal &&
            _riv.y >= y - _rango_vertical   && _riv.y <= y + _rango_vertical) {
            
            if (place_meeting(x, _riv.y, _riv) || place_meeting(_riv.x, y, _riv)) {
                _detectado = true;
                break; // Si ya detectó a uno, no hace falta seguir
            }
        }
    }
}

// --- CAMBIO DE SPRITE ---
if (_detectado) {
    if (posing == false) {
        if (oPlayer.character_id == PERSONAJE.SUSIE) {
            sprite_index = sprLancerGreeting;
        } else {
			var sprite = irandom(1);
			switch(sprite){
				case 0:sprite_index = sprlancerspining;break;
				case 1: sprite_index = sprLancerPlaying;break;
			}
        }
        posing = true;
    }
} else {
    sprite_index = sprLancer;
    posing = false;
}