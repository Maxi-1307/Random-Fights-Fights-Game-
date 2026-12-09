// ==========================================
// oNetwork - CREATE
// ==========================================
port = 6510;
ip = "127.0.0.1";
is_host = false;
my_slot = -1;

server_socket = -1;
socket = -1;

player_chars = [-1, -1, -1, -1, -1];
client_sockets = ds_list_create();
socket_to_slot = ds_map_create();
clients_map = ds_map_create();

// [FIX] Cargar sockets y datos de globales (vienen del lobby)
if (variable_global_exists("game_server") && global.game_server >= 0) {
    server_socket = global.game_server;
    is_host = true;
    my_slot = 0;
}
if (variable_global_exists("game_socket") && global.game_socket >= 0) {
    socket = global.game_socket;
    is_host = false;
    my_slot = global.game_my_slot;
}
if (is_host && variable_global_exists("game_client_sockets")) {
    client_sockets = global.game_client_sockets;
}
if (variable_global_exists("game_player_chars")) {
    player_chars = global.game_player_chars;
} else {
    player_chars[0] = 0;
    player_chars[1] = 1;
}

if (is_host) {
    for (var i = 0; i < ds_list_size(client_sockets); i++) {
        var _sock = ds_list_find_value(client_sockets, i);
        socket_to_slot[? _sock] = i + 1;
    }
}

// [FIX] Resetear variables de victoria al iniciar combate
global.combate_terminado = false;
global.ganador_slot = -1;

sync_timer = 0;
shield_sync_timer = 0;
pos_sync_timer = 0;
sprite_sync_timer = 0;
host_desconectado = false;
jugadores_creados = false;

// =========================================================================
// FUNCIONES DE RED (sin cambios, las de siempre)
// =========================================================================
// ... (aquí van todas las funciones: enviar_ataque, enviar_proyectil, etc.)

// =========================================================================
// FUNCIONES DE RED
// =========================================================================
function enviar_ataque(_slot, _char_id, _combo, _target_slot, _dir) {
    var buff = buffer_create(6, buffer_fixed, 1);
    buffer_seek(buff, buffer_seek_start, 0);
    buffer_write(buff, buffer_u8, 3);
    buffer_write(buff, buffer_u8, _slot);
    buffer_write(buff, buffer_u8, _char_id);
    buffer_write(buff, buffer_u8, _combo);
    buffer_write(buff, buffer_u8, _target_slot);
    buffer_write(buff, buffer_s8, _dir);
    if (server_socket >= 0 && ds_list_size(client_sockets) > 0) {
        for (var i = 0; i < ds_list_size(client_sockets); i++) {
            network_send_packet(ds_list_find_value(client_sockets, i), buff, buffer_tell(buff));
        }
    } else if (socket >= 0) {
        network_send_packet(socket, buff, buffer_tell(buff));
    }
    buffer_delete(buff);
}

enviar_proyectil = function(_x, _y, _dir, _spd, _dmg, _slot, _char_id, _es_magia = false) {
    var _buffer = buffer_create(20, buffer_fixed, 1);
    buffer_seek(_buffer, buffer_seek_start, 0);
    buffer_write(_buffer, buffer_u8,  5);
    buffer_write(_buffer, buffer_f32, _x);
    buffer_write(_buffer, buffer_f32, _y);
    buffer_write(_buffer, buffer_s8,  _dir);
    buffer_write(_buffer, buffer_f32, _spd);
    buffer_write(_buffer, buffer_u16, _dmg);
    buffer_write(_buffer, buffer_u8,  _slot);
    buffer_write(_buffer, buffer_u8,  _char_id);
    buffer_write(_buffer, buffer_u8,  (_es_magia ? 1 : 0));
    if (server_socket >= 0 && ds_list_size(client_sockets) > 0) {
        for (var i = 0; i < ds_list_size(client_sockets); i++) {
            network_send_packet(ds_list_find_value(client_sockets, i), _buffer, buffer_tell(_buffer));
        }
    } else if (socket >= 0) {
        network_send_packet(socket, _buffer, buffer_tell(_buffer));
    }
    buffer_delete(_buffer);
}

