// =========================================================================
// oSwordBuster - Step
// =========================================================================

// 0. Gracia de spawn
if (spawn_grace > 0) {
    spawn_grace--;
}

// 1. Trail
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

// 2. Mover
x += dir * spd;

// 3. Colisiones (solo si ya pasó la gracia)
if (spawn_grace > 0) exit;

// 3a. Escudo
var _shield = instance_place(x, y, oShield);
if (instance_exists(_shield) && _shield.owner_slot != owner_slot) {
    var _hit = instance_create_layer(x, y, "Instances", oSwordBusterHit);
    if (instance_exists(_hit)) _hit.image_xscale = dir;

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

// 3b. Pared
if (place_meeting(x, y, oFloor)) {
    var _hit = instance_create_layer(x, y, "Instances", oSwordBusterHit);
    if (instance_exists(_hit)) _hit.image_xscale = dir;
    instance_destroy();
    exit;
}

// 3c. Rival
var _rival = instance_place(x, y, oRival);
if (instance_exists(_rival) && _rival != owner_inst) {
    var _hit_dir = (dir >= 0) ? 1 : -1;

    _rival.recibir_dano(damage, _hit_dir, 12);
    _rival.paralizado_timer = paralisis;

    var _hit = instance_create_layer(x, y, "Instances", oSwordBusterHit);
    if (instance_exists(_hit)) _hit.image_xscale = dir;

    if (instance_exists(oNetwork)) {
        if (oNetwork.server_socket >= 0) {
            oNetwork.enviar_paralisis(_rival.player_index, paralisis);
        }
    }

    instance_destroy();
    exit;
}

// 3d. Player
var _player = instance_place(x, y, oPlayer);
if (instance_exists(_player)) {
    var _puede_golpear = false;

    if (owner_inst != noone) {
        _puede_golpear = (_player != owner_inst);
    } else {
        _puede_golpear = (_player.player_index != owner_slot);
    }

    if (_puede_golpear) {
        var _hit_dir = (dir >= 0) ? 1 : -1;

        _player.recibir_dano(damage, _hit_dir, 12);
        _player.paralizado_timer = paralisis;

        var _hit = instance_create_layer(x, y, "Instances", oSwordBusterHit);
        if (instance_exists(_hit)) _hit.image_xscale = dir;

        if (instance_exists(oNetwork) && oNetwork.socket >= 0) {
            oNetwork.enviar_paralisis(_player.player_index, paralisis);
        }

        instance_destroy();
        exit;
    }
}