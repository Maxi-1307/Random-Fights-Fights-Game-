// =========================================================================
// oProjectile - Step
// =========================================================================
x += dir * spd;

// --- COLISIÓN CON ESCUDO ---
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

// --- COLISIÓN CON PARED ---
if (place_meeting(x, y, oFloor)) {
    instance_destroy();
    exit;
}

// --- COLISIÓN CON RIVAL (oRival) ---
var _rival = instance_place(x, y, oRival);
if (instance_exists(_rival) && _rival.player_index != owner_slot) {
    // 1. Aplicar daño
    if (variable_instance_exists(_rival, "recibir_dano")) {
        _rival.recibir_dano(damage, dir, 8);
    }
    
    // 2. Crear efecto visual (solo para Ralsei y Noelle en ataque básico)
    var _spr_efecto = -1;
    if (owner_slot == 2) _spr_efecto = sprAttackEffect_Ralsei; // Slot 2 = Ralsei
    else if (owner_slot == 3) _spr_efecto = sprAttackEffect_Noelle; // Slot 3 = Noelle
    
    if (_spr_efecto != -1) {
        var _efecto = instance_create_layer(_rival.x, _rival.y - 20, "Instances", oAttackEffect);
        if (instance_exists(_efecto)) {
            _efecto.sprite_index = _spr_efecto;
            _efecto.target = _rival;
            _efecto.sigue_rival = false;
        }
    }
    
    instance_destroy();
    exit;
}

// --- COLISIÓN CON JUGADOR (oPlayer) ---
var _player = instance_place(x, y, oPlayer);
if (instance_exists(_player) && _player.player_index != owner_slot) {
    // 1. Aplicar daño
    if (variable_instance_exists(_player, "recibir_dano")) {
        _player.recibir_dano(damage, dir, 8);
    }
    
    // 2. Crear efecto visual (solo para Ralsei y Noelle en ataque básico)
    var _spr_efecto = -1;
    if (owner_slot == 2) _spr_efecto = sprAttackEffectRalsei; // Slot 2 = Ralsei
    else if (owner_slot == 3) _spr_efecto = sprAttackEffectRalsei; // Slot 3 = Noelle
    
    if (_spr_efecto != -1) {
        var _efecto = instance_create_layer(_player.x, _player.y - 20, "Instances", oAttackEffect);
        if (instance_exists(_efecto)) {
            _efecto.sprite_index = _spr_efecto;
            _efecto.target = _player;
            _efecto.sigue_rival = false;
        }
    }
    
    instance_destroy();
    exit;
}

// --- COLISIÓN CON LÁMPARA ---
var _lampara = instance_place(x, y, oTvLight);
if (instance_exists(_lampara)) {
    var _dir = sign(dir); 
    _lampara.swing_vel += _dir * _lampara.swing_empuje;
    instance_destroy();
}