enviar_habilidad = function(_slot, _char_id, _spawn_x, _spawn_y, _dir, _es_magia) {
    var buff = buffer_create(14, buffer_fixed, 1);
    buffer_seek(buff, buffer_seek_start, 0);
    buffer_write(buff, buffer_u8,  11);
    buffer_write(buff, buffer_u8,  _slot);
    buffer_write(buff, buffer_u8,  _char_id);
    buffer_write(buff, buffer_f32, _spawn_x);
    buffer_write(buff, buffer_f32, _spawn_y);
    buffer_write(buff, buffer_s8,  _dir);
    
    var _es_esc = 0;
    if (instance_exists(oPlayer) && oPlayer.escudo_activo) _es_esc = 1;
    buffer_write(buff, buffer_u8, _es_esc); 
    buffer_write(buff, buffer_u8, (_es_magia ? 1 : 0));

    if (server_socket >= 0 && ds_list_size(client_sockets) > 0) {
        for (var i = 0; i < ds_list_size(client_sockets); i++) {
            network_send_packet(ds_list_find_value(client_sockets, i), buff, buffer_tell(buff));
        }
    } else if (socket >= 0) {
        network_send_packet(socket, buff, buffer_tell(buff));
    }
    buffer_delete(buff);
};

enviar_sync_shield = function(_x, _y, _hp) {
    var buff = buffer_create(11, buffer_fixed, 1);
    buffer_seek(buff, buffer_seek_start, 0);
    buffer_write(buff, buffer_u8,  12);
    buffer_write(buff, buffer_f32, _x);
    buffer_write(buff, buffer_f32, _y);
    buffer_write(buff, buffer_u16, _hp);
    if (server_socket >= 0 && ds_list_size(client_sockets) > 0) {
        for (var i = 0; i < ds_list_size(client_sockets); i++) {
            network_send_packet(ds_list_find_value(client_sockets, i), buff, buffer_tell(buff));
        }
    }
    buffer_delete(buff);
}

enviar_destruir_escudo = function(_x, _y) {
    var buff = buffer_create(9, buffer_fixed, 1);
    buffer_seek(buff, buffer_seek_start, 0);
    buffer_write(buff, buffer_u8,  13);
    buffer_write(buff, buffer_f32, _x);
    buffer_write(buff, buffer_f32, _y);
    if (server_socket >= 0 && ds_list_size(client_sockets) > 0) {
        for (var i = 0; i < ds_list_size(client_sockets); i++) {
            network_send_packet(ds_list_find_value(client_sockets, i), buff, buffer_tell(buff));
        }
    }
    buffer_delete(buff);
}

enviar_hit_shield = function(_x, _y, _dmg) {
    if (socket < 0) exit;
    var buff = buffer_create(11, buffer_fixed, 1);
    buffer_seek(buff, buffer_seek_start, 0);
    buffer_write(buff, buffer_u8,  14);
    buffer_write(buff, buffer_f32, _x);
    buffer_write(buff, buffer_f32, _y);
    buffer_write(buff, buffer_u16, _dmg);
    network_send_packet(socket, buff, buffer_tell(buff));
    buffer_delete(buff);
}

enviar_shield_flash = function(_x, _y) {
    var buff = buffer_create(9, buffer_fixed, 1);
    buffer_seek(buff, buffer_seek_start, 0);
    buffer_write(buff, buffer_u8,  15);
    buffer_write(buff, buffer_f32, _x);
    buffer_write(buff, buffer_f32, _y);
    if (server_socket >= 0 && ds_list_size(client_sockets) > 0) {
        for (var i = 0; i < ds_list_size(client_sockets); i++) {
            network_send_packet(ds_list_find_value(client_sockets, i), buff, buffer_tell(buff));
        }
    }
    buffer_delete(buff);
}

enviar_graze = function(_slot, _x, _y) {
    var buff = buffer_create(10, buffer_fixed, 1);
    buffer_seek(buff, buffer_seek_start, 0);
    buffer_write(buff, buffer_u8,  16);
    buffer_write(buff, buffer_u8,  _slot);
    buffer_write(buff, buffer_f32, _x);
    buffer_write(buff, buffer_f32, _y);
    if (server_socket >= 0 && ds_list_size(client_sockets) > 0) {
        for (var i = 0; i < ds_list_size(client_sockets); i++) {
            network_send_packet(ds_list_find_value(client_sockets, i), buff, buffer_tell(buff));
        }
    } else if (socket >= 0) {
        network_send_packet(socket, buff, buffer_tell(buff));
    }
    buffer_delete(buff);
}

