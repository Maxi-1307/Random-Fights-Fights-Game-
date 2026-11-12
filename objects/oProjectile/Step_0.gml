// =========================================================================
// oProjectile - Step
// =========================================================================

// Guardar posición anterior
var _prev_x = x;
var _prev_y = y;

// Mover el proyectil
x += dir * spd;

// =========================================================================
// COLISIÓN POR LÍNEA (para no atravesar)
// =========================================================================

// 1. Escudo
var _shield = collision_line(_prev_x, _prev_y, x, y, oShield, false, true);
if (instance_exists(_shield) && _shield.owner_slot != owner_slot) {
    if (instance_exists(oNetwork) && oNetwork.server_socket >= 0) {
        _shield.hp -= damage;
        _shield.flash_timer = 12;
        if (_shield.hp <= 0) {
            oNetwork.enviar_destruir_escudo(_shield.x, _shield.y);
            instance_destroy(_shield);
        }
    }
    instance_destroy();
    exit;
}

// 2. Rival
var _rival = collision_line(_prev_x, _prev_y, x, y, oRival, false, true);
if (instance_exists(_rival) && _rival.player_index != owner_slot) {
    if (variable_instance_exists(_rival, "recibir_dano")) {
        _rival.recibir_dano(damage, dir, 8);
    }
    instance_destroy();
    exit;
}

// 3. Jugador
var _player = collision_line(_prev_x, _prev_y, x, y, oPlayer, false, true);
if (instance_exists(_player) && _player.player_index != owner_slot) {
    if (variable_instance_exists(_player, "recibir_dano")) {
        _player.recibir_dano(damage, dir, 8);
    }
    show_debug_message("¡Impacto en oPlayer!");
    instance_destroy();
    exit;
}

// 4. Pared
if (place_meeting(x, y, oFloor)) {
    instance_destroy();
    exit;
}

// 5. Lámpara
var _lampara = instance_place(x, y, oTvLight);
if (instance_exists(_lampara)) {
    var _dir = sign(dir); 
    _lampara.swing_vel += _dir * _lampara.swing_empuje;
    instance_destroy();
}