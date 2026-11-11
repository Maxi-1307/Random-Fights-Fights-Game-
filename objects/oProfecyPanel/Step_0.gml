if(instance_exists(oRival)){
    depth = oRival.depth + 1;
}

var _cerca = false;
if (instance_exists(oPlayer)) {
    if (point_distance(x, y, oPlayer.x, oPlayer.y) < distancia_activacion) _cerca = true;
}
if (instance_exists(oRival)) {
    if (point_distance(x, y, oRival.x, oRival.y) < distancia_activacion) _cerca = true;
}

if (_cerca) radio_glow += 0.1;
else radio_glow -= 0.1;
radio_glow = clamp(radio_glow, 0, 1);

tiempo_onda += 0.05;

// Movimiento diagonal: X va hacia la derecha, Y va hacia arriba
var _speed = 1.0 + (radio_glow * 1.5);
wave_offset_x += _speed;
wave_offset_y -= _speed; 