enviar_habilidad_magica = function(_slot, _tipo, _x, _y, _hp, _mp, _es_inicio, _curado) {
    var buff = buffer_create(24, buffer_fixed, 1);
    buffer_seek(buff, buffer_seek_start, 0);
    buffer_write(buff, buffer_u8,  17);
    buffer_write(buff, buffer_u8,  _slot);
    buffer_write(buff, buffer_u8,  _tipo);
    buffer_write(buff, buffer_f32, _x);
    buffer_write(buff, buffer_f32, _y);
    buffer_write(buff, buffer_u16, _hp);
    buffer_write(buff, buffer_u16, _mp);
    buffer_write(buff, buffer_u8,  _es_inicio);
    buffer_write(buff, buffer_u16, _curado);
    
    if (instance_exists(oPlayer)) {
        buffer_write(buff, buffer_u16, oPlayer.sprite_index);
        buffer_write(buff, buffer_u16, oPlayer.image_index);
    } else {
        buffer_write(buff, buffer_u16, 0);
        buffer_write(buff, buffer_u16, 0);
    }

    if (server_socket >= 0 && ds_list_size(client_sockets) > 0) {
        for (var i = 0; i < ds_list_size(client_sockets); i++) {
            network_send_packet(ds_list_find_value(client_sockets, i), buff, buffer_tell(buff));
        }
    } else if (socket >= 0) {
        network_send_packet(socket, buff, buffer_tell(buff));
    }
    buffer_delete(buff);
}

avisar_muerte = function(_slot) {
    if (socket < 0) exit;
    var buff = buffer_create(2, buffer_fixed, 1);
    buffer_seek(buff, buffer_seek_start, 0);
    buffer_write(buff, buffer_u8, 9);
    buffer_write(buff, buffer_u8, _slot);
    network_send_packet(socket, buff, buffer_tell(buff));
    buffer_delete(buff);
}

iniciar_muerte = function(_slot) {
    if (server_socket < 0) exit;
    
    // --- MATAR AL JUGADOR LOCAL (HOST) ---
    with (oPlayer) {
        if (player_index == _slot && !estado_muerte) {
            vidas = max(0, vidas - 1);
            hp = 0;
            estado_muerte = true;
            mask_index = -1;
            
            if (vidas > 0) {
                respawn_timer = 120;
                visible = false;
                h_speed = 0; v_speed = 0; h_speed_push = 0;
            } else {
                respawn_timer = 0;
                visible = false;
            }
        }
    }
    
    // --- MATAR AL RIVAL (JUGADOR DE RED) ---
    with (oRival) {
        if (player_index == _slot && !estado_muerte) {
            vidas = max(0, vidas - 1);
            hp = 0;
            estado_muerte = true;
            mask_index = -1;
            
            if (vidas > 0) {
                respawn_timer = 120;
                visible = false;
                h_speed_push = 0;
            } else {
                respawn_timer = 0;
                visible = false;
            }
        }
    }
    
    // --- ENVIAR PAQUETE 7 A LOS CLIENTES ---
    var buff = buffer_create(2, buffer_fixed, 1);
    buffer_seek(buff, buffer_seek_start, 0);
    buffer_write(buff, buffer_u8, 7);
    buffer_write(buff, buffer_u8, _slot);
    for (var i = 0; i < ds_list_size(client_sockets); i++) {
        network_send_packet(ds_list_find_value(client_sockets, i), buff, buffer_tell(buff));
    }
    buffer_delete(buff);
}

