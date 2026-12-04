// ==========================================
// oNetwork - STEP (CON TICK RATE)
// ==========================================
if (host_desconectado) {
    game_end();
    exit;
}

if (!jugadores_creados) {
    for (var i = 0; i < 4; i++) {
        var _char_id = player_chars[i];
        if (_char_id < 0) continue;
        if (!is_host && i != my_slot) continue;
        if (is_host && i > ds_list_size(client_sockets)) continue;

        var _target_slot_index = i + 1;
        var _spawn = noone;
        var _num_spawns = instance_number(oPlayerSpawn);
        
        for (var j = 0; j < _num_spawns; j++) {
            var _sp = instance_find(oPlayerSpawn, j);
            if (!variable_instance_exists(_sp, "slot_index")) _sp.slot_index = -1;
            if (_sp.slot_index == _target_slot_index) {
                _spawn = _sp;
                break;
            }
        }
        
        if (instance_exists(_spawn)) {
            if (i == my_slot) {
                var _new_player = instance_create_layer(_spawn.x, _spawn.y, "Instances", oPlayer);
                if (instance_exists(_new_player)) {
                    _new_player.player_index = i;
                    _new_player.character_id = _char_id;
                    _new_player.datos_personaje = obtener_datos_personaje(_char_id);
                    _new_player.max_hp = _new_player.datos_personaje.max_hp;
                    _new_player.hp = _new_player.max_hp;
                    _new_player.spd = _new_player.datos_personaje.spd;
                    _new_player.sprite_index = _new_player.datos_personaje.sprite_idle;
                    _new_player.mask_index = _new_player.datos_personaje.sprite_idle;
                    _new_player.image_xscale = _spawn.direccion;
                }
            } else {
                var _new_rival = instance_create_layer(_spawn.x, _spawn.y, "Instances", oRival);
                if (instance_exists(_new_rival)) {
                    _new_rival.player_index = i;
                    _new_rival.character_id = _char_id;
                    _new_rival.datos_personaje = obtener_datos_personaje(_char_id);
                    _new_rival.max_hp = _new_rival.datos_personaje.max_hp;
                    _new_rival.spd = _new_rival.datos_personaje.spd;
                    _new_rival.sprite_index = _new_rival.datos_personaje.sprite_idle;
                    _new_rival.mask_index = _new_rival.datos_personaje.sprite_idle;
                    _new_rival.image_xscale = _spawn.direccion;
                    
                    clients_map[? i] = _new_rival;
                }
            }
        }
    }
    
    if (!instance_exists(oIntro)) {
        if (instance_number(oPlayer) > 0 || instance_number(oRival) > 0) {
            var _intro = instance_create_layer(0, 0, "Instances", oIntro);
            show_debug_message("oIntro creado desde oNetwork.");
        }
    }
    jugadores_creados = true;
}

if (!instance_exists(oPlayer)) exit;
if (oPlayer.player_index < 0) exit;

// ==========================================
// TEMPORIZADORES DE RED
// ==========================================
pos_sync_timer++;
sprite_sync_timer++;

// ==========================================
// PAQUETE 1: POSICIÓN (cada 3 frames = 20 fps)
// ==========================================
if (pos_sync_timer >= 3) {
    pos_sync_timer = 0;

    var _pos_buff = buffer_create(13, buffer_fixed, 1);

    // 1. Posición del jugador local
    buffer_seek(_pos_buff, buffer_seek_start, 0);
    buffer_write(_pos_buff, buffer_u8,  1);
    buffer_write(_pos_buff, buffer_u8,  oPlayer.player_index);
    buffer_write(_pos_buff, buffer_f32, oPlayer.x);
    buffer_write(_pos_buff, buffer_f32, oPlayer.y);
    buffer_write(_pos_buff, buffer_s8,  oPlayer.image_xscale);
    buffer_write(_pos_buff, buffer_u8,  oPlayer.character_id);

    if (server_socket >= 0 && ds_list_size(client_sockets) > 0) {
        for (var i = 0; i < ds_list_size(client_sockets); i++) {
            network_send_packet(ds_list_find_value(client_sockets, i), _pos_buff, buffer_tell(_pos_buff));
        }
    } else if (socket >= 0) {
        network_send_packet(socket, _pos_buff, buffer_tell(_pos_buff));
    }

    // 2. Posición de los rivales vivos (solo el Host reenvía)
    if (server_socket >= 0 && ds_list_size(client_sockets) > 0) {
        with (oRival) {
            if (!estado_muerte) {
                buffer_seek(_pos_buff, buffer_seek_start, 0);
                buffer_write(_pos_buff, buffer_u8,  1);
                buffer_write(_pos_buff, buffer_u8,  player_index);
                buffer_write(_pos_buff, buffer_f32, x);
                buffer_write(_pos_buff, buffer_f32, y);
                buffer_write(_pos_buff, buffer_s8,  image_xscale);
                buffer_write(_pos_buff, buffer_u8,  character_id);

                for (var j = 0; j < ds_list_size(other.client_sockets); j++) {
                    network_send_packet(ds_list_find_value(other.client_sockets, j), _pos_buff, buffer_tell(_pos_buff));
                }
            }
        }
    }

    buffer_delete(_pos_buff);
}

