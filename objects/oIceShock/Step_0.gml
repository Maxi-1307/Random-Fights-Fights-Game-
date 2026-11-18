// =========================================================================
// oIceShock - Step
// =========================================================================
x += dir * spd;

// Colisión con escudo
var _shield = instance_place(x, y, oShield);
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

// Colisión con pared
if (place_meeting(x, y, oFloor)) {
    instance_destroy();
    exit;
}

// --- COLISIÓN CON RIVAL (oRival) ---
var _rival = instance_place(x, y, oRival);
if (instance_exists(_rival) && _rival.player_index != owner_slot) {
    var _face = sign(dir); if (_face == 0) _face = 1;
    
    // 1. Aplicar daño
    _rival.recibir_dano(damage, _face, 8);
    
    // 2. Aplicar parálisis y congelado
    _rival.paralizado_timer = max(_rival.paralizado_timer, 120);
    if (variable_instance_exists(_rival, "congelado_timer")) {
        _rival.congelado_timer = 300;
    }
    
    // 3. Crear efecto visual
    var _efecto = instance_create_layer(_rival.x, _rival.y, "Instances", oIceShockEffect);
    if (instance_exists(_efecto)) {
        _efecto.target = _rival;
    }
    
    // 4. Enviar por red (si es host)
    if (instance_exists(oNetwork) && oNetwork.server_socket >= 0) {
        oNetwork.enviar_dano_directo(_rival.player_index, damage, _face, 8);
        oNetwork.enviar_paralisis(_rival.player_index, 120);
        oNetwork.enviar_congelado(_rival.player_index, 300);
    }
    
    instance_destroy();
    exit;
}

// --- COLISIÓN CON JUGADOR (oPlayer) ---
var _hit_player = instance_place(x, y, oPlayer);
if (instance_exists(_hit_player) && _hit_player.player_index != owner_slot) {
    var _face = sign(dir); if (_face == 0) _face = 1;
    
    _hit_player.recibir_dano(damage, _face, 8);
    _hit_player.paralizado_timer = max(_hit_player.paralizado_timer, 120);
    if (variable_instance_exists(_hit_player, "congelado_timer")) {
        _hit_player.congelado_timer = 300;
    }
    
    var _efecto = instance_create_layer(_hit_player.x, _hit_player.y, "Instances", oIceShockEffect);
    if (instance_exists(_efecto)) {
        _efecto.target = _hit_player;
    }
    
    instance_destroy();
    exit;
}