respawnar_jugador = function(_slot, _char_id) {
    if (server_socket < 0) exit;
    var _spawn_x = room_width  / 2;
    var _spawn_y = room_height / 2;
    if (instance_exists(oRespawnTrigger)) {
        var _trig = instance_find(oRespawnTrigger, 0);
        _spawn_x = _trig.x; _spawn_y = _trig.y;
    }
    
    // --- CORRECCIÓN PARA oPlayer ---
    with (oPlayer) {
        if (player_index == _slot) {
            if (x > room_width || y > room_height) {
                x = _spawn_x;
                y = _spawn_y;
            } else {
                x = _spawn_x;
                y = _spawn_y;
            }
            
            hp = max_hp; mp = 100;
            estado_muerte = false; invuln_timer = 60; visible = true;
            sprite_index = datos_personaje.sprite_idle;
            mask_index = datos_personaje.sprite_idle;
            image_index = 0; h_speed = 0; v_speed = 0; h_speed_push = 0;
            state = ESTADO.NORMAL;
            grav = 0.4;
            
            paralizado_timer = 0;
            quemadura_timer = 0;
            quemadura_tick_timer = 0;
            congelado_timer = 0;
            damage_sprite_timer = 0;
            sprite_idle_guardado = -1;
            flash_timer = 0;
            image_speed = 1;
            puedo_atacar = true;
            cooldown_ataque = 0;
            habilidad_v_activa = false;
            escudo_activo = false;
            dash_timer = 0;
            hide_timer = 0;
            fb_fase = 0;
            if (instance_exists(fb_hitbox)) instance_destroy(fb_hitbox);
            fb_hitbox = noone;
            omega_timer = 0;
            omega_parpadeo_timer = 0;
            omega_parry_timer = 0;
            omega_sfx_fase = 0;
            if (omega_sfx_playing != -1) audio_stop_sound(omega_sfx_playing);
            if (omega_sfx_jarona_playing != -1) audio_stop_sound(omega_sfx_jarona_playing);
        }
    }
    
    // --- CORRECCIÓN PARA oRival ---
    with (oRival) {
        if (player_index == _slot) {
            if (x > room_width || y > room_height) {
                x = _spawn_x;
                y = _spawn_y;
            } else {
                x = _spawn_x;
                y = _spawn_y;
            }
            
            hp = max_hp; mp = 100;
            estado_muerte = false; invuln_timer = 60; visible = true; h_speed_push = 0;
            state = ESTADO_RIVAL.NORMAL;
            sprite_index = datos_personaje.sprite_idle;
            mask_index = datos_personaje.sprite_idle;
            image_index = 0;
            image_speed = 1;
            
            paralizado_timer = 0;
            congelado_timer = 0;
            quemadura_timer = 0;
            quemadura_tick_timer = 0;
            damage_sprite_timer = 0;
            sprite_idle_guardado = -1;
            flash_timer = 0;
            habilidad_v_activa = false;
            escudo_activo = false;
            dash_timer = 0;
            if (instance_exists(inst_graze)) inst_graze.flash_timer = 0;
        }
    }
    
    // Enviar paquete de respawn a los clientes
    var buff = buffer_create(11, buffer_fixed, 1);
    buffer_seek(buff, buffer_seek_start, 0);
    buffer_write(buff, buffer_u8,  8);
    buffer_write(buff, buffer_u8,  _slot);
    buffer_write(buff, buffer_f32, _spawn_x);
    buffer_write(buff, buffer_f32, _spawn_y);
    for (var i = 0; i < ds_list_size(client_sockets); i++) {
        network_send_packet(ds_list_find_value(client_sockets, i), buff, buffer_tell(buff));
    }
    buffer_delete(buff);
}

enviar_paralisis = function(_slot, _duracion) {
    var buff = buffer_create(4, buffer_fixed, 1);
    buffer_seek(buff, buffer_seek_start, 0);
    buffer_write(buff, buffer_u8,  18);
    buffer_write(buff, buffer_u8,  _slot);
    buffer_write(buff, buffer_u16, _duracion);
    if (server_socket >= 0 && ds_list_size(client_sockets) > 0) {
        for (var i = 0; i < ds_list_size(client_sockets); i++) {
            network_send_packet(ds_list_find_value(client_sockets, i), buff, buffer_tell(buff));
        }
    } else if (socket >= 0) {
        network_send_packet(socket, buff, buffer_tell(buff));
    }
    buffer_delete(buff);
}

enviar_congelado = function(_slot, _duracion) {
    var buff = buffer_create(4, buffer_fixed, 1);
    buffer_seek(buff, buffer_seek_start, 0);
    buffer_write(buff, buffer_u8, 41);
    buffer_write(buff, buffer_u8, _slot);
    buffer_write(buff, buffer_u16, _duracion);
    if (server_socket >= 0 && ds_list_size(client_sockets) > 0) {
        for (var i = 0; i < ds_list_size(client_sockets); i++) {
            network_send_packet(ds_list_find_value(client_sockets, i), buff, buffer_tell(buff));
        }
    } else if (socket >= 0) {
        network_send_packet(socket, buff, buffer_tell(buff));
    }
    buffer_delete(buff);
};