// ==========================================
// PAQUETE 37: SYNC SPRITE (solo al cambiar o respaldo cada 20 frames)
// ==========================================
sprite_sync_timer++;
if (sprite_sync_timer >= 20) {
    sprite_sync_timer = 0;

    if (instance_exists(oPlayer)) {
        if (!variable_instance_exists(oPlayer, "last_net_spr") || oPlayer.sprite_index != oPlayer.last_net_spr) {
            oPlayer.last_net_spr = oPlayer.sprite_index;
            enviar_sync_sprite(oPlayer.player_index, oPlayer.sprite_index, oPlayer.image_index, oPlayer.image_speed, sign(oPlayer.image_xscale));
        }
    }

    if (server_socket >= 0 && ds_list_size(client_sockets) > 0) {
        with (oRival) {
            if (!estado_muerte) {
                if (!variable_instance_exists(id, "last_net_spr") || sprite_index != last_net_spr) {
                    last_net_spr = sprite_index;
                    other.enviar_sync_sprite(player_index, sprite_index, image_index, image_speed, sign(image_xscale));
                }
            }
        }
    }
}

// ==========================================
// PAQUETE 6: SYNC HP + MP (cada 30 frames = 2 fps)
// ==========================================
if (server_socket >= 0) {
    sync_timer++;
    if (sync_timer >= 30) {
        sync_timer = 0;
        var sync_buff = buffer_create(6, buffer_fixed, 1);
        buffer_seek(sync_buff, buffer_seek_start, 0);
        buffer_write(sync_buff, buffer_u8,  6);
        buffer_write(sync_buff, buffer_u8,  oPlayer.player_index);
        buffer_write(sync_buff, buffer_u16, oPlayer.hp);
        buffer_write(sync_buff, buffer_u16, oPlayer.mp);
        for (var i = 0; i < ds_list_size(client_sockets); i++) {
            network_send_packet(ds_list_find_value(client_sockets, i), sync_buff, buffer_tell(sync_buff));
        }
        buffer_delete(sync_buff);

        with (oRival) {
            if (!estado_muerte) {
                var r_sync = buffer_create(6, buffer_fixed, 1);
                buffer_seek(r_sync, buffer_seek_start, 0);
                buffer_write(r_sync, buffer_u8,  6);
                buffer_write(r_sync, buffer_u8,  player_index);
                buffer_write(r_sync, buffer_u16, hp);
                buffer_write(r_sync, buffer_u16, mp);
                for (var j = 0; j < ds_list_size(other.client_sockets); j++) {
                    network_send_packet(ds_list_find_value(other.client_sockets, j), r_sync, buffer_tell(r_sync));
                }
                buffer_delete(r_sync);
            }
        }
    }
}

// ==========================================
// PAQUETE 12: SYNC SHIELD HP (cada 30 frames = 2 fps)
// ==========================================
if (server_socket >= 0) {
    shield_sync_timer++;
    if (shield_sync_timer >= 30) {
        shield_sync_timer = 0;
        with (oShield) {
            other.enviar_sync_shield(x, y, hp);
        }
    }
}