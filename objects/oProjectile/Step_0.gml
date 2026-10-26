// =========================================================================
// oProjectile - Step
// =========================================================================
x += dir * spd;

// =========================================================================
// IMPACTO EN ESCUDO (antes de oFloor)
// =========================================================================
var _shield = instance_place(x, y, oShield);
if (instance_exists(_shield)) {
    if (_shield.owner_slot != owner_slot) {
        if (instance_exists(oNetwork) && oNetwork.server_socket >= 0) {
            _shield.hp -= damage;
            _shield.flash_timer = 12;
            if (_shield.hp <= 0) {
                oNetwork.enviar_destruir_escudo(_shield.x, _shield.y);
                instance_destroy(_shield);
            }
        }
    }
    instance_destroy();
    exit;
}

// Paredes / suelo
if (place_meeting(x, y, oFloor)) {
    instance_destroy();
    exit;
}

// Impacto en oRival
var _rival = instance_place(x, y, oRival);
if (instance_exists(_rival) && _rival != owner_inst) {
    if (variable_instance_exists(_rival, "recibir_dano")) {
        _rival.recibir_dano(damage, dir, 8);
    }
    instance_destroy();
    exit;
}
var _lampara = instance_place(x, y, oTvLight);
if (instance_exists(_lampara)) {
    var _dir = sign(dir); 
    _lampara.swing_vel += _dir * _lampara.swing_empuje;
    instance_destroy(); // El proyectil se destruye
}

// Impacto en oPlayer
var _player = instance_place(x, y, oPlayer);
if (instance_exists(_player)) {
    var _puede_golpear = false;

    if (owner_inst != noone) {
        _puede_golpear = (_player != owner_inst);
    } else {
        _puede_golpear = (_player.player_index != owner_slot);
    }

    if (_puede_golpear) {
        if (variable_instance_exists(_player, "recibir_dano")) {
            _player.recibir_dano(damage, dir, 8);
        }
        instance_destroy();
        exit;
    }
}