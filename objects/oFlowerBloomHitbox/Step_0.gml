// ==========================================
// oFloweryBloomHitbox - STEP
// ==========================================
timer++;
tick_timer++;

// Seguir al dueño mientras exista (el cono se mueve con el jugador)
if (instance_exists(owner_inst)) {
    x = owner_inst.x;
    y = owner_inst.y - 20;
    var _face_owner = sign(owner_inst.image_xscale);
    if (_face_owner == 0) _face_owner = direction_dir;
    direction_dir = _face_owner;
}

// Terminar
if (timer >= duracion) {
    ds_list_destroy(objetivos_golpeados);
    instance_destroy();
    exit;
}

// ===== TICK: PÉTALOS PRIMERO, LUEGO DAÑO =====
if (tick_timer >= frecuencia_tick) {
    tick_timer = 0;
    oleada_actual++;

    // ------------------------------------------
    // 1. GENERAR PÉTALOS (SIEMPRE, sin importar targets)
    // ------------------------------------------
    for (var _p = 0; _p < petalos_por_tick; _p++) {
        var _px_rand = random_range(0, longitud * 0.8);
        var _py_rand = random_range(-altura * 0.8, altura * 0.8);
        
        var _petalo_x = x + (direction_dir * _px_rand);
        var _petalo_y = y + _py_rand;
        
        var _petalo = instance_create_layer(_petalo_x, _petalo_y, "Instances", oPetal);
        if (instance_exists(_petalo)) {
            _petalo.h_speed = direction_dir * random_range(1, 3);
            _petalo.v_speed = random_range(-2, 2);
        }
    }

    // ------------------------------------------
    // 2. DETECCIÓN DE DAÑO
    // ------------------------------------------
    // Recopilar targets válidos (oRival si soy player, oPlayer si soy rival)
    var _targets = [];
    
    if (owner_es_player) {
        // El dueño es un oPlayer -> los targets son todos los oRival
        with (oRival) {
            array_push(_targets, id);
        }
    } else {
        // El dueño es un oRival -> el target es el oPlayer local
        with (oPlayer) {
            array_push(_targets, id);
        }
    }
    
    for (var _t = 0; _t < array_length(_targets); _t++) {
        var _target = _targets[_t];
        if (!instance_exists(_target)) continue;
        if (_target.estado_muerte) continue;
        
        // ✅ CORRECCIÓN: usar la variable correcta según el tipo
        var _target_slot = (_target.object_index == oPlayer) ? _target.player_index : _target.player_index;
        if (owner_slot == _target_slot) continue; // No dañarme a mí mismo
        
        var _dx = _target.x - x;
        var _dy = _target.y - y;
        
        var _dist_adelante = _dx * direction_dir;
        var _dist_lateral = abs(_dy);
        
        // Dentro del cono
        if (_dist_adelante > 0 && _dist_adelante < longitud && _dist_lateral < altura) {
            var _dir_hit = sign(_dx);
            if (_dir_hit == 0) _dir_hit = direction_dir;
            
            _target.recibir_dano(damage, _dir_hit, 0);
            
            // Parálisis solo la primera vez
            if (!ds_list_find_index(objetivos_golpeados, _target_slot)) {
                _target.paralizado_timer = max(_target.paralizado_timer, paralisis_duracion);
                ds_list_add(objetivos_golpeados, _target_slot);
            }
            
            // Red: si soy host y el target es un rival (cliente), avisar
            if (instance_exists(oNetwork)) {
                if (oNetwork.server_socket >= 0 && _target.object_index == oRival) {
                    oNetwork.enviar_dano_directo(_target.player_index, damage, _dir_hit, 0);
                }
            }
        }
    }
}