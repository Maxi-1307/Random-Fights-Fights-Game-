// ==========================================
// oCamera - STEP (seguimiento + espectador)
// ==========================================

// Inicialización defensiva
if (!variable_instance_exists(id, "espectador_modo"))       espectador_modo       = false;
if (!variable_instance_exists(id, "espectador_indice"))     espectador_indice     = 0;
if (!variable_instance_exists(id, "espectador_target_id"))  espectador_target_id  = noone;
if (!variable_instance_exists(id, "espectador_prev_left"))  espectador_prev_left  = false;
if (!variable_instance_exists(id, "espectador_prev_right")) espectador_prev_right = false;

// ==========================================
// 1. RECOLECTAR JUGADORES VIVOS (oPlayer + oRival)
// ==========================================
var _vivos = [];

var _num = instance_number(oPlayer);
for (var _i = 0; _i < _num; _i++) {
    var _inst = instance_find(oPlayer, _i);
    if (instance_exists(_inst)) {
        var _muerto = variable_instance_exists(_inst, "estado_muerte") ? _inst.estado_muerte : false;
        if (!_muerto) array_push(_vivos, _inst);
    }
}
_num = instance_number(oRival);
for (var _i = 0; _i < _num; _i++) {
    var _inst = instance_find(oRival, _i);
    if (instance_exists(_inst)) {
        var _muerto = variable_instance_exists(_inst, "estado_muerte") ? _inst.estado_muerte : false;
        if (!_muerto) array_push(_vivos, _inst);
    }
}

// ==========================================
// 2. DETECTAR JUGADOR LOCAL
// ==========================================
var _jugador_local = noone;
var _local_muerto_con_vidas = false;
var _local_muerto_sin_vidas = false;

// [FIX] Obtener el my_slot desde oNetwork o desde la variable global
var _mi_slot_actual = 0; // Por defecto asumimos que somos el Host (slot 0)
if (instance_exists(oNetwork)) {
    _mi_slot_actual = oNetwork.my_slot;
} else if (variable_global_exists("my_slot")) {
    _mi_slot_actual = global.my_slot;
}

_num = instance_number(oPlayer);
for (var _i = 0; _i < _num; _i++) {
    var _inst = instance_find(oPlayer, _i);
    if (instance_exists(_inst)) {
        // Comparamos con el slot obtenido
        if (_inst.player_index == _mi_slot_actual || _inst.slot_lobby == _mi_slot_actual) {
            _jugador_local = _inst;
            break;
        }
    }
}

if (instance_exists(_jugador_local)) {
    var _muerto_local = variable_instance_exists(_jugador_local, "estado_muerte") ? _jugador_local.estado_muerte : false;
    var _vidas_local  = variable_instance_exists(_jugador_local, "vidas") ? _jugador_local.vidas : 3;

    if (_muerto_local == true) {
        if (_vidas_local <= 0) _local_muerto_sin_vidas = true;
        else                   _local_muerto_con_vidas = true;
    }
}

// ==========================================
// 3. LÓGICA DE ESPECTADOR
// ==========================================
// [FIX] Solo espectador si:
//   - el jugador local EXISTE
//   - está MUERTO
//   - vidas = 0
//   - hay al menos 1 vivo
if (instance_exists(_jugador_local) && _local_muerto_sin_vidas && array_length(_vivos) > 0) {
    if (!espectador_modo) {
        espectador_modo   = true;
        espectador_indice = 0;
    }
    espectador_indice = clamp(espectador_indice, 0, array_length(_vivos) - 1);
    espectador_target_id = _vivos[espectador_indice];

    var _izq = keyboard_check_pressed(vk_left);
    var _der = keyboard_check_pressed(vk_right);

    if (_izq && !espectador_prev_left) {
        espectador_indice = (espectador_indice - 1 + array_length(_vivos)) mod array_length(_vivos);
        espectador_target_id = _vivos[espectador_indice];
    }
    if (_der && !espectador_prev_right) {
        espectador_indice = (espectador_indice + 1) mod array_length(_vivos);
        espectador_target_id = _vivos[espectador_indice];
    }
    espectador_prev_left  = _izq;
    espectador_prev_right = _der;
} else {
    espectador_modo      = false;
    espectador_target_id = noone;
    espectador_prev_left  = false;
    espectador_prev_right = false;
}

// ==========================================
// 4. DETERMINAR TARGET DE CÁMARA
// ==========================================
var _target_inst = noone;

if (espectador_modo && instance_exists(espectador_target_id)) {
    _target_inst = espectador_target_id;
}
else if (instance_exists(_jugador_local) && !_jugador_local.estado_muerte) {
    _target_inst = _jugador_local;
}
else if (_local_muerto_con_vidas && array_length(_vivos) > 0) {
    var _mejor_dist = 999999;
    var _mejor_inst = noone;
    for (var _i = 0; _i < array_length(_vivos); _i++) {
        var _jv = _vivos[_i];
        if (instance_exists(_jv)) {
            var _d = point_distance(_jugador_local.x, _jugador_local.y, _jv.x, _jv.y);
            if (_d < _mejor_dist) { _mejor_dist = _d; _mejor_inst = _jv; }
        }
    }
    _target_inst = _mejor_inst;
}
else if (array_length(_vivos) > 0) {
    _target_inst = _vivos[0];
}
else {
    _target_inst = noone;
}

// ==========================================
// 5. MOVER CÁMARA
// ==========================================
if (instance_exists(_target_inst)) {
    var _target_x = _target_inst.x - (cam_w / 2);
    var _target_y = _target_inst.y - (cam_h / 2) + y_offset;

    _target_x = clamp(_target_x, 0, room_width  - cam_w);
    _target_y = clamp(_target_y, 0, room_height - cam_h);

    var _curr_x = camera_get_view_x(view_camera[0]);
    var _curr_y = camera_get_view_y(view_camera[0]);

    camera_set_view_pos(view_camera[0],
        lerp(_curr_x, _target_x, smooth),
        lerp(_curr_y, _target_y, smooth));
    camera_set_view_size(view_camera[0], cam_w, cam_h);
}