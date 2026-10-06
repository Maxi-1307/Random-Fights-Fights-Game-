// =========================================================================
// oNetwork - Async Networking Event
// =========================================================================

var _type = async_load[? "type"];

// 1. NUEVA CONEXIÓN
if (_type == network_type_connect) {
    var sock = async_load[? "socket"];
    ds_list_add(client_sockets, sock);

    var assigned_slot = ds_list_size(client_sockets) + 1;
    var assigned_char = assigned_slot - 1;

    socket_to_slot[? sock] = assigned_slot;

    var char_buff = buffer_create(3, buffer_fixed, 1);
    buffer_seek(char_buff, buffer_seek_start, 0);
    buffer_write(char_buff, buffer_u8, 2);
    buffer_write(char_buff, buffer_u8, assigned_slot);
    buffer_write(char_buff, buffer_u8, assigned_char);

    network_send_packet(sock, char_buff, buffer_tell(char_buff));
    buffer_delete(char_buff);
}

// 2. DESCONEXIÓN
if (_type == network_type_disconnect) {
    var sock = async_load[? "socket"];

    if (socket >= 0 && sock == socket) {
        host_desconectado = true;
        exit;
    }

    if (ds_map_exists(socket_to_slot, sock)) {
        var disconnected_slot = socket_to_slot[? sock];

        if (ds_map_exists(clients_map, disconnected_slot)) {
            var inst = clients_map[? disconnected_slot];
            if (instance_exists(inst)) instance_destroy(inst);
            ds_map_delete(clients_map, disconnected_slot);
        }

        ds_map_delete(socket_to_slot, sock);
        var index = ds_list_find_index(client_sockets, sock);
        if (index != -1) ds_list_delete(client_sockets, index);

        if (server_socket >= 0) {
            var dc_buff = buffer_create(2, buffer_fixed, 1);
            buffer_seek(dc_buff, buffer_seek_start, 0);
            buffer_write(dc_buff, buffer_u8, 4);
            buffer_write(dc_buff, buffer_u8, disconnected_slot);

            for (var i = 0; i < ds_list_size(client_sockets); i++) {
                network_send_packet(ds_list_find_value(client_sockets, i), dc_buff, buffer_tell(dc_buff));
            }
            buffer_delete(dc_buff);
        }
    }
}

