x += spd * dir;

// 1. Colisión con ESCUDO
var _shield_hit = instance_place(x, y, oShield);
if (instance_exists(_shield_hit) && _shield_hit.owner_slot != owner_slot) {
    if (instance_exists(oNetwork)) {
        if (oNetwork.server_socket >= 0) {
            _shield_hit.hp -= damage;
            _shield_hit.flash_timer = 12;
            if (_shield_hit.hp <= 0) { oNetwork.enviar_destruir_escudo(_shield_hit.x, _shield_hit.y); instance_destroy(_shield_hit); }
        } else if (oNetwork.socket >= 0) {
            oNetwork.enviar_hit_shield(_shield_hit.x, _shield_hit.y, damage);
        }
    } else {
        _shield_hit.hp -= damage;
        _shield_hit.flash_timer = 12;
        if (_shield_hit.hp <= 0) instance_destroy(_shield_hit);
    }
    // Invocar explosión y destruirse
    instance_create_layer(x, y, "Instances", oIceExplosion);
    instance_destroy();
    exit;
}

// 2. Colisión con RIVAL
var _rival = instance_place(x, y, oRival);
if (instance_exists(_rival) && _rival.player_index != owner_slot) {
    if (instance_exists(oNetwork)) {
        if (oNetwork.server_socket >= 0) {
            _rival.recibir_dano(damage, sign(dir), 10);
            _rival.paralizado_timer = paralisis;
            _rival.congelado_timer = paralisis;
            oNetwork.enviar_dano_directo(_rival.player_index, damage, sign(dir), 10);
            oNetwork.enviar_paralisis(_rival.player_index, paralisis);
        } else {
            oNetwork.enviar_dano_directo(_rival.player_index, damage, sign(dir), 10);
            oNetwork.enviar_paralisis(_rival.player_index, paralisis);
        }
    } else {
        _rival.recibir_dano(damage, sign(dir), 10);
        _rival.paralizado_timer = paralisis;
        _rival.congelado_timer = paralisis;
    }

    // Invocar explosión y texto
    instance_create_layer(x, y, "Instances", oIceExplosion);
    var _txt = instance_create_layer(x, y - 30, "Instances", oFloatingText);
    if (instance_exists(_txt)) {
        _txt.texto = "FROZEN";
        _txt.color = c_aqua;
    }
    
    instance_destroy();
    exit;
}

// 3. Colisión con PARED
if (place_meeting(x, y, oFloor)) {
    instance_create_layer(x, y, "Instances", oIceExplosion);
    instance_destroy();
}