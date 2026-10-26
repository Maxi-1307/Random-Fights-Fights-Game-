// Buscamos el objetivo actual de la cámara
var _target = noone;

// 1. Si el jugador principal está vivo, lo seguimos a él
if (instance_exists(oPlayer) && !oPlayer.estado_muerte) {
    _target = oPlayer;
} 
else {
    // 2. Si el jugador murió, buscamos al rival vivo más cercano
    var _mejor_dist = 999999;
    
    // Usamos la posición actual de la cámara para saber desde dónde buscar
    var _cam_curr_x = camera_get_view_x(view_camera[0]) + (cam_w / 2);
    var _cam_curr_y = camera_get_view_y(view_camera[0]) + (cam_h / 2);

    var _num_rivales = instance_number(oRival);
    for (var i = 0; i < _num_rivales; i++) {
        var _riv = instance_find(oRival, i);
        if (instance_exists(_riv) && !_riv.estado_muerte) {
            // Calculamos la distancia desde el centro de la cámara actual
            var _dist = point_distance(_cam_curr_x, _cam_curr_y, _riv.x, _riv.y);
            if (_dist < _mejor_dist) {
                _mejor_dist = _dist;
                _target = _riv;
            }
        }
    }
}

// Si encontramos un objetivo válido (jugador vivo o rival vivo)
if (instance_exists(_target)) {
    
    // Centramos la cámara en el objetivo
    var center_x = _target.x;
    var center_y = _target.y + y_offset;

    // Calculamos la posición superior izquierda
    var target_x = center_x - (cam_w / 2);
    var target_y = center_y - (cam_h / 2);

    // Evitamos que la cámara muestre fuera de la room
    target_x = clamp(target_x, 0, room_width - cam_w);
    target_y = clamp(target_y, 0, room_height - cam_h);

    // Movimiento suave
    var current_x = camera_get_view_x(view_camera[0]);
    var current_y = camera_get_view_y(view_camera[0]);

    var new_x = lerp(current_x, target_x, smooth);
    var new_y = lerp(current_y, target_y, smooth);

    camera_set_view_pos(view_camera[0], new_x, new_y);
    camera_set_view_size(view_camera[0], cam_w, cam_h);
}