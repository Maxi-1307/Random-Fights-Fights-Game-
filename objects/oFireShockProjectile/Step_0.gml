// =========================================================================
// oFireShockProjectile - Step
// =========================================================================
x += dir * spd;

// Colisión con pared
if (place_meeting(x, y, oFloor)) {
    instance_destroy();
    exit;
}

// Colisión con escudo
var _shield_hit = instance_place(x, y, oShield);
if (instance_exists(_shield_hit) && _shield_hit.owner_slot != owner_slot) {
    if (instance_exists(oNetwork)) {
        if (oNetwork.server_socket >= 0) {
            _shield_hit.hp -= damage;
            _shield_hit.flash_timer = 12;
            if (_shield_hit.hp <= 0) {
                oNetwork.enviar_destruir_escudo(_shield_hit.x, _shield_hit.y);
                instance_destroy(_shield_hit);
            }
        } else if (oNetwork.socket >= 0) {
            oNetwork.enviar_hit_shield(_shield_hit.x, _shield_hit.y, damage);
        }
    } else {
        _shield_hit.hp -= damage;
        _shield_hit.flash_timer = 12;
        if (_shield_hit.hp <= 0) instance_destroy(_shield_hit);
    }
    instance_destroy();
    exit;
}

// =========================================================================
// COLISIÓN CON RIVAL (oRival)
// =========================================================================
var _hit_rival = instance_place(x, y, oRival);
if (instance_exists(_hit_rival) && _hit_rival.player_index != owner_slot) {
    // 1. Aplicar daño inicial INMEDIATAMENTE
    var _face = sign(dir); if (_face == 0) _face = 1;
    _hit_rival.recibir_dano(damage, _face, 8);
    
    // 2. Aplicar quemadura INMEDIATAMENTE
    if (variable_instance_exists(_hit_rival, "quemadura_timer")) {
        _hit_rival.quemadura_timer = fire_duracion_quemadura;
        _hit_rival.quemadura_tick_timer = fire_frecuencia_tick;
        _hit_rival.quemadura_dano = fire_dano_quemadura;
        _hit_rival.quemadura_owner = owner_slot;
        
        // Enviar paquete de quemadura si soy host
        if (instance_exists(oNetwork) && oNetwork.server_socket >= 0) {
            oNetwork.enviar_quemadura(_hit_rival.player_index, fire_dano_quemadura, fire_duracion_quemadura, fire_frecuencia_tick);
        }
    }
    
    // 3. Crear efecto visual (solo animación)
    var _efecto = instance_create_layer(_hit_rival.x, _hit_rival.y, "Instances", oFireShockEffect);
    if (instance_exists(_efecto)) {
        _efecto.target       = _hit_rival;
        _efecto.owner_slot   = owner_slot;
        _efecto.dano_inicial = 0; // Ya aplicamos el daño, el efecto no lo vuelve a aplicar
        _efecto.fire_dano_quemadura     = fire_dano_quemadura;
        _efecto.fire_duracion_quemadura = fire_duracion_quemadura;
        _efecto.fire_frecuencia_tick    = fire_frecuencia_tick;
        _efecto.fire_spr_texto          = fire_spr_texto;
        _efecto.fire_spr_explosion      = fire_spr_explosion;
        _efecto.fire_spr_flama          = fire_spr_flama;
        _efecto.fire_spr_flama_shock    = fire_spr_flama_shock;
    }
    instance_destroy();
    exit;
}

// =========================================================================
// COLISIÓN CON JUGADOR (oPlayer)
// =========================================================================
var _hit_player = instance_place(x, y, oPlayer);
if (instance_exists(_hit_player) && _hit_player.player_index != owner_slot) {
    // 1. Aplicar daño inicial INMEDIATAMENTE
    var _face = sign(dir); if (_face == 0) _face = 1;
    _hit_player.recibir_dano(damage, _face, 8);
    
    // 2. Aplicar quemadura INMEDIATAMENTE
    if (variable_instance_exists(_hit_player, "quemadura_timer")) {
        _hit_player.quemadura_timer = fire_duracion_quemadura;
        _hit_player.quemadura_tick_timer = fire_frecuencia_tick;
        _hit_player.quemadura_dano = fire_dano_quemadura;
        _hit_player.quemadura_owner = owner_slot;
    }
    
    // 3. Crear efecto visual (solo animación)
    var _efecto = instance_create_layer(_hit_player.x, _hit_player.y, "Instances", oFireShockEffect);
    if (instance_exists(_efecto)) {
        _efecto.target       = _hit_player;
        _efecto.owner_slot   = owner_slot;
        _efecto.dano_inicial = 0; // Ya aplicamos el daño
        _efecto.fire_dano_quemadura     = fire_dano_quemadura;
        _efecto.fire_duracion_quemadura = fire_duracion_quemadura;
        _efecto.fire_frecuencia_tick    = fire_frecuencia_tick;
        _efecto.fire_spr_texto          = fire_spr_texto;
        _efecto.fire_spr_explosion      = fire_spr_explosion;
        _efecto.fire_spr_flama          = fire_spr_flama;
        _efecto.fire_spr_flama_shock    = fire_spr_flama_shock;
    }
    instance_destroy();
    exit;
}