// 3. RECEPCIÓN DE DATOS
if (_type == network_type_data) {
    var buff = async_load[? "buffer"];
    buffer_seek(buff, buffer_seek_start, 0);

    var packet_id = buffer_read(buff, buffer_u8);

    // PAQUETE 1: POSICIÓN
    if (packet_id == 1) {
        var net_slot     = buffer_read(buff, buffer_u8);
        var rival_x      = buffer_read(buff, buffer_f32);
        var rival_y      = buffer_read(buff, buffer_f32);
        var rival_xscale = buffer_read(buff, buffer_s8);
        var rival_char   = buffer_read(buff, buffer_u8);

        if (instance_exists(oPlayer) && oPlayer.player_index != net_slot) {
            var inst = noone;
            if (!ds_map_exists(clients_map, net_slot)) {
                inst = instance_create_layer(rival_x, rival_y, "Instances", oRival);
                clients_map[? net_slot] = inst;
            } else {
                inst = clients_map[? net_slot];
            }

            if (instance_exists(inst)) {
                inst.x = rival_x;
                inst.y = rival_y;
                inst.image_xscale = rival_xscale;
                if (inst.character_id != rival_char) {
                    inst.character_id = rival_char;
                    inst.datos_personaje = obtener_datos_personaje(rival_char);
                    inst.max_hp = inst.datos_personaje.max_hp;
                }
                inst.player_index = net_slot;

                if (variable_instance_exists(inst, "inst_graze")
                    && instance_exists(inst.inst_graze)) {
                    inst.inst_graze.owner_slot = net_slot;
                }
            }
        }

        if (server_socket >= 0) {
            var sender_sock = async_load[? "id"];
            var relay_buff  = buffer_create(13, buffer_fixed, 1);
            buffer_seek(relay_buff, buffer_seek_start, 0);

            buffer_write(relay_buff, buffer_u8,  1);
            buffer_write(relay_buff, buffer_u8,  net_slot);
            buffer_write(relay_buff, buffer_f32, rival_x);
            buffer_write(relay_buff, buffer_f32, rival_y);
            buffer_write(relay_buff, buffer_s8,  rival_xscale);
            buffer_write(relay_buff, buffer_u8,  rival_char);

            for (var i = 0; i < ds_list_size(client_sockets); i++) {
                var target_sock = ds_list_find_value(client_sockets, i);
                if (target_sock == sender_sock) continue;

                if (ds_map_exists(socket_to_slot, target_sock)) {
                    var target_slot = socket_to_slot[? target_sock];
                    if (target_slot == net_slot) continue;
                }

                network_send_packet(target_sock, relay_buff, buffer_tell(relay_buff));
            }
            buffer_delete(relay_buff);
        }
    }

    // PAQUETE 2: CONFIGURACIÓN
    if (packet_id == 2 && socket >= 0) {
        var my_slot = buffer_read(buff, buffer_u8);
        var my_char = buffer_read(buff, buffer_u8);

        if (instance_exists(oPlayer)) {
            oPlayer.player_index    = my_slot;
            oPlayer.character_id    = my_char;
            oPlayer.datos_personaje = obtener_datos_personaje(my_char);
            oPlayer.max_hp          = oPlayer.datos_personaje.max_hp;
            oPlayer.hp              = oPlayer.max_hp;
            oPlayer.mp              = 0;
            oPlayer.vidas           = 3;

            if (variable_instance_exists(oPlayer, "inst_graze")
                && instance_exists(oPlayer.inst_graze)) {
                oPlayer.inst_graze.owner_slot = my_slot;
            }
        }
    }

    // PAQUETE 3: ATAQUE
    if (packet_id == 3) {
        var atk_slot    = buffer_read(buff, buffer_u8);
        var atk_char    = buffer_read(buff, buffer_u8);
        var atk_comb    = buffer_read(buff, buffer_u8);
        var target_slot = buffer_read(buff, buffer_u8);
        var hit_dir     = buffer_read(buff, buffer_s8);

        var _es_mio = instance_exists(oPlayer) && (atk_slot == oPlayer.player_index);

        if (server_socket >= 0 && !_es_mio && target_slot != 0) {
            if (ds_map_exists(clients_map, atk_slot)) {
                var _inst_atk = clients_map[? atk_slot];
                if (instance_exists(_inst_atk)) {
                    _inst_atk.mp = min(_inst_atk.max_mp, _inst_atk.mp + 4);
                }
            }
        }

        if (server_socket >= 0 && _es_mio && target_slot != 0) {
            oPlayer.mp = min(oPlayer.max_mp, oPlayer.mp + 4);
        }

        if (!_es_mio && instance_exists(oPlayer) && target_slot == oPlayer.player_index) {
            oPlayer.recibir_dano(20, hit_dir, 10);
        }

        if (ds_map_exists(clients_map, target_slot)) {
            var _inst_target = clients_map[? target_slot];
            if (instance_exists(_inst_target)) {
                _inst_target.recibir_dano(20, hit_dir, 10);
            }
        }

        if (!_es_mio && ds_map_exists(clients_map, atk_slot)) {
            var _inst_rival = clients_map[? atk_slot];
            if (instance_exists(_inst_rival)) {
                _inst_rival.ejecutar_ataque_red(atk_comb);
            }
        }

        if (server_socket >= 0) {
            var sender_sock = async_load[? "id"];
            var relay_buff  = buffer_create(6, buffer_fixed, 1);
            buffer_seek(relay_buff, buffer_seek_start, 0);
            buffer_write(relay_buff, buffer_u8, 3);
            buffer_write(relay_buff, buffer_u8, atk_slot);
            buffer_write(relay_buff, buffer_u8, atk_char);
            buffer_write(relay_buff, buffer_u8, atk_comb);
            buffer_write(relay_buff, buffer_u8, target_slot);
            buffer_write(relay_buff, buffer_s8, hit_dir);

            for (var i = 0; i < ds_list_size(client_sockets); i++) {
                var target_sock = ds_list_find_value(client_sockets, i);
                if (target_sock == sender_sock) continue;

                if (ds_map_exists(socket_to_slot, target_sock)) {
                    var target_slot_dst = socket_to_slot[? target_sock];
                    if (target_slot_dst == atk_slot) continue;
                }

                network_send_packet(target_sock, relay_buff, buffer_tell(relay_buff));
            }
            buffer_delete(relay_buff);
        }
    }

    // PAQUETE 4: ELIMINAR DESCONECTADO
    if (packet_id == 4) {
        var dc_slot = buffer_read(buff, buffer_u8);

        if (ds_map_exists(clients_map, dc_slot)) {
            var inst_to_destroy = clients_map[? dc_slot];
            if (instance_exists(inst_to_destroy)) {
                instance_destroy(inst_to_destroy);
            }
            ds_map_delete(clients_map, dc_slot);
        }
    }

    // PAQUETE 5: PROYECTIL
    if (packet_id == 5) {
        var _px    = buffer_read(buff, buffer_f32);
        var _py    = buffer_read(buff, buffer_f32);
        var _pdir  = buffer_read(buff, buffer_s8);
        var _pspd  = buffer_read(buff, buffer_f32);
        var _pdmg  = buffer_read(buff, buffer_u16);
        var _pslot = buffer_read(buff, buffer_u8);
        var _pchar = buffer_read(buff, buffer_u8);

        var _es_mio = instance_exists(oPlayer) && (_pslot == oPlayer.player_index);

        if (!_es_mio) {
            var _proj = instance_create_layer(_px, _py, "Instances", oProjectile);
            if (instance_exists(_proj)) {
                var _datos = obtener_datos_personaje(_pchar);
                if (variable_struct_exists(_datos, "sprite_proyectil")
                    && sprite_exists(_datos.sprite_proyectil)) {
                    _proj.sprite_index = _datos.sprite_proyectil;
                } else if (sprite_exists(sprRalseiBullet)) {
                    _proj.sprite_index = sprRalseiBullet;
                }

                _proj.dir          = _pdir;
                _proj.spd          = _pspd;
                _proj.image_xscale = _pdir;
                _proj.damage       = _pdmg;
                _proj.owner_slot   = _pslot;
                _proj.owner_id     = _pslot;

                if (ds_map_exists(clients_map, _pslot)) {
                    _proj.owner_inst = clients_map[? _pslot];
                } else {
                    _proj.owner_inst = noone;
                }
            }
        }

        if (server_socket >= 0) {
            var sender_sock = async_load[? "id"];
            var relay_buff  = buffer_create(18, buffer_fixed, 1);
            buffer_seek(relay_buff, buffer_seek_start, 0);

            buffer_write(relay_buff, buffer_u8,  5);
            buffer_write(relay_buff, buffer_f32, _px);
            buffer_write(relay_buff, buffer_f32, _py);
            buffer_write(relay_buff, buffer_s8,  _pdir);
            buffer_write(relay_buff, buffer_f32, _pspd);
            buffer_write(relay_buff, buffer_u16, _pdmg);
            buffer_write(relay_buff, buffer_u8,  _pslot);
            buffer_write(relay_buff, buffer_u8,  _pchar);

            for (var i = 0; i < ds_list_size(client_sockets); i++) {
                var target_sock = ds_list_find_value(client_sockets, i);
                if (target_sock == sender_sock) continue;

                if (ds_map_exists(socket_to_slot, target_sock)) {
                    var target_slot = socket_to_slot[? target_sock];
                    if (target_slot == _pslot) continue;
                }

                network_send_packet(target_sock, relay_buff, buffer_tell(relay_buff));
            }
            buffer_delete(relay_buff);
        }
    }

    // PAQUETE 6: SYNC HP + MP
    if (packet_id == 6) {
        var hp_slot = buffer_read(buff, buffer_u8);
        var hp_val  = buffer_read(buff, buffer_u16);
        var mp_val  = buffer_read(buff, buffer_u16);

        if (instance_exists(oPlayer) && hp_slot == oPlayer.player_index) {
            if (!oPlayer.estado_muerte) {
                oPlayer.hp = hp_val;
                oPlayer.mp = mp_val;
            }
        }
        else if (ds_map_exists(clients_map, hp_slot)) {
            var _inst_rival = clients_map[? hp_slot];
            if (instance_exists(_inst_rival) && !_inst_rival.estado_muerte) {
                _inst_rival.hp = hp_val;
                _inst_rival.mp = mp_val;
            }
        }
    }

    // PAQUETE 7: MUERTE
    if (packet_id == 7) {
        var dead_slot = buffer_read(buff, buffer_u8);

        if (instance_exists(oPlayer) && oPlayer.player_index == dead_slot) {
            if (!oPlayer.estado_muerte) {
                oPlayer.vidas--;
                oPlayer.hp = 0;
                if (oPlayer.vidas > 0) {
                    oPlayer.estado_muerte = true;
                    oPlayer.respawn_timer = 180;
                    oPlayer.visible       = false;
                    oPlayer.h_speed       = 0;
                    oPlayer.v_speed       = 0;
                    oPlayer.h_speed_push  = 0;
                } else {
                    oPlayer.estado_muerte = true;
                    oPlayer.visible       = false;
                }
            }
        }

        if (ds_map_exists(clients_map, dead_slot)) {
            var _inst_rival = clients_map[? dead_slot];
            if (instance_exists(_inst_rival) && !_inst_rival.estado_muerte) {
                _inst_rival.vidas--;
                _inst_rival.hp = 0;
                if (_inst_rival.vidas > 0) {
                    _inst_rival.estado_muerte = true;
                    _inst_rival.respawn_timer = 180;
                    _inst_rival.visible       = false;
                    _inst_rival.h_speed_push  = 0;
                } else {
                    _inst_rival.estado_muerte = true;
                    _inst_rival.visible       = false;
                }
            }
        }
    }

    // PAQUETE 8: RESPAWN
    if (packet_id == 8) {
        var resp_slot = buffer_read(buff, buffer_u8);
        var resp_x    = buffer_read(buff, buffer_f32);
        var resp_y    = buffer_read(buff, buffer_f32);

        if (instance_exists(oPlayer) && oPlayer.player_index == resp_slot) {
            oPlayer.x = resp_x;
            oPlayer.y = resp_y;
            oPlayer.hp = oPlayer.max_hp;
            oPlayer.mp = 0;
            oPlayer.estado_muerte = false;
            oPlayer.invuln_timer  = 60;
            oPlayer.visible       = true;
            oPlayer.sprite_index  = oPlayer.datos_personaje.sprite_idle;
            oPlayer.mask_index    = oPlayer.datos_personaje.sprite_idle;
            oPlayer.image_index   = 0;
            oPlayer.h_speed       = 0;
            oPlayer.v_speed       = 0;
            oPlayer.h_speed_push  = 0;
        }

        if (ds_map_exists(clients_map, resp_slot)) {
            var _inst_rival = clients_map[? resp_slot];
            if (instance_exists(_inst_rival)) {
                _inst_rival.x = resp_x;
                _inst_rival.y = resp_y;
                _inst_rival.hp = _inst_rival.max_hp;
                _inst_rival.mp = 0;
                _inst_rival.estado_muerte = false;
                _inst_rival.invuln_timer  = 60;
                _inst_rival.visible       = true;
                _inst_rival.sprite_index  = _inst_rival.datos_personaje.sprite_idle;
                _inst_rival.image_index   = 0;
                _inst_rival.h_speed_push  = 0;
            }
        }
    }

    // PAQUETE 9: AVISO DE MUERTE
    if (packet_id == 9) {
        if (server_socket < 0) exit;
        var dead_slot = buffer_read(buff, buffer_u8);
        iniciar_muerte(dead_slot);
    }

    // PAQUETE 11: HABILIDAD ESPECIAL (V)
    if (packet_id == 11) {
        var hab_slot = buffer_read(buff, buffer_u8);
        var hab_char = buffer_read(buff, buffer_u8);
        var hab_x    = buffer_read(buff, buffer_f32);
        var hab_y    = buffer_read(buff, buffer_f32);
        var hab_dir  = buffer_read(buff, buffer_s8);

        var _es_mio = instance_exists(oPlayer) && (hab_slot == oPlayer.player_index);

        if (!_es_mio) {
            var _datos = obtener_datos_personaje(hab_char);

            if (ds_map_exists(clients_map, hab_slot)) {
                var _inst_rival = clients_map[? hab_slot];
                if (instance_exists(_inst_rival)) {
                    if (variable_instance_exists(_inst_rival, "ejecutar_habilidad_red")) {
                        _inst_rival.ejecutar_habilidad_red();
                    }
                }
            }

            if (_datos.habilidad_tipo == HABILIDAD.ESCUDO) {
                var _shield = instance_create_layer(hab_x, hab_y, "Instances", oShield);
                if (instance_exists(_shield)) {
                    _shield.owner_slot   = hab_slot;
                    _shield.owner_inst   = noone;
                    _shield.dir_x        = hab_dir;
                    _shield.image_xscale = hab_dir;
                    _shield.max_hp       = _datos.habilidad_hp;
                    _shield.hp           = _datos.habilidad_hp;
                }
            }
        }

        if (server_socket >= 0) {
            var sender_sock = async_load[? "id"];
            var relay_buff  = buffer_create(12, buffer_fixed, 1);
            buffer_seek(relay_buff, buffer_seek_start, 0);

            buffer_write(relay_buff, buffer_u8,  11);
            buffer_write(relay_buff, buffer_u8,  hab_slot);
            buffer_write(relay_buff, buffer_u8,  hab_char);
            buffer_write(relay_buff, buffer_f32, hab_x);
            buffer_write(relay_buff, buffer_f32, hab_y);
            buffer_write(relay_buff, buffer_s8,  hab_dir);

            for (var i = 0; i < ds_list_size(client_sockets); i++) {
                var target_sock = ds_list_find_value(client_sockets, i);
                if (target_sock == sender_sock) continue;

                if (ds_map_exists(socket_to_slot, target_sock)) {
                    var target_slot = socket_to_slot[? target_sock];
                    if (target_slot == hab_slot) continue;
                }

                network_send_packet(target_sock, relay_buff, buffer_tell(relay_buff));
            }
            buffer_delete(relay_buff);
        }
    }

    // PAQUETE 12: SYNC SHIELD HP
    if (packet_id == 12) {
        var sh_x  = buffer_read(buff, buffer_f32);
        var sh_y  = buffer_read(buff, buffer_f32);
        var sh_hp = buffer_read(buff, buffer_u16);

        var _best   = noone;
        var _best_d = 99999;

        var _num = instance_number(oShield);
        for (var i = 0; i < _num; i++) {
            var _sh = instance_find(oShield, i);
            if (instance_exists(_sh)) {
                var _d = point_distance(_sh.x, _sh.y, sh_x, sh_y);
                if (_d < _best_d) {
                    _best_d = _d;
                    _best = _sh;
                }
            }
        }

        if (instance_exists(_best)) {
            _best.hp = sh_hp;
        }
    }

    // PAQUETE 13: DESTRUIR ESCUDO
    if (packet_id == 13) {
        var sh_x = buffer_read(buff, buffer_f32);
        var sh_y = buffer_read(buff, buffer_f32);

        var _best   = noone;
        var _best_d = 99999;

        var _num = instance_number(oShield);
        for (var i = 0; i < _num; i++) {
            var _sh = instance_find(oShield, i);
            if (instance_exists(_sh)) {
                var _d = point_distance(_sh.x, _sh.y, sh_x, sh_y);
                if (_d < _best_d) {
                    _best_d = _d;
                    _best = _sh;
                }
            }
        }

        if (instance_exists(_best)) {
            instance_destroy(_best);
        }
    }

    // PAQUETE 14: CLIENTE GOLPEA ESCUDO (cliente → host)
    if (packet_id == 14) {
        if (server_socket < 0) exit;

        var sh_x   = buffer_read(buff, buffer_f32);
        var sh_y   = buffer_read(buff, buffer_f32);
        var sh_dmg = buffer_read(buff, buffer_u16);

        var _best   = noone;
        var _best_d = 99999;

        var _num = instance_number(oShield);
        for (var i = 0; i < _num; i++) {
            var _sh = instance_find(oShield, i);
            if (instance_exists(_sh)) {
                var _d = point_distance(_sh.x, _sh.y, sh_x, sh_y);
                if (_d < _best_d) {
                    _best_d = _d;
                    _best = _sh;
                }
            }
        }

        if (instance_exists(_best)) {
            _best.hp -= sh_dmg;
            _best.flash_timer = 12;

            if (audio_exists(_best.sfx_shield_hurt)) {
                audio_play_sound(_best.sfx_shield_hurt, 10, false);
            }

            enviar_shield_flash(_best.x, _best.y);

            if (_best.hp <= 0) {
                enviar_destruir_escudo(_best.x, _best.y);
                instance_destroy(_best);
            }
        }
    }

    // PAQUETE 15: SHIELD FLASH (host → todos)
    if (packet_id == 15) {
        var sh_x = buffer_read(buff, buffer_f32);
        var sh_y = buffer_read(buff, buffer_f32);

        var _best   = noone;
        var _best_d = 99999;

        var _num = instance_number(oShield);
        for (var i = 0; i < _num; i++) {
            var _sh = instance_find(oShield, i);
            if (instance_exists(_sh)) {
                var _d = point_distance(_sh.x, _sh.y, sh_x, sh_y);
                if (_d < _best_d) {
                    _best_d = _d;
                    _best = _sh;
                }
            }
        }

        if (instance_exists(_best)) {
            _best.flash_timer = 12;

            if (audio_exists(_best.sfx_shield_hurt)) {
                audio_play_sound(_best.sfx_shield_hurt, 10, false);
            }
        }
    }

    // PAQUETE 16: GRAZE
    if (packet_id == 16) {
        var gz_slot = buffer_read(buff, buffer_u8);
        var gz_x    = buffer_read(buff, buffer_f32);
        var gz_y    = buffer_read(buff, buffer_f32);

        var _target = noone;

        if (instance_exists(oPlayer) && oPlayer.player_index == gz_slot) {
            if (variable_instance_exists(oPlayer, "inst_graze")
                && instance_exists(oPlayer.inst_graze)) {
                _target = oPlayer.inst_graze;
            }
        } else if (ds_map_exists(clients_map, gz_slot)) {
            var _riv = clients_map[? gz_slot];
            if (instance_exists(_riv)
                && variable_instance_exists(_riv, "inst_graze")
                && instance_exists(_riv.inst_graze)) {
                _target = _riv.inst_graze;
            }
        }

        if (instance_exists(_target)) {
            _target.flash_timer = _target.flash_max;

            if (audio_exists(sfxGraze)) {
                audio_play_sound(sfxGraze, 5, false);
            }
        }

        if (server_socket >= 0) {
            var sender_sock = async_load[? "id"];
            var relay_buff  = buffer_create(10, buffer_fixed, 1);
            buffer_seek(relay_buff, buffer_seek_start, 0);

            buffer_write(relay_buff, buffer_u8,  16);
            buffer_write(relay_buff, buffer_u8,  gz_slot);
            buffer_write(relay_buff, buffer_f32, gz_x);
            buffer_write(relay_buff, buffer_f32, gz_y);

            for (var i = 0; i < ds_list_size(client_sockets); i++) {
                var target_sock = ds_list_find_value(client_sockets, i);
                if (target_sock == sender_sock) continue;

                if (ds_map_exists(socket_to_slot, target_sock)) {
                    var target_slot = socket_to_slot[? target_sock];
                    if (target_slot == gz_slot) continue;
                }

                network_send_packet(target_sock, relay_buff, buffer_tell(relay_buff));
            }
            buffer_delete(relay_buff);
        }
    }

// PAQUETE 17: HABILIDAD MÁGICA
if (packet_id == 17) {
    var hm_slot      = buffer_read(buff, buffer_u8);
    var hm_tipo      = buffer_read(buff, buffer_u8);
    var hm_x         = buffer_read(buff, buffer_f32);
    var hm_y         = buffer_read(buff, buffer_f32);
    var hm_hp        = buffer_read(buff, buffer_u16);
    var hm_mp        = buffer_read(buff, buffer_u16);
    var hm_es_inicio = buffer_read(buff, buffer_u8);
    var hm_extra     = buffer_read(buff, buffer_u16);

    var _es_mio = instance_exists(oPlayer) && (hm_slot == oPlayer.player_index);

    if (!_es_mio) {
        var _inst_rival = noone;
        if (ds_map_exists(clients_map, hm_slot)) {
            _inst_rival = clients_map[? hm_slot];
        }

        // Actualizar HP + MP del rival
        if (instance_exists(_inst_rival)) {
            _inst_rival.hp = hm_hp;
            _inst_rival.mp = hm_mp;
        }

        // ============================================================
        // HEAL PRAYER
        // ============================================================
        if (hm_tipo == HABILIDAD_MAGICA.HEAL_PRAYER) {

            if (hm_es_inicio == 1
                && instance_exists(_inst_rival)) {

                var _hab = _inst_rival.datos_personaje.habilidades[0];

                _inst_rival.state = ESTADO_RIVAL.HABILIDAD;
                _inst_rival.image_index = 0;
                _inst_rival.hitbox_creada = false;
                _inst_rival.hab_en_fase_cast = false;
                _inst_rival.hab_sprite_cast  = _hab.sprite_cast;

                if (sprite_exists(_hab.sprite_pray)) {
                    _inst_rival.sprite_index = _hab.sprite_pray;
                }
            }

            if (hm_es_inicio == 0) {
                for (var i = 0; i < 8; i++) {
                    var _p = instance_create_layer(
                        hm_x + random_range(-10, 10),
                        hm_y + random_range(-5, 15),
                        "Instances",
                        oHealParticle
                    );
                    if (instance_exists(_p)) _p.image_index = irandom(7);
                }

                if (hm_extra > 0) {
                    var _num = instance_create_layer(hm_x + 20, hm_y - 30, "Instances", oHealNumber);
                    if (instance_exists(_num)) _num.valor = hm_extra;
                }
            }
        }

        // ============================================================
        // X-SLASH
        // ============================================================
        if (hm_tipo == HABILIDAD_MAGICA.X_SLASH) {

            if (hm_es_inicio == 1
                && instance_exists(_inst_rival)) {

                var _hab = _inst_rival.datos_personaje.habilidades[0];

                _inst_rival.state = ESTADO_RIVAL.HABILIDAD;
                _inst_rival.image_index = 0;
                _inst_rival.hitbox_creada = false;
                _inst_rival.hab_en_fase_cast = false;
                _inst_rival.hab_sprite_cast  = -1;

                if (sprite_exists(_hab.sprite_pray)) {
                    _inst_rival.sprite_index = _hab.sprite_pray;
                }

                if (is_array(_hab.sfx) && array_length(_hab.sfx) > 0) {
                    if (audio_exists(_hab.sfx[0])) {
                        audio_play_sound(_hab.sfx[0], 10, false);
                    }
                }
            }

            if (hm_es_inicio == 3) {
                var _face = (hm_extra == 1) ? 1 : -1;

                var _efecto_izq = instance_create_layer(hm_x, hm_y, "Instances", oXSlashHit);
                if (instance_exists(_efecto_izq)) {
                    _efecto_izq.image_index = 0;
                    _efecto_izq.image_xscale = _face;
                }

                var _efecto_der = instance_create_layer(hm_x, hm_y, "Instances", oXSlashHit);
                if (instance_exists(_efecto_der)) {
                    _efecto_der.image_index = 1;
                    _efecto_der.image_xscale = _face;
                }

                if (instance_exists(_inst_rival)) {
                    var _hab2 = _inst_rival.datos_personaje.habilidades[0];
                    if (is_array(_hab2.sfx) && array_length(_hab2.sfx) > 1) {
                        if (audio_exists(_hab2.sfx[1])) {
                            audio_play_sound(_hab2.sfx[1], 10, false);
                        }
                    }
                }
            }
        }
    }

    // Retransmitir a otros clientes si es host
    if (server_socket >= 0) {
        var sender_sock = async_load[? "id"];
        var relay_buff  = buffer_create(18, buffer_fixed, 1);
        buffer_seek(relay_buff, buffer_seek_start, 0);

        buffer_write(relay_buff, buffer_u8,  17);
        buffer_write(relay_buff, buffer_u8,  hm_slot);
        buffer_write(relay_buff, buffer_u8,  hm_tipo);
        buffer_write(relay_buff, buffer_f32, hm_x);
        buffer_write(relay_buff, buffer_f32, hm_y);
        buffer_write(relay_buff, buffer_u16, hm_hp);
        buffer_write(relay_buff, buffer_u16, hm_mp);
        buffer_write(relay_buff, buffer_u8,  hm_es_inicio);
        buffer_write(relay_buff, buffer_u16, hm_extra);

        for (var i = 0; i < ds_list_size(client_sockets); i++) {
            var target_sock = ds_list_find_value(client_sockets, i);
            if (target_sock == sender_sock) continue;

            if (ds_map_exists(socket_to_slot, target_sock)) {
                var target_slot = socket_to_slot[? target_sock];
                if (target_slot == hm_slot) continue;
            }

            network_send_packet(target_sock, relay_buff, buffer_tell(relay_buff));
        }
        buffer_delete(relay_buff);
    }
}
// PAQUETE 18: PARÁLISIS
if (packet_id == 18) {
    var par_slot = buffer_read(buff, buffer_u8);
    var par_dur  = buffer_read(buff, buffer_u16);

    // Aplicar al jugador local
    if (instance_exists(oPlayer) && oPlayer.player_index == par_slot) {
        oPlayer.paralizado_timer = par_dur;
    }

    // Aplicar al rival correspondiente
    if (ds_map_exists(clients_map, par_slot)) {
        var _inst_rival = clients_map[? par_slot];
        if (instance_exists(_inst_rival)) {
            _inst_rival.paralizado_timer = par_dur;
        }
    }

    // Retransmitir a otros clientes si es host
    if (server_socket >= 0) {
        var sender_sock = async_load[? "id"];
        var relay_buff  = buffer_create(4, buffer_fixed, 1);
        buffer_seek(relay_buff, buffer_seek_start, 0);

        buffer_write(relay_buff, buffer_u8,  18);
        buffer_write(relay_buff, buffer_u8,  par_slot);
        buffer_write(relay_buff, buffer_u16, par_dur);

        for (var i = 0; i < ds_list_size(client_sockets); i++) {
            var target_sock = ds_list_find_value(client_sockets, i);
            if (target_sock == sender_sock) continue;

            if (ds_map_exists(socket_to_slot, target_sock)) {
                var target_slot = socket_to_slot[? target_sock];
                if (target_slot == par_slot) continue;
            }

            network_send_packet(target_sock, relay_buff, buffer_tell(relay_buff));
        }
        buffer_delete(relay_buff);
    }
}
// PAQUETE 19: PIRUETTE
if (packet_id == 19) {
    var pir_slot = buffer_read(buff, buffer_u8);
    var pir_efecto = buffer_read(buff, buffer_u8);

    aplicar_piruette(pir_slot, pir_efecto);

    // Retransmitir a otros clientes si es host
    if (server_socket >= 0) {
        var sender_sock = async_load[? "id"];
        var relay_buff  = buffer_create(3, buffer_fixed, 1);
        buffer_seek(relay_buff, buffer_seek_start, 0);

        buffer_write(relay_buff, buffer_u8, 19);
        buffer_write(relay_buff, buffer_u8, pir_slot);
        buffer_write(relay_buff, buffer_u8, pir_efecto);

        for (var i = 0; i < ds_list_size(client_sockets); i++) {
            var target_sock = ds_list_find_value(client_sockets, i);
            if (target_sock == sender_sock) continue;

            if (ds_map_exists(socket_to_slot, target_sock)) {
                var target_slot = socket_to_slot[? target_sock];
                if (target_slot == pir_slot) continue;
            }

            network_send_packet(target_sock, relay_buff, buffer_tell(relay_buff));
        }
        buffer_delete(relay_buff);
    }
}
// PAQUETE 20: SOLICITUD DE PIRUETTE (cliente → host)
if (packet_id == 20) {
    if (server_socket < 0) exit;

    var pir_slot = buffer_read(buff, buffer_u8);

    // El host genera el efecto, lo aplica y lo manda a todos
    var _efecto = irandom(8);
    aplicar_piruette(pir_slot, _efecto);
    enviar_piruette(pir_slot, _efecto);
}
}