// =========================================================================
// oRudeBuster - Step
// =========================================================================

if (spawn_grace > 0) spawn_grace--;

x += spd * dir;

trail_timer++;
if (trail_timer >= trail_interval) {
    trail_timer = 0;
    for (var i = trail_count - 1; i > 0; i--) {
        trail_pos_x[i] = trail_pos_x[i - 1];
        trail_pos_y[i] = trail_pos_y[i - 1];
        trail_frame[i] = trail_frame[i - 1];
    }
    trail_pos_x[0] = x;
    trail_pos_y[0] = y;
    trail_frame[0] = image_index;
}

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
// COLISIÓN CON RIVAL (oRival) — SIN PAQUETE DE RED
// =========================================================================
if (!ya_impacto && spawn_grace <= 0) {
    var _rival = instance_place(x, y, oRival);
    if (instance_exists(_rival) && _rival.player_index != owner_slot) {
        ya_impacto = true;
        var _face = sign(dir);
        var _dmg  = damage;
        if (instance_exists(owner_inst) && variable_instance_exists(owner_inst, "atk")) { _dmg += owner_inst.atk; }
        _rival.recibir_dano(_dmg, _face, 10);
        _rival.paralizado_timer = max(_rival.paralizado_timer, paralisis);
        if (audio_exists(sfxRudeBuster_Hit)) audio_play_sound(sfxRudeBuster_Hit, 5, false); 
        instance_create_depth(x,y,-9999,oRudeBusterHit);
        instance_destroy();
        exit;
    }
}

// =========================================================================
// COLISIÓN CON JUGADOR (oPlayer) — SIN PAQUETE DE RED
// =========================================================================
if (!ya_impacto && spawn_grace <= 0) {
    var _player = instance_place(x, y, oPlayer);
    if (instance_exists(_player) && _player.player_index != owner_slot) {
        ya_impacto = true;
        var _face = sign(dir);
        var _dmg  = damage;
        if (instance_exists(owner_inst) && variable_instance_exists(owner_inst, "atk")) { _dmg += owner_inst.atk; }
        _player.recibir_dano(_dmg, _face, 10);
        _player.paralizado_timer = max(_player.paralizado_timer, paralisis);
        if (audio_exists(sfxRudeBuster_Hit)) audio_play_sound(sfxRudeBuster_Hit, 5, false); 
        instance_create_depth(x,y,-9999,oRudeBusterHit);
        instance_destroy();
        exit;
    }
}