enviar_piruette = function(_slot, _efecto) {
    var buff = buffer_create(3, buffer_fixed, 1);
    buffer_seek(buff, buffer_seek_start, 0);
    buffer_write(buff, buffer_u8, 19);
    buffer_write(buff, buffer_u8, _slot);
    buffer_write(buff, buffer_u8, _efecto);
    if (server_socket >= 0 && ds_list_size(client_sockets) > 0) {
        for (var i = 0; i < ds_list_size(client_sockets); i++) {
            network_send_packet(ds_list_find_value(client_sockets, i), buff, buffer_tell(buff));
        }
    } else if (socket >= 0) {
        network_send_packet(socket, buff, buffer_tell(buff));
    }
    buffer_delete(buff);
}

enviar_piruette_solicitud = function(_slot) {
    if (socket < 0) exit;
    var buff = buffer_create(2, buffer_fixed, 1);
    buffer_seek(buff, buffer_seek_start, 0);
    buffer_write(buff, buffer_u8, 20);
    buffer_write(buff, buffer_u8, _slot);
    network_send_packet(socket, buff, buffer_tell(buff));
    buffer_delete(buff);
}

enviar_dash = function(_slot, _xscale, _duracion) {
    var buff = buffer_create(5, buffer_fixed, 1);
    buffer_seek(buff, buffer_seek_start, 0);
    buffer_write(buff, buffer_u8, 21);
    buffer_write(buff, buffer_u8, _slot);
    buffer_write(buff, buffer_s8, _xscale);
    buffer_write(buff, buffer_u8, _duracion);
    if (server_socket >= 0 && ds_list_size(client_sockets) > 0) {
        for (var i = 0; i < ds_list_size(client_sockets); i++) {
            network_send_packet(ds_list_find_value(client_sockets, i), buff, buffer_tell(buff));
        }
    } else if (socket >= 0) {
        network_send_packet(socket, buff, buffer_tell(buff));
    }
    buffer_delete(buff);
}

enviar_hide = function(_slot, _activo) {
    var buff = buffer_create(3, buffer_fixed, 1);
    buffer_seek(buff, buffer_seek_start, 0);
    buffer_write(buff, buffer_u8, 22);
    buffer_write(buff, buffer_u8, _slot);
    buffer_write(buff, buffer_u8, _activo);
    if (server_socket >= 0 && ds_list_size(client_sockets) > 0) {
        for (var i = 0; i < ds_list_size(client_sockets); i++) {
            network_send_packet(ds_list_find_value(client_sockets, i), buff, buffer_tell(buff));
        }
    } else if (socket >= 0) {
        network_send_packet(socket, buff, buffer_tell(buff));
    }
    buffer_delete(buff);
}

enviar_susie_agarre = function(_slot_susie, _slot_target, _dir) {
    var buff = buffer_create(4, buffer_fixed, 1);
    buffer_seek(buff, buffer_seek_start, 0);
    buffer_write(buff, buffer_u8, 23);
    buffer_write(buff, buffer_u8, _slot_susie);
    buffer_write(buff, buffer_u8, _slot_target);
    buffer_write(buff, buffer_s8, _dir);
    if (server_socket >= 0 && ds_list_size(client_sockets) > 0) {
        for (var i = 0; i < ds_list_size(client_sockets); i++) {
            network_send_packet(ds_list_find_value(client_sockets, i), buff, buffer_tell(buff));
        }
    } else if (socket >= 0) {
        network_send_packet(socket, buff, buffer_tell(buff));
    }
    buffer_delete(buff);
}

enviar_susie_lanzamiento = function(_slot_target, _dir, _distancia) {
    var buff = buffer_create(6, buffer_fixed, 1);
    buffer_seek(buff, buffer_seek_start, 0);
    buffer_write(buff, buffer_u8, 24);
    buffer_write(buff, buffer_u8, _slot_target);
    buffer_write(buff, buffer_s8, _dir);
    buffer_write(buff, buffer_u16, _distancia);
    if (server_socket >= 0 && ds_list_size(client_sockets) > 0) {
        for (var i = 0; i < ds_list_size(client_sockets); i++) {
            network_send_packet(ds_list_find_value(client_sockets, i), buff, buffer_tell(buff));
        }
    } else if (socket >= 0) {
        network_send_packet(socket, buff, buffer_tell(buff));
    }
    buffer_delete(buff);
}

enviar_aereo = function(_slot, _estado) {
    var buff = buffer_create(3, buffer_fixed, 1);
    buffer_seek(buff, buffer_seek_start, 0);
    buffer_write(buff, buffer_u8, 26);
    buffer_write(buff, buffer_u8, _slot);
    buffer_write(buff, buffer_u8, _estado);
    if (server_socket >= 0 && ds_list_size(client_sockets) > 0) {
        for (var i = 0; i < ds_list_size(client_sockets); i++) {
            network_send_packet(ds_list_find_value(client_sockets, i), buff, buffer_tell(buff));
        }
    } else if (socket >= 0) {
        network_send_packet(socket, buff, buffer_tell(buff));
    }
    buffer_delete(buff);
}

enviar_susie_fin = function(_slot_susie) {
    var buff = buffer_create(2, buffer_fixed, 1);
    buffer_seek(buff, buffer_seek_start, 0);
    buffer_write(buff, buffer_u8, 27);
    buffer_write(buff, buffer_u8, _slot_susie);
    if (server_socket >= 0 && ds_list_size(client_sockets) > 0) {
        for (var i = 0; i < ds_list_size(client_sockets); i++) {
            network_send_packet(ds_list_find_value(client_sockets, i), buff, buffer_tell(buff));
        }
    } else if (socket >= 0) {
        network_send_packet(socket, buff, buffer_tell(buff));
    }
    buffer_delete(buff);
}

enviar_dano_directo = function(_slot_target, _dano, _dir, _fuerza) {
    if (socket < 0) exit;
    var buff = buffer_create(8, buffer_fixed, 1);
    buffer_seek(buff, buffer_seek_start, 0);
    buffer_write(buff, buffer_u8,  28);
    buffer_write(buff, buffer_u8,  _slot_target);
    buffer_write(buff, buffer_u16, _dano);
    buffer_write(buff, buffer_s8,  _dir);
    buffer_write(buff, buffer_u16, _fuerza);
    network_send_packet(socket, buff, buffer_tell(buff));
    buffer_delete(buff);
}

enviar_omega_flowery = function(_slot, _fase, _x, _y) {
    var buff = buffer_create(11, buffer_fixed, 1);
    buffer_seek(buff, buffer_seek_start, 0);
    buffer_write(buff, buffer_u8,  30);
    buffer_write(buff, buffer_u8,  _slot);
    buffer_write(buff, buffer_u8,  _fase);
    buffer_write(buff, buffer_f32, _x);
    buffer_write(buff, buffer_f32, _y);
    if (server_socket >= 0 && ds_list_size(client_sockets) > 0) {
        for (var i = 0; i < ds_list_size(client_sockets); i++) {
            network_send_packet(ds_list_find_value(client_sockets, i), buff, buffer_tell(buff));
        }
    } else if (socket >= 0) {
        network_send_packet(socket, buff, buffer_tell(buff));
    }
    buffer_delete(buff);
}

enviar_omega_deflect = function(_slot) {
    var buff = buffer_create(2, buffer_fixed, 1);
    buffer_seek(buff, buffer_seek_start, 0);
    buffer_write(buff, buffer_u8, 31);
    buffer_write(buff, buffer_u8, _slot);
    if (server_socket >= 0 && ds_list_size(client_sockets) > 0) {
        for (var i = 0; i < ds_list_size(client_sockets); i++) {
            network_send_packet(ds_list_find_value(client_sockets, i), buff, buffer_tell(buff));
        }
    } else if (socket >= 0) {
        network_send_packet(socket, buff, buffer_tell(buff));
    }
    buffer_delete(buff);
}

enviar_hurt = function(_slot) {
    var buff = buffer_create(2, buffer_fixed, 1);
    buffer_seek(buff, buffer_seek_start, 0);
    buffer_write(buff, buffer_u8, 32);
    buffer_write(buff, buffer_u8, _slot);
    if (server_socket >= 0 && ds_list_size(client_sockets) > 0) {
        for (var i = 0; i < ds_list_size(client_sockets); i++) {
            network_send_packet(ds_list_find_value(client_sockets, i), buff, buffer_tell(buff));
        }
    } else if (socket >= 0) {
        network_send_packet(socket, buff, buffer_tell(buff));
    }
    buffer_delete(buff);
}

enviar_sprite = function(_slot, _sprite, _index, _xscale) {
    var buff = buffer_create(10, buffer_fixed, 1);
    buffer_seek(buff, buffer_seek_start, 0);
    buffer_write(buff, buffer_u8, 33);
    buffer_write(buff, buffer_u8, _slot);
    buffer_write(buff, buffer_u16, _sprite);
    buffer_write(buff, buffer_u16, _index);
    buffer_write(buff, buffer_s8, _xscale);
    if (server_socket >= 0 && ds_list_size(client_sockets) > 0) {
        for (var i = 0; i < ds_list_size(client_sockets); i++) {
            network_send_packet(ds_list_find_value(client_sockets, i), buff, buffer_tell(buff));
        }
    } else if (socket >= 0) {
        network_send_packet(socket, buff, buffer_tell(buff));
    }
    buffer_delete(buff);
}

enviar_plataforma_sync = function(_plat_index, _y) {
    var buff = buffer_create(6, buffer_fixed, 1);
    buffer_seek(buff, buffer_seek_start, 0);
    buffer_write(buff, buffer_u8,  34);
    buffer_write(buff, buffer_u8,  _plat_index);
    buffer_write(buff, buffer_f32, _y);
    if (server_socket >= 0 && ds_list_size(client_sockets) > 0) {
        for (var i = 0; i < ds_list_size(client_sockets); i++) {
            network_send_packet(ds_list_find_value(client_sockets, i), buff, buffer_tell(buff));
        }
    }
    buffer_delete(buff);
}

enviar_quemadura = function(_slot, _dano, _duracion, _frecuencia) {
    var buff = buffer_create(8, buffer_fixed, 1);
    buffer_seek(buff, buffer_seek_start, 0);
    buffer_write(buff, buffer_u8, 35);
    buffer_write(buff, buffer_u8, _slot);
    buffer_write(buff, buffer_u16, _dano);
    buffer_write(buff, buffer_u16, _duracion);
    buffer_write(buff, buffer_u16, _frecuencia);
    if (server_socket >= 0 && ds_list_size(client_sockets) > 0) {
        for (var i = 0; i < ds_list_size(client_sockets); i++) {
            network_send_packet(ds_list_find_value(client_sockets, i), buff, buffer_tell(buff));
        }
    } else if (socket >= 0) {
        network_send_packet(socket, buff, buffer_tell(buff));
    }
    buffer_delete(buff);
}

enviar_sync_sprite = function(_slot, _spr, _index, _spd, _xscl) {
    var buff = buffer_create(16, buffer_fixed, 1);
    buffer_seek(buff, buffer_seek_start, 0);
    buffer_write(buff, buffer_u8, 37);
    buffer_write(buff, buffer_u8, _slot);
    buffer_write(buff, buffer_u16, _spr);
    buffer_write(buff, buffer_u16, _index);
    buffer_write(buff, buffer_f32, _spd);
    buffer_write(buff, buffer_s8, _xscl);
    if (server_socket >= 0 && ds_list_size(client_sockets) > 0) {
        for (var i = 0; i < ds_list_size(client_sockets); i++) {
            network_send_packet(ds_list_find_value(client_sockets, i), buff, buffer_tell(buff));
        }
    } else if (socket >= 0) {
        network_send_packet(socket, buff, buffer_tell(buff));
    }
    buffer_delete(buff);
};

enviar_efecto_ataque = function(_x, _y, _char_id) {
    var buff = buffer_create(10, buffer_fixed, 1);
    buffer_seek(buff, buffer_seek_start, 0);
    buffer_write(buff, buffer_u8,  40);
    buffer_write(buff, buffer_f32, _x);
    buffer_write(buff, buffer_f32, _y);
    buffer_write(buff, buffer_u8,  _char_id);
    if (server_socket >= 0 && ds_list_size(client_sockets) > 0) {
        for (var i = 0; i < ds_list_size(client_sockets); i++) {
            network_send_packet(ds_list_find_value(client_sockets, i), buff, buffer_tell(buff));
        }
    } else if (socket >= 0) {
        network_send_packet(socket, buff, buffer_tell(buff));
    }
    buffer_delete(buff);
};

if (!instance_exists(oIntro)) {
    var _intro = instance_create_layer(0, 0, "Instances", oIntro);
    _intro.player_chars_from_network = player_chars;
}