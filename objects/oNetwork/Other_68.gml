// ==========================================
// oLobbyNetwork - ASYNC NETWORKING (COMPLETO)
// ==========================================
var _type = async_load[? "type"];

// =========================================================================
// 1. NUEVA CONEXIÓN
// =========================================================================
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

// =========================================================================
// 2. DESCONEXIÓN
// =========================================================================
if (_type == network_type_disconnect) {
    var sock = async_load[? "socket"];
    if (socket >= 0 && sock == socket) { host_desconectado = true; exit; }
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

// =========================================================================
// 3. RECEPCIÓN DE DATOS
// =========================================================================
if (_type == network_type_data) {
    var buff = async_load[? "buffer"];
    buffer_seek(buff, buffer_seek_start, 0);
    var packet_id = buffer_read(buff, buffer_u8);

    // ---------------------------------------------------------------------
    // PAQUETE 1: POSICIÓN
    // ---------------------------------------------------------------------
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
				if (!inst.estado_muerte) {
				    if (inst.net_has_sample) {
				        var _raw_vx = (rival_x - inst.net_last_x) / 3;
				        var _raw_vy = (rival_y - inst.net_last_y) / 3;
				        _raw_vx = clamp(_raw_vx, -20, 20);
				        _raw_vy = clamp(_raw_vy, -20, 20);
				        inst.net_vx = lerp(inst.net_vx, _raw_vx, 0.6);
				        inst.net_vy = lerp(inst.net_vy, _raw_vy, 0.6);
				    }
				    inst.net_last_x = rival_x;
				    inst.net_last_y = rival_y;
				    inst.net_has_sample = true;
				    inst.net_extrap_frames = 0;

				    inst.target_x = rival_x;
				    inst.target_y = rival_y;
				    inst.image_xscale = rival_xscale;
				}

                if (inst.character_id != rival_char) {
                    inst.character_id = rival_char;
                    inst.datos_personaje = obtener_datos_personaje(rival_char);
                    inst.max_hp = inst.datos_personaje.max_hp;

                    if (variable_struct_exists(inst.datos_personaje, "omega_trail_count")) {
                        inst.omega_trail_count = inst.datos_personaje.omega_trail_count;
                        inst.omega_trail_x     = array_create(inst.omega_trail_count, rival_x);
                        inst.omega_trail_y     = array_create(inst.omega_trail_count, rival_y);
                    }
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

		if (packet_id == 2 && socket >= 0) {
		    var _slot = buffer_read(buff, buffer_u8);
		    var _char = buffer_read(buff, buffer_u8);
		    my_slot = _slot;
		    if (instance_exists(oPlayer)) {
		        oPlayer.player_index    = _slot;
		        oPlayer.character_id    = _char;
		        oPlayer.datos_personaje = obtener_datos_personaje(_char);
		        oPlayer.max_hp          = oPlayer.datos_personaje.max_hp;
		        oPlayer.hp              = oPlayer.max_hp;
		        oPlayer.mp              = 0;
		        oPlayer.vidas           = 3;
		        if (variable_instance_exists(oPlayer, "inst_graze")
		            && instance_exists(oPlayer.inst_graze)) {
		            oPlayer.inst_graze.owner_slot = _slot;
		        }
		    }
		}

    // ---------------------------------------------------------------------
    // PAQUETE 3: ATAQUE
    // ---------------------------------------------------------------------
    if (packet_id == 3) {
        var atk_slot    = buffer_read(buff, buffer_u8);
        var atk_char    = buffer_read(buff, buffer_u8);
        var atk_comb    = buffer_read(buff, buffer_u8);
        var target_slot = buffer_read(buff, buffer_u8);
        var hit_dir     = buffer_read(buff, buffer_s8);
        
        var _es_mio = instance_exists(oPlayer) && (atk_slot == oPlayer.player_index);
        
        var _datos_atk = obtener_datos_personaje(atk_char);
        var _dmg_melee = _datos_atk.dano_melee;
        var _emp_melee = _datos_atk.empuje_melee;

        if (server_socket >= 0 && !_es_mio && target_slot != 0) {
            if (ds_map_exists(clients_map, atk_slot)) {
                var _inst_atk = clients_map[? atk_slot];
                if (instance_exists(_inst_atk)) _inst_atk.mp = min(_inst_atk.max_mp, _inst_atk.mp + 4);
            }
        }
        if (server_socket >= 0 && _es_mio && target_slot != 0) {
            oPlayer.mp = min(oPlayer.max_mp, oPlayer.mp + 4);
        }
        
        if (!_es_mio && instance_exists(oPlayer) && target_slot == oPlayer.player_index) {
            oPlayer.recibir_dano(_dmg_melee, hit_dir, _emp_melee);
        }
        if (ds_map_exists(clients_map, target_slot)) {
            var _inst_target = clients_map[? target_slot];
            if (instance_exists(_inst_target)) _inst_target.recibir_dano(_dmg_melee, hit_dir, _emp_melee);
        }
        if (!_es_mio && ds_map_exists(clients_map, atk_slot)) {
            var _inst_rival = clients_map[? atk_slot];
            if (instance_exists(_inst_rival)) _inst_rival.ejecutar_ataque_red(atk_comb);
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

    // ---------------------------------------------------------------------
    // PAQUETE 4: ELIMINAR DESCONECTADO
    // ---------------------------------------------------------------------
    if (packet_id == 4) {
        var dc_slot = buffer_read(buff, buffer_u8);
        if (ds_map_exists(clients_map, dc_slot)) {
            var inst_to_destroy = clients_map[? dc_slot];
            if (instance_exists(inst_to_destroy)) instance_destroy(inst_to_destroy);
            ds_map_delete(clients_map, dc_slot);
        }
    }

    // ---------------------------------------------------------------------
    // PAQUETE 5: PROYECTIL
    // ---------------------------------------------------------------------
    if (packet_id == 5) {
        var _px    = buffer_read(buff, buffer_f32);
        var _py    = buffer_read(buff, buffer_f32);
        var _pdir  = buffer_read(buff, buffer_s8);
        var _pspd  = buffer_read(buff, buffer_f32);
        var _pdmg  = buffer_read(buff, buffer_u16);
        var _pslot = buffer_read(buff, buffer_u8);
        var _pchar = buffer_read(buff, buffer_u8);
        var _es_magia = buffer_read(buff, buffer_u8);
        var _es_mio = instance_exists(oPlayer) && (_pslot == oPlayer.player_index);

        if (!_es_mio) {
            var _datos = obtener_datos_personaje(_pchar);
            var _owner_rival = noone;
            if (ds_map_exists(clients_map, _pslot)) _owner_rival = clients_map[? _pslot];

            if (_es_magia == 1) {
                if (_pchar == PERSONAJE.SUSIE) {
                    var _proj = instance_create_layer(_px, _py, "Instances", oRudeBuster);
                    if (instance_exists(_proj)) {
                        _proj.sprite_index = sprRudeBuster_Wave;
                        _proj.dir = _pdir;
                        _proj.spd = _pspd;
                        _proj.image_xscale = _pdir;
                        _proj.damage = _pdmg;
                        _proj.owner_slot = _pslot;
                        _proj.owner_inst = _owner_rival;
                        _proj.paralisis = 120;
                    }
                }
                else if (_pchar == PERSONAJE.NOELLE) {
                    var _proj = instance_create_layer(_px, _py, "Instances", oIceShock);
                    if (instance_exists(_proj)) {
                        _proj.dir = _pdir;
                        _proj.spd = _pspd;
                        _proj.image_xscale = _pdir;
                        _proj.damage = _pdmg;
                        _proj.owner_slot = _pslot;
                        _proj.owner_inst = _owner_rival;
                        _proj.paralisis = 120;
                    }
                }
                else if (_pchar == PERSONAJE.RALSEI) {
                    var _proj = instance_create_layer(_px, _py, "Instances", oFireShockProjectile);
                    if (instance_exists(_proj)) {
                        _proj.dir = _pdir;
                        _proj.spd = _pspd;
                        _proj.image_xscale = _pdir;
                        _proj.damage = _pdmg;
                        _proj.owner_slot = _pslot;
                        _proj.owner_inst = _owner_rival;
                    }
                }
            } else {
                var _proj = instance_create_layer(_px, _py, "Instances", oProjectile);
                if (instance_exists(_proj)) {
                    if (variable_struct_exists(_datos, "sprite_proyectil") && sprite_exists(_datos.sprite_proyectil)) {
                        _proj.sprite_index = _datos.sprite_proyectil;
                    } else if (sprite_exists(sprRalseiBullet)) {
                        _proj.sprite_index = sprRalseiBullet;
                    }
                    _proj.dir = _pdir;
                    _proj.spd = _pspd;
                    _proj.image_xscale = _pdir;
                    _proj.damage = _pdmg;
                    _proj.owner_slot = _pslot;
                    _proj.owner_inst = _owner_rival;
                }
            }
        }

        if (server_socket >= 0) {
            var sender_sock = async_load[? "id"];
            var relay_buff  = buffer_create(20, buffer_fixed, 1);
            buffer_seek(relay_buff, buffer_seek_start, 0);
            buffer_write(relay_buff, buffer_u8,  5);
            buffer_write(relay_buff, buffer_f32, _px);
            buffer_write(relay_buff, buffer_f32, _py);
            buffer_write(relay_buff, buffer_s8,  _pdir);
            buffer_write(relay_buff, buffer_f32, _pspd);
            buffer_write(relay_buff, buffer_u16, _pdmg);
            buffer_write(relay_buff, buffer_u8,  _pslot);
            buffer_write(relay_buff, buffer_u8,  _pchar);
            buffer_write(relay_buff, buffer_u8,  _es_magia);
            for (var i = 0; i < ds_list_size(client_sockets); i++) {
                var target_sock = ds_list_find_value(client_sockets, i);
                if (target_sock == sender_sock) continue;
                network_send_packet(target_sock, relay_buff, buffer_tell(relay_buff));
            }
            buffer_delete(relay_buff);
        }
    }

    // ---------------------------------------------------------------------
    // PAQUETE 6: SYNC HP + MP
    // ---------------------------------------------------------------------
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

    // ---------------------------------------------------------------------
    // PAQUETE 7: MUERTE
    // ---------------------------------------------------------------------
    if (packet_id == 7) {
        var dead_slot = buffer_read(buff, buffer_u8);
        
        if (instance_exists(oPlayer) && oPlayer.player_index == dead_slot) {
            if (!oPlayer.estado_muerte) {
                oPlayer.vidas = max(0, oPlayer.vidas - 1);
                oPlayer.hp = 0;
                oPlayer.estado_muerte = true;
                oPlayer.mask_index = -1;
                
                if (oPlayer.vidas > 0) {
                    oPlayer.respawn_timer = 120;
                    oPlayer.visible = false;
                } else {
                    oPlayer.respawn_timer = 0;
                    oPlayer.visible = false;
                }
            }
        }
        
        if (ds_map_exists(clients_map, dead_slot)) {
            var _inst_rival = clients_map[? dead_slot];
            if (instance_exists(_inst_rival) && !_inst_rival.estado_muerte) {
                _inst_rival.vidas = max(0, _inst_rival.vidas - 1);
                _inst_rival.hp = 0;
                _inst_rival.estado_muerte = true;
                _inst_rival.mask_index = -1;
                
                if (_inst_rival.vidas > 0) {
                    _inst_rival.respawn_timer = 120;
                    _inst_rival.visible = false;
                } else {
                    _inst_rival.respawn_timer = 0;
                    _inst_rival.visible = false;
                }
            }
        }
    }

    // ---------------------------------------------------------------------
    // PAQUETE 8: RESPAWN
    // ---------------------------------------------------------------------
    if (packet_id == 8) {
        var resp_slot = buffer_read(buff, buffer_u8);
        var resp_x    = buffer_read(buff, buffer_f32);
        var resp_y    = buffer_read(buff, buffer_f32);
        
        if (instance_exists(oPlayer) && oPlayer.player_index == resp_slot) {
            if (oPlayer.vidas > 0) {
                oPlayer.x = resp_x; 
                oPlayer.y = resp_y; 
                oPlayer.hp = oPlayer.max_hp; 
                oPlayer.mp = 0;
                oPlayer.estado_muerte = false; 
                oPlayer.invuln_timer = 60; 
                oPlayer.visible = true;
                oPlayer.sprite_index  = oPlayer.datos_personaje.sprite_idle;
                oPlayer.mask_index    = oPlayer.datos_personaje.sprite_idle;
                oPlayer.image_index   = 0; 
                oPlayer.h_speed = 0; 
                oPlayer.v_speed = 0; 
                oPlayer.h_speed_push = 0;
                oPlayer.state = ESTADO.NORMAL;
                oPlayer.grav = 0.4;
            }
        }
        
        if (ds_map_exists(clients_map, resp_slot)) {
            var _inst_rival = clients_map[? resp_slot];
            if (instance_exists(_inst_rival)) {
                if (_inst_rival.vidas > 0) {
                    _inst_rival.x = resp_x; 
                    _inst_rival.y = resp_y; 
                    _inst_rival.hp = _inst_rival.max_hp; 
                    _inst_rival.mp = 0;
                    _inst_rival.estado_muerte = false; 
                    _inst_rival.invuln_timer = 60; 
                    _inst_rival.visible = true;
                    _inst_rival.sprite_index = _inst_rival.datos_personaje.sprite_idle; 
                    _inst_rival.mask_index   = _inst_rival.datos_personaje.sprite_idle;
                    _inst_rival.image_index = 0; 
                    _inst_rival.h_speed_push = 0;
                    _inst_rival.state = ESTADO_RIVAL.NORMAL;
                }
            }
        }
    }

    // ---------------------------------------------------------------------
    // PAQUETE 9: AVISO DE MUERTE
    // ---------------------------------------------------------------------
    if (packet_id == 9) {
        if (server_socket < 0) exit;
        var dead_slot = buffer_read(buff, buffer_u8);
        iniciar_muerte(dead_slot);
    }

    // ---------------------------------------------------------------------
    // PAQUETE 11: HABILIDAD ESPECIAL (V) O MAGIA (Flower Bloom / Jarona)
    // ---------------------------------------------------------------------
    if (packet_id == 11) {
        var hab_slot = buffer_read(buff, buffer_u8);
        var hab_char = buffer_read(buff, buffer_u8);
        var hab_x    = buffer_read(buff, buffer_f32);
        var hab_y    = buffer_read(buff, buffer_f32);
        var hab_dir  = buffer_read(buff, buffer_s8);
        var hab_esc  = buffer_read(buff, buffer_u8);
        var hab_es_magia = buffer_read(buff, buffer_u8);
        
        var _es_mio = instance_exists(oPlayer) && (hab_slot == oPlayer.player_index);
        if (!_es_mio) {
            var _datos = obtener_datos_personaje(hab_char);
            var _inst_rival = noone;
            if (ds_map_exists(clients_map, hab_slot)) {
                _inst_rival = clients_map[? hab_slot];
            }
            
            if (hab_es_magia == 1) {
                if (hab_char == PERSONAJE.FLOWERY) {
                    if (_datos.habilidades[1].tipo == HABILIDAD_MAGICA.FLOWER_BLOOM) {
                        var _fb = instance_create_layer(hab_x, hab_y - 20, "Instances", oFlowerBloomHitbox);
                        if (instance_exists(_fb)) {
                            _fb.owner_slot      = hab_slot;
                            _fb.owner_inst      = instance_exists(_inst_rival) ? _inst_rival : noone;
                            _fb.owner_es_player = false;
                            _fb.damage          = 10;
                            _fb.direction_dir   = hab_dir;
                            _fb.frecuencia_tick = 60;
                            _fb.paralisis_duracion = 0;
                            _fb.duracion        = 5 * 60;
                            _fb.oleadas_totales = 5;
                        }
                        if (instance_exists(_inst_rival)) {
                            _inst_rival.state = ESTADO_RIVAL.HABILIDAD;
                            _inst_rival.habilidad_v_activa = false;
                            _inst_rival.magia_activa_timer = 40;
                            _inst_rival.sprite_index = _datos.habilidades[1].sprite_pray;
                            _inst_rival.mask_index   = _datos.habilidades[1].sprite_pray;
                            _inst_rival.image_index  = 0;
                            _inst_rival.image_speed  = 1;
                        }
                    }
                    else if (_datos.habilidades[2].tipo == HABILIDAD_MAGICA.JARONA) {
                        if (instance_exists(_inst_rival)) {
                            _inst_rival.state = ESTADO_RIVAL.HABILIDAD;
                            _inst_rival.habilidad_v_activa = false;
                            _inst_rival.magia_activa_timer = 40;
                            _inst_rival.sprite_index = _datos.habilidades[2].sprite_pray;
                            _inst_rival.mask_index   = _datos.habilidades[2].sprite_pray;
                            _inst_rival.image_index  = 0;
                            _inst_rival.image_speed  = 1;
                            
                            _inst_rival.flowery_rush_dir = hab_dir;
                            _inst_rival.flowery_rush_pos_final = _inst_rival.x + (hab_dir * _datos.habilidades[2].jarona_distancia_total);
                        }
                    }
                }
            }
            else {
                if (instance_exists(_inst_rival)) {
                    if (_datos.habilidad_tipo == HABILIDAD.DEFENDER) {
                        _inst_rival.state = ESTADO_RIVAL.HABILIDAD;
                        _inst_rival.escudo_activo = (hab_esc == 1);
                        _inst_rival.escudo_roto = false;
                        _inst_rival.habilidad_v_activa = true;
                        _inst_rival.sprite_index = _datos.habilidad_sprite;
                        _inst_rival.mask_index = _datos.habilidad_sprite;
                        _inst_rival.image_index = _datos.escudo_frame;
                        _inst_rival.image_speed = 0;
                    } 
                    else if (_datos.habilidad_tipo == HABILIDAD.FLOWERY_RUSH) {
                        _inst_rival.state = ESTADO_RIVAL.HABILIDAD;
                        _inst_rival.habilidad_v_activa = true;
                        _inst_rival.sprite_index = _datos.habilidad_sprite;
                        _inst_rival.mask_index = _datos.habilidad_sprite;
                        _inst_rival.image_index = 0;
                        _inst_rival.image_speed = 1;
                        
                        _inst_rival.flowery_fase = 0;
                        _inst_rival.flowery_prep_timer = 0;
                        _inst_rival.flowery_rush_dir = hab_dir;
                        _inst_rival.flowery_rush_pos_final = _inst_rival.x + (hab_dir * 500);
                        _inst_rival.flowery_trail_x = array_create(10, _inst_rival.x);
                        _inst_rival.flowery_trail_y = array_create(10, _inst_rival.y);
                        _inst_rival.flowery_trail_timer = 0;
                    }
                    else {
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
        }
        
        if (server_socket >= 0) {
            var sender_sock = async_load[? "id"];
            var relay_buff  = buffer_create(14, buffer_fixed, 1);
            buffer_seek(relay_buff, buffer_seek_start, 0);
            buffer_write(relay_buff, buffer_u8,  11);
            buffer_write(relay_buff, buffer_u8,  hab_slot);
            buffer_write(relay_buff, buffer_u8,  hab_char);
            buffer_write(relay_buff, buffer_f32, hab_x);
            buffer_write(relay_buff, buffer_f32, hab_y);
            buffer_write(relay_buff, buffer_s8,  hab_dir);
            buffer_write(relay_buff, buffer_u8,  hab_esc);
            buffer_write(relay_buff, buffer_u8,  hab_es_magia);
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

    // ---------------------------------------------------------------------
    // PAQUETE 12: SYNC SHIELD HP
    // ---------------------------------------------------------------------
    if (packet_id == 12) {
        var sh_x  = buffer_read(buff, buffer_f32);
        var sh_y  = buffer_read(buff, buffer_f32);
        var sh_hp = buffer_read(buff, buffer_u16);
        var _best = noone; var _best_d = 99999;
        var _num = instance_number(oShield);
        for (var i = 0; i < _num; i++) {
            var _sh = instance_find(oShield, i);
            if (instance_exists(_sh)) {
                var _d = point_distance(_sh.x, _sh.y, sh_x, sh_y);
                if (_d < _best_d) { _best_d = _d; _best = _sh; }
            }
        }
        if (instance_exists(_best)) _best.hp = sh_hp;
    }

    // ---------------------------------------------------------------------
    // PAQUETE 13: DESTRUIR ESCUDO
    // ---------------------------------------------------------------------
    if (packet_id == 13) {
        var sh_x = buffer_read(buff, buffer_f32);
        var sh_y = buffer_read(buff, buffer_f32);
        var _best = noone; var _best_d = 99999;
        var _num = instance_number(oShield);
        for (var i = 0; i < _num; i++) {
            var _sh = instance_find(oShield, i);
            if (instance_exists(_sh)) {
                var _d = point_distance(_sh.x, _sh.y, sh_x, sh_y);
                if (_d < _best_d) { _best_d = _d; _best = _sh; }
            }
        }
        if (instance_exists(_best)) instance_destroy(_best);
    }

    // ---------------------------------------------------------------------
    // PAQUETE 14: CLIENTE GOLPEA ESCUDO
    // ---------------------------------------------------------------------
    if (packet_id == 14) {
        if (server_socket < 0) exit;
        var sh_x   = buffer_read(buff, buffer_f32);
        var sh_y   = buffer_read(buff, buffer_f32);
        var sh_dmg = buffer_read(buff, buffer_u16);
        var _best = noone; var _best_d = 99999;
        var _num = instance_number(oShield);
        for (var i = 0; i < _num; i++) {
            var _sh = instance_find(oShield, i);
            if (instance_exists(_sh)) {
                var _d = point_distance(_sh.x, _sh.y, sh_x, sh_y);
                if (_d < _best_d) { _best_d = _d; _best = _sh; }
            }
        }
        if (instance_exists(_best)) {
            _best.hp -= sh_dmg;
            _best.flash_timer = 12;
            if (audio_exists(_best.sfx_shield_hurt)) audio_play_sound(_best.sfx_shield_hurt, 10, false);
            enviar_shield_flash(_best.x, _best.y);
            if (_best.hp <= 0) {
                enviar_destruir_escudo(_best.x, _best.y);
                instance_destroy(_best);
            }
        }
    }

    // ---------------------------------------------------------------------
    // PAQUETE 15: SHIELD FLASH
    // ---------------------------------------------------------------------
    if (packet_id == 15) {
        var sh_x = buffer_read(buff, buffer_f32);
        var sh_y = buffer_read(buff, buffer_f32);
        var _best = noone; var _best_d = 99999;
        var _num = instance_number(oShield);
        for (var i = 0; i < _num; i++) {
            var _sh = instance_find(oShield, i);
            if (instance_exists(_sh)) {
                var _d = point_distance(_sh.x, _sh.y, sh_x, sh_y);
                if (_d < _best_d) { _best_d = _d; _best = _sh; }
            }
        }
        if (instance_exists(_best)) {
            _best.flash_timer = 12;
            if (audio_exists(_best.sfx_shield_hurt)) audio_play_sound(_best.sfx_shield_hurt, 10, false);
        }
    }

    // ---------------------------------------------------------------------
    // PAQUETE 16: GRAZE
    // ---------------------------------------------------------------------
    if (packet_id == 16) {
        var gz_slot = buffer_read(buff, buffer_u8);
        var gz_x    = buffer_read(buff, buffer_f32);
        var gz_y    = buffer_read(buff, buffer_f32);
        var _target = noone;
        if (instance_exists(oPlayer) && oPlayer.player_index == gz_slot) {
            if (variable_instance_exists(oPlayer, "inst_graze")
                && instance_exists(oPlayer.inst_graze)) _target = oPlayer.inst_graze;
        } else if (ds_map_exists(clients_map, gz_slot)) {
            var _riv = clients_map[? gz_slot];
            if (instance_exists(_riv)
                && variable_instance_exists(_riv, "inst_graze")
                && instance_exists(_riv.inst_graze)) _target = _riv.inst_graze;
        }
        if (instance_exists(_target)) {
            _target.flash_timer = _target.flash_max;
            if (audio_exists(sfxGraze)) audio_play_sound(sfxGraze, 5, false);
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

    // ---------------------------------------------------------------------
    // PAQUETE 17: HABILIDAD MÁGICA
    // ---------------------------------------------------------------------
    if (packet_id == 17) {
        var hm_slot      = buffer_read(buff, buffer_u8);
        var hm_tipo      = buffer_read(buff, buffer_u8);
        var hm_x         = buffer_read(buff, buffer_f32);
        var hm_y         = buffer_read(buff, buffer_f32);
        var hm_hp        = buffer_read(buff, buffer_u16);
        var hm_mp        = buffer_read(buff, buffer_u16);
        var hm_es_inicio = buffer_read(buff, buffer_u8);
        var hm_extra     = buffer_read(buff, buffer_u16);
        
        var hm_sprite    = buffer_read(buff, buffer_u16);
        var hm_index     = buffer_read(buff, buffer_u16);

        var _es_mio = instance_exists(oPlayer) && (hm_slot == oPlayer.player_index);
        if (!_es_mio) {
            var _inst_rival = noone;
            if (ds_map_exists(clients_map, hm_slot)) _inst_rival = clients_map[? hm_slot];
            if (instance_exists(_inst_rival)) {
                _inst_rival.hp = hm_hp;
                _inst_rival.mp = hm_mp;
                
                if (hm_es_inicio == 1) {
                    _inst_rival.magia_activa_timer = 40;
                    _inst_rival.sprite_index = hm_sprite;
                    _inst_rival.mask_index   = hm_sprite;
                    _inst_rival.image_index  = hm_index;
                }
            }
        }
        if (server_socket >= 0) {
            var sender_sock = async_load[? "id"];
            var relay_buff  = buffer_create(22, buffer_fixed, 1);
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
            buffer_write(relay_buff, buffer_u16, hm_sprite);
            buffer_write(relay_buff, buffer_u16, hm_index);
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

    // ---------------------------------------------------------------------
    // PAQUETE 18: PARÁLISIS
    // ---------------------------------------------------------------------
    if (packet_id == 18) {
        var par_slot = buffer_read(buff, buffer_u8);
        var par_dur  = buffer_read(buff, buffer_u16);
        if (instance_exists(oPlayer) && oPlayer.player_index == par_slot) oPlayer.paralizado_timer = par_dur;
        if (ds_map_exists(clients_map, par_slot)) {
            var _inst_rival = clients_map[? par_slot];
            if (instance_exists(_inst_rival)) {
                _inst_rival.paralizado_timer = par_dur;
                _inst_rival.congelado_timer = par_dur;
            }
        }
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

    // ---------------------------------------------------------------------
    // PAQUETE 19: PIRUETTE
    // ---------------------------------------------------------------------
    if (packet_id == 19) {
        var pir_slot = buffer_read(buff, buffer_u8);
        var pir_efecto = buffer_read(buff, buffer_u8);
        aplicar_piruette(pir_slot, pir_efecto);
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

    // ---------------------------------------------------------------------
    // PAQUETE 20: SOLICITUD DE PIRUETTE
    // ---------------------------------------------------------------------
    if (packet_id == 20) {
        if (server_socket < 0) exit;
        var pir_slot = buffer_read(buff, buffer_u8);
        var _efecto = irandom(8);
        aplicar_piruette(pir_slot, _efecto);
        enviar_piruette(pir_slot, _efecto);
    }

    // ---------------------------------------------------------------------
    // PAQUETE 21: DASH
    // ---------------------------------------------------------------------
    if (packet_id == 21) {
        var dash_slot = buffer_read(buff, buffer_u8);
        var dash_xscale = buffer_read(buff, buffer_s8);
        var dash_dur = buffer_read(buff, buffer_u8);
        var _es_mio = instance_exists(oPlayer) && (dash_slot == oPlayer.player_index);
        if (!_es_mio) {
            if (ds_map_exists(clients_map, dash_slot)) {
                var _r = clients_map[? dash_slot];
                if (instance_exists(_r)) {
                    _r.image_xscale = dash_xscale;
                    _r.dash_timer = dash_dur;
                    var _datos = _r.datos_personaje;
                    if (variable_struct_exists(_datos, "sprite_dash")
                        && sprite_exists(_datos.sprite_dash)
                        && _datos.sprite_dash != -1) _r.sprite_index = _datos.sprite_dash;
                }
            }
        }
    }

    // ---------------------------------------------------------------------
    // PAQUETE 22: HIDE
    // ---------------------------------------------------------------------
    if (packet_id == 22) {
        var hide_slot = buffer_read(buff, buffer_u8);
        var hide_activo = buffer_read(buff, buffer_u8);
        var _es_mio = instance_exists(oPlayer) && (hide_slot == oPlayer.player_index);
        if (!_es_mio) {
            if (ds_map_exists(clients_map, hide_slot)) {
                var _r = clients_map[? hide_slot];
                if (instance_exists(_r)) {
                    if (hide_activo == 1) {
                        if (sprite_exists(_r.datos_personaje.habilidad_anim)) {
                            _r.sprite_index = _r.datos_personaje.habilidad_anim;
                            _r.mask_index   = _r.datos_personaje.habilidad_anim;
                        }
                        _r.state = ESTADO_RIVAL.HIDE;
                        _r.hab_en_fase_cast = false;
                    } else {
                        _r.sprite_index = _r.datos_personaje.sprite_idle;
                        _r.mask_index   = _r.datos_personaje.sprite_idle;
                        _r.state = ESTADO_RIVAL.NORMAL;
                    }
                }
            }
        }
        if (server_socket >= 0) {
            var sender_sock = async_load[? "id"];
            var relay_buff = buffer_create(3, buffer_fixed, 1);
            buffer_seek(relay_buff, buffer_seek_start, 0);
            buffer_write(relay_buff, buffer_u8, 22);
            buffer_write(relay_buff, buffer_u8, hide_slot);
            buffer_write(relay_buff, buffer_u8, hide_activo);
            for (var i = 0; i < ds_list_size(client_sockets); i++) {
                var target_sock = ds_list_find_value(client_sockets, i);
                if (target_sock == sender_sock) continue;
                if (ds_map_exists(socket_to_slot, target_sock)) {
                    var target_slot = socket_to_slot[? target_sock];
                    if (target_slot == hide_slot) continue;
                }
                network_send_packet(target_sock, relay_buff, buffer_tell(relay_buff));
            }
            buffer_delete(relay_buff);
        }
    }

    // ---------------------------------------------------------------------
    // PAQUETE 23: AGARRE DE SUSIE
    // ---------------------------------------------------------------------
    if (packet_id == 23) {
        var s_susie  = buffer_read(buff, buffer_u8);
        var s_target = buffer_read(buff, buffer_u8);
        var s_dir    = buffer_read(buff, buffer_s8);
        var _es_mio = instance_exists(oPlayer) && (s_susie == oPlayer.player_index);
        if (!_es_mio) {
            if (ds_map_exists(clients_map, s_susie)) {
                var _r = clients_map[? s_susie];
                if (instance_exists(_r)) {
                    _r.state = ESTADO_RIVAL.HABILIDAD;
                    _r.image_index = 0;
                    _r.image_speed = 1;
                    _r.pushback_dir = s_dir;
                    if (sprite_exists(_r.datos_personaje.habilidad_anim)) {
                        _r.sprite_index = _r.datos_personaje.habilidad_anim;
                    }
                }
            }
            if (ds_map_exists(clients_map, s_target)) {
                var _t = clients_map[? s_target];
                if (instance_exists(_t)) {
                    _t.paralizado_timer = 9999;
                    _t.invuln_timer = max(_t.invuln_timer, 9999);
                    _t.h_speed = 0;
                    _t.v_speed = 0;
                }
            } else if (instance_exists(oPlayer) && oPlayer.player_index == s_target) {
                oPlayer.paralizado_timer = 9999;
                oPlayer.invuln_timer = max(oPlayer.invuln_timer, 9999);
            }
        }
        if (server_socket >= 0) {
            var sender_sock = async_load[? "id"];
            var relay_buff = buffer_create(4, buffer_fixed, 1);
            buffer_seek(relay_buff, buffer_seek_start, 0);
            buffer_write(relay_buff, buffer_u8, 23);
            buffer_write(relay_buff, buffer_u8, s_susie);
            buffer_write(relay_buff, buffer_u8, s_target);
            buffer_write(relay_buff, buffer_s8, s_dir);
            for (var i = 0; i < ds_list_size(client_sockets); i++) {
                var target_sock = ds_list_find_value(client_sockets, i);
                if (target_sock == sender_sock) continue;
                network_send_packet(target_sock, relay_buff, buffer_tell(relay_buff));
            }
            buffer_delete(relay_buff);
        }
    }

    // ---------------------------------------------------------------------
    // PAQUETE 24: LANZAMIENTO DE SUSIE
    // ---------------------------------------------------------------------
    if (packet_id == 24) {
        var l_target = buffer_read(buff, buffer_u8);
        var l_dir = buffer_read(buff, buffer_s8);
        var l_dist = buffer_read(buff, buffer_u16);
        if (ds_map_exists(clients_map, l_target)) {
            var _t = clients_map[? l_target];
            if (instance_exists(_t)) {
                _t.x += l_dir * l_dist;
                _t.paralizado_timer = 60;
                _t.invuln_timer = 30;
                _t.h_speed_push = l_dir * 8;
            }
        } else if (instance_exists(oPlayer) && oPlayer.player_index == l_target) {
            oPlayer.x += l_dir * l_dist;
            oPlayer.paralizado_timer = 60;
            oPlayer.invuln_timer = 30;
            oPlayer.h_speed_push = l_dir * 8;
        }
        if (server_socket >= 0) {
            var sender_sock = async_load[? "id"];
            var relay_buff = buffer_create(6, buffer_fixed, 1);
            buffer_seek(relay_buff, buffer_seek_start, 0);
            buffer_write(relay_buff, buffer_u8, 24);
            buffer_write(relay_buff, buffer_u8, l_target);
            buffer_write(relay_buff, buffer_s8, l_dir);
            buffer_write(relay_buff, buffer_u16, l_dist);
            for (var i = 0; i < ds_list_size(client_sockets); i++) {
                var target_sock = ds_list_find_value(client_sockets, i);
                if (target_sock == sender_sock) continue;
                network_send_packet(target_sock, relay_buff, buffer_tell(relay_buff));
            }
            buffer_delete(relay_buff);
        }
    }

    // ---------------------------------------------------------------------
    // PAQUETE 26: ESTADO AÉREO
    // ---------------------------------------------------------------------
    if (packet_id == 26) {
        var aer_slot = buffer_read(buff, buffer_u8);
        var aer_estado = buffer_read(buff, buffer_u8);
        var _es_mio = instance_exists(oPlayer) && (aer_slot == oPlayer.player_index);
        if (!_es_mio) {
            if (ds_map_exists(clients_map, aer_slot)) {
                var _r = clients_map[? aer_slot];
                if (instance_exists(_r)) _r.aereo_estado = aer_estado;
            }
        }
        if (server_socket >= 0) {
            var sender_sock = async_load[? "id"];
            var relay_buff  = buffer_create(3, buffer_fixed, 1);
            buffer_seek(relay_buff, buffer_seek_start, 0);
            buffer_write(relay_buff, buffer_u8, 26);
            buffer_write(relay_buff, buffer_u8, aer_slot);
            buffer_write(relay_buff, buffer_u8, aer_estado);
            for (var i = 0; i < ds_list_size(client_sockets); i++) {
                var target_sock = ds_list_find_value(client_sockets, i);
                if (target_sock == sender_sock) continue;
                if (ds_map_exists(socket_to_slot, target_sock)) {
                    var target_slot = socket_to_slot[? target_sock];
                    if (target_slot == aer_slot) continue;
                }
                network_send_packet(target_sock, relay_buff, buffer_tell(relay_buff));
            }
            buffer_delete(relay_buff);
        }
    }

    // ---------------------------------------------------------------------
    // PAQUETE 27: FIN DE PUSHBACK
    // ---------------------------------------------------------------------
    if (packet_id == 27) {
        var pf_slot = buffer_read(buff, buffer_u8);
        var _es_mio = instance_exists(oPlayer) && (pf_slot == oPlayer.player_index);
        if (!_es_mio) {
            if (ds_map_exists(clients_map, pf_slot)) {
                var _r = clients_map[? pf_slot];
                if (instance_exists(_r)) {
                    _r.state = ESTADO_RIVAL.NORMAL;
                    _r.depth = 0; 
                    _r.sprite_index = _r.datos_personaje.sprite_idle;
                    _r.mask_index   = _r.datos_personaje.sprite_idle;
                    _r.image_index  = 0;
                    _r.image_speed  = 1;
                }
            }
        }
        if (server_socket >= 0) {
            var sender_sock = async_load[? "id"];
            var relay_buff = buffer_create(2, buffer_fixed, 1);
            buffer_seek(relay_buff, buffer_seek_start, 0);
            buffer_write(relay_buff, buffer_u8, 27);
            buffer_write(relay_buff, buffer_u8, pf_slot);
            for (var i = 0; i < ds_list_size(client_sockets); i++) {
                var target_sock = ds_list_find_value(client_sockets, i);
                if (target_sock == sender_sock) continue;
                if (ds_map_exists(socket_to_slot, target_sock)) {
                    var target_slot = socket_to_slot[? target_sock];
                    if (target_slot == pf_slot) continue;
                }
                network_send_packet(target_sock, relay_buff, buffer_tell(relay_buff));
            }
            buffer_delete(relay_buff);
        }
    }

    // ---------------------------------------------------------------------
    // PAQUETE 28: DAÑO DIRECTO
    // ---------------------------------------------------------------------
    if (packet_id == 28) {
        if (server_socket < 0) exit;
        var dmg_slot   = buffer_read(buff, buffer_u8);
        var dmg_val    = buffer_read(buff, buffer_u16);
        var dmg_dir    = buffer_read(buff, buffer_s8);
        var dmg_fuerza = buffer_read(buff, buffer_u16);

        if (instance_exists(oPlayer) && oPlayer.player_index == dmg_slot) {
            oPlayer.recibir_dano(dmg_val, dmg_dir, dmg_fuerza);
        }
        if (ds_map_exists(clients_map, dmg_slot)) {
            var _r = clients_map[? dmg_slot];
            if (instance_exists(_r)) {
                _r.recibir_dano(dmg_val, dmg_dir, dmg_fuerza);
            }
        }

        var sender_sock = async_load[? "id"];
        var relay_buff  = buffer_create(8, buffer_fixed, 1);
        buffer_seek(relay_buff, buffer_seek_start, 0);
        buffer_write(relay_buff, buffer_u8,  28);
        buffer_write(relay_buff, buffer_u8,  dmg_slot);
        buffer_write(relay_buff, buffer_u16, dmg_val);
        buffer_write(relay_buff, buffer_s8,  dmg_dir);
        buffer_write(relay_buff, buffer_u16, dmg_fuerza);
        for (var i = 0; i < ds_list_size(client_sockets); i++) {
            var target_sock = ds_list_find_value(client_sockets, i);
            if (target_sock == sender_sock) continue;
            network_send_packet(target_sock, relay_buff, buffer_tell(relay_buff));
        }
        buffer_delete(relay_buff);
    }

    // ---------------------------------------------------------------------
    // PAQUETE 30: OMEGA FLOWERY
    // ---------------------------------------------------------------------
    if (packet_id == 30) {
        var om_slot = buffer_read(buff, buffer_u8);
        var om_fase = buffer_read(buff, buffer_u8);
        var om_x    = buffer_read(buff, buffer_f32);
        var om_y    = buffer_read(buff, buffer_f32);

        var _es_mio = instance_exists(oPlayer) && (om_slot == oPlayer.player_index);
        if (!_es_mio) {
            var _r = noone;
            if (ds_map_exists(clients_map, om_slot)) _r = clients_map[? om_slot];
            if (instance_exists(_r)) {
                var _datos = _r.datos_personaje;
                _r.omega_trail_count = _datos.omega_trail_count;
                _r.omega_trail_x     = array_create(_r.omega_trail_count, om_x);
                _r.omega_trail_y     = array_create(_r.omega_trail_count, om_y);

                if (om_fase == 1) {
                    _r.state = ESTADO_RIVAL.OMEGA_POWERUP;
                    _r.sprite_index = _datos.omega_spr_powerup;
                    _r.mask_index   = _datos.omega_spr_powerup;
                    _r.image_index  = 0;
                    _r.image_speed  = 1;
                } else if (om_fase == 2) {
                    _r.state = ESTADO_RIVAL.OMEGA_JARONA;
                    _r.sprite_index = _datos.omega_spr_jarona;
                    _r.mask_index   = _datos.omega_spr_jarona;
                    _r.image_index  = 0;
                    _r.image_speed  = 1;
                } else if (om_fase == 3) {
                    _r.state = ESTADO_RIVAL.OMEGA_DEFLECT;
                    _r.sprite_index = _datos.omega_spr_deflect;
                    _r.mask_index   = _datos.omega_spr_deflect;
                    _r.image_index  = 0;
                } else {
                    _r.state = ESTADO_RIVAL.NORMAL;
                    _r.sprite_index = _datos.sprite_idle;
                    _r.mask_index   = _datos.sprite_idle;
                    _r.image_index  = 0;
                    _r.image_speed  = 1;
                }
            }
        }

        if (server_socket >= 0) {
            var sender_sock = async_load[? "id"];
            var relay_buff  = buffer_create(11, buffer_fixed, 1);
            buffer_seek(relay_buff, buffer_seek_start, 0);
            buffer_write(relay_buff, buffer_u8,  30);
            buffer_write(relay_buff, buffer_u8,  om_slot);
            buffer_write(relay_buff, buffer_u8,  om_fase);
            buffer_write(relay_buff, buffer_f32, om_x);
            buffer_write(relay_buff, buffer_f32, om_y);
            for (var i = 0; i < ds_list_size(client_sockets); i++) {
                var target_sock = ds_list_find_value(client_sockets, i);
                if (target_sock == sender_sock) continue;
                if (ds_map_exists(socket_to_slot, target_sock)) {
                    var target_slot = socket_to_slot[? target_sock];
                    if (target_slot == om_slot) continue;
                }
                network_send_packet(target_sock, relay_buff, buffer_tell(relay_buff));
            }
            buffer_delete(relay_buff);
        }
    }

    // ---------------------------------------------------------------------
    // PAQUETE 31: OMEGA DEFLECT
    // ---------------------------------------------------------------------
    if (packet_id == 31) {
        var od_slot = buffer_read(buff, buffer_u8);
        var _es_mio = instance_exists(oPlayer) && (od_slot == oPlayer.player_index);
        if (!_es_mio) {
            if (ds_map_exists(clients_map, od_slot)) {
                var _r = clients_map[? od_slot];
                if (instance_exists(_r)) {
                    var _datos = _r.datos_personaje;
                    _r.state = ESTADO_RIVAL.OMEGA_DEFLECT;
                    _r.sprite_index = _datos.omega_spr_deflect;
                    _r.mask_index   = _datos.omega_spr_deflect;
                    _r.image_index  = 0;
                }
            }
        }
        if (server_socket >= 0) {
            var sender_sock = async_load[? "id"];
            var relay_buff = buffer_create(2, buffer_fixed, 1);
            buffer_seek(relay_buff, buffer_seek_start, 0);
            buffer_write(relay_buff, buffer_u8, 31);
            buffer_write(relay_buff, buffer_u8, od_slot);
            for (var i = 0; i < ds_list_size(client_sockets); i++) {
                var target_sock = ds_list_find_value(client_sockets, i);
                if (target_sock == sender_sock) continue;
                if (ds_map_exists(socket_to_slot, target_sock)) {
                    var target_slot = socket_to_slot[? target_sock];
                    if (target_slot == od_slot) continue;
                }
                network_send_packet(target_sock, relay_buff, buffer_tell(relay_buff));
            }
            buffer_delete(relay_buff);
        }
    }

    // ---------------------------------------------------------------------
    // PAQUETE 32: HURT REMOTO
    // ---------------------------------------------------------------------
    if (packet_id == 32) {
        var hurt_slot = buffer_read(buff, buffer_u8);
        var _es_mio = instance_exists(oPlayer) && (hurt_slot == oPlayer.player_index);

	if (!_es_mio) {
	    if (ds_map_exists(clients_map, hurt_slot)) {
	        var _r = clients_map[? hurt_slot];
	        if (instance_exists(_r) && !_r.estado_muerte && _r.invuln_timer <= 0) {
	            if (_r.damage_sprite_timer <= 0) {
	                _r.damage_sprite_timer = _r.damage_sprite_frames;
	            }
	        }
	    }
	}

        if (server_socket >= 0) {
            var sender_sock = async_load[? "id"];
            var relay_buff = buffer_create(2, buffer_fixed, 1);
            buffer_seek(relay_buff, buffer_seek_start, 0);
            buffer_write(relay_buff, buffer_u8, 32);
            buffer_write(relay_buff, buffer_u8, hurt_slot);
            for (var i = 0; i < ds_list_size(client_sockets); i++) {
                var target_sock = ds_list_find_value(client_sockets, i);
                if (target_sock == sender_sock) continue;
                network_send_packet(target_sock, relay_buff, buffer_tell(relay_buff));
            }
            buffer_delete(relay_buff);
        }
    }

    // ---------------------------------------------------------------------
    // PAQUETE 33: SPRITE SYNC
    // ---------------------------------------------------------------------
    if (packet_id == 33) {
        var sp_slot = buffer_read(buff, buffer_u8);
        var sp_sprite = buffer_read(buff, buffer_u16);
        var sp_index = buffer_read(buff, buffer_u16);
        var sp_xscale = buffer_read(buff, buffer_s8);

        var _es_mio = instance_exists(oPlayer) && (sp_slot == oPlayer.player_index);
        if (!_es_mio) {
            if (ds_map_exists(clients_map, sp_slot)) {
                var _r = clients_map[? sp_slot];
                if (instance_exists(_r)) {
                    var _datos_r = _r.datos_personaje;
                    var _sprite_valido = false;
                    
                    if (sp_sprite == _datos_r.sprite_idle) _sprite_valido = true;
                    if (sp_sprite == _datos_r.sprite_walk) _sprite_valido = true;
                    if (sp_sprite == _datos_r.sprite_jump) _sprite_valido = true;
                    if (sp_sprite == _datos_r.sprite_fall) _sprite_valido = true;
                    if (sp_sprite == _datos_r.sprite_damage) _sprite_valido = true;
                    if (sp_sprite == _datos_r.habilidad_sprite) _sprite_valido = true;
                    if (sp_sprite == _datos_r.habilidad_anim) _sprite_valido = true;
                    for (var k = 0; k < array_length(_datos_r.sprites_attack); k++) {
                        if (sp_sprite == _datos_r.sprites_attack[k]) _sprite_valido = true;
                    }
                    
                    if (_sprite_valido) {
                        if (!variable_instance_exists(_r, "habilidad_v_activa") || !_r.habilidad_v_activa) {
                            _r.sprite_index = sp_sprite;
                            _r.image_index = sp_index;
                            _r.image_xscale = sp_xscale;
                        }
                    }
                }
            }
        }
        if (server_socket >= 0) {
            var sender_sock = async_load[? "id"];
            var relay_buff = buffer_create(10, buffer_fixed, 1);
            buffer_seek(relay_buff, buffer_seek_start, 0);
            buffer_write(relay_buff, buffer_u8, 33);
            buffer_write(relay_buff, buffer_u8, sp_slot);
            buffer_write(relay_buff, buffer_u16, sp_sprite);
            buffer_write(relay_buff, buffer_u16, sp_index);
            buffer_write(relay_buff, buffer_s8, sp_xscale);
            for (var i = 0; i < ds_list_size(client_sockets); i++) {
                var target_sock = ds_list_find_value(client_sockets, i);
                if (target_sock == sender_sock) continue;
                network_send_packet(target_sock, relay_buff, buffer_tell(relay_buff));
            }
            buffer_delete(relay_buff);
        }
    }

    // ---------------------------------------------------------------------
    // PAQUETE 34: SINCRONIZACIÓN DE PLATAFORMA
    // ---------------------------------------------------------------------
    if (packet_id == 34) {
        var _plat_index = buffer_read(buff, buffer_u8);
        var _plat_y     = buffer_read(buff, buffer_f32);

        var _num = instance_number(oTvPlatform);
        for (var i = 0; i < _num; i++) {
            var _plat = instance_find(oTvPlatform, i);
            if (instance_exists(_plat) && _plat.platform_index == _plat_index) {
                _plat.y = _plat_y;
                break;
            }
        }
    }

    // ---------------------------------------------------------------------
    // PAQUETE 35: QUEMADURA (FIRE SHOCK)
    // ---------------------------------------------------------------------
    if (packet_id == 35) {
        var q_slot = buffer_read(buff, buffer_u8);
        var q_dano = buffer_read(buff, buffer_u16);
        var q_duracion = buffer_read(buff, buffer_u16);
        var q_frecuencia = buffer_read(buff, buffer_u16);
        
        if (instance_exists(oPlayer) && oPlayer.player_index == q_slot) {
            oPlayer.quemadura_timer = q_duracion;
            oPlayer.quemadura_dano = q_dano;
            oPlayer.quemadura_tick_timer = q_frecuencia;
            var _txt = instance_create_layer(oPlayer.x + 20, oPlayer.y - 30, "Instances", oBurntText);
            if (instance_exists(_txt)) _txt.target = oPlayer;
        }
        else if (ds_map_exists(clients_map, q_slot)) {
            var _r = clients_map[? q_slot];
            if (instance_exists(_r)) {
                _r.quemadura_timer = q_duracion;
                _r.quemadura_dano = q_dano;
                _r.quemadura_tick_timer = q_frecuencia;
                var _txt = instance_create_layer(_r.x + 20, _r.y - 30, "Instances", oBurntText);
                if (instance_exists(_txt)) _txt.target = _r;
            }
        }
        
        if (server_socket >= 0) {
            var sender_sock = async_load[? "id"];
            var relay_buff = buffer_create(8, buffer_fixed, 1);
            buffer_seek(relay_buff, buffer_seek_start, 0);
            buffer_write(relay_buff, buffer_u8, 35);
            buffer_write(relay_buff, buffer_u8, q_slot);
            buffer_write(relay_buff, buffer_u16, q_dano);
            buffer_write(relay_buff, buffer_u16, q_duracion);
            buffer_write(relay_buff, buffer_u16, q_frecuencia);
            for (var i = 0; i < ds_list_size(client_sockets); i++) {
                var target_sock = ds_list_find_value(client_sockets, i);
                if (target_sock == sender_sock) continue;
                network_send_packet(target_sock, relay_buff, buffer_tell(relay_buff));
            }
            buffer_delete(relay_buff);
        }
    }

    // ---------------------------------------------------------------------
    // PAQUETE 37: SYNC SPRITE E IMAGE_INDEX (CONSTANTE)
    // ---------------------------------------------------------------------
 if (packet_id == 37) {
    var sy_slot  = buffer_read(buff, buffer_u8);
    var sy_spr   = buffer_read(buff, buffer_u16);
    var sy_index = buffer_read(buff, buffer_u16);
    var sy_spd   = buffer_read(buff, buffer_f32);
    var sy_xscl  = buffer_read(buff, buffer_s8);

    var _es_mio = instance_exists(oPlayer) && (sy_slot == oPlayer.player_index);

    if (!_es_mio && ds_map_exists(clients_map, sy_slot)) {
        var _r = clients_map[? sy_slot];
        if (instance_exists(_r) && !_r.estado_muerte) {
            var _en_dano = (variable_instance_exists(_r, "damage_sprite_timer") && _r.damage_sprite_timer > 0);
            var _en_paral = (variable_instance_exists(_r, "paralizado_timer") && _r.paralizado_timer > 0);

            if (!_en_dano && !_en_paral) {
                if (_r.sprite_index != sy_spr) {
                    _r.sprite_index = sy_spr;
                    _r.mask_index   = sy_spr;
                    _r.image_index  = sy_index;
                } else if (abs(_r.image_index - sy_index) > 2.5) {
                    _r.image_index  = sy_index;
                }

                // Mantener reproducción local fluida a 60 FPS
                if (_r.state == ESTADO_RIVAL.HABILIDAD && _r.datos_personaje.habilidad_tipo == HABILIDAD.DEFENDER) {
                    _r.image_speed = 0;
                } else {
                    _r.image_speed = (sy_spd > 0) ? sy_spd : 1;
                }

                if (sy_xscl != 0) _r.image_xscale = sy_xscl;
            }
        }
    }

    // Reenvío del host (igual que antes)
    if (server_socket >= 0) {
        var sender_sock = async_load[? "id"];
        var relay_buff  = buffer_create(16, buffer_fixed, 1);
        buffer_seek(relay_buff, buffer_seek_start, 0);
        buffer_write(relay_buff, buffer_u8,  37);
        buffer_write(relay_buff, buffer_u8,  sy_slot);
        buffer_write(relay_buff, buffer_u16, sy_spr);
        buffer_write(relay_buff, buffer_u16, sy_index);
        buffer_write(relay_buff, buffer_f32, sy_spd);
        buffer_write(relay_buff, buffer_s8,  sy_xscl);
        for (var i = 0; i < ds_list_size(client_sockets); i++) {
            var target_sock = ds_list_find_value(client_sockets, i);
            if (target_sock == sender_sock) continue;
            network_send_packet(target_sock, relay_buff, buffer_tell(relay_buff));
        }
        buffer_delete(relay_buff);
    }
}

    // ---------------------------------------------------------------------
    // PAQUETE 40: CREAR EFECTO DE ATAQUE (VISUAL)
    // ---------------------------------------------------------------------
    if (packet_id == 40) {
        var _ex   = buffer_read(buff, buffer_f32);
        var _ey   = buffer_read(buff, buffer_f32);
        var _char = buffer_read(buff, buffer_u8);
        
        var _spr = -1;
        if (_char == PERSONAJE.RALSEI) _spr = sprAttackEffectRalsei;
        else if (_char == PERSONAJE.NOELLE) _spr = sprAttackEffectRalsei;
        else if (_char == PERSONAJE.KRIS) _spr = sprAttackEffectKris;
        else if (_char == PERSONAJE.SUSIE) _spr = sprAttackEffectSusie;
        else if (_char == PERSONAJE.FLOWERY) _spr = sprAttackEffectFlowery;
        
        if (_spr != -1) {
            var _efecto = instance_create_layer(_ex, _ey, "Instances", oAttackEffect);
            if (instance_exists(_efecto)) {
                _efecto.sprite_index = _spr;
                _efecto.sigue_rival = false;
            }
        }
        
        if (server_socket >= 0) {
            var sender_sock = async_load[? "id"];
            var relay_buff  = buffer_create(10, buffer_fixed, 1);
            buffer_seek(relay_buff, buffer_seek_start, 0);
            buffer_write(relay_buff, buffer_u8,  40);
            buffer_write(relay_buff, buffer_f32, _ex);
            buffer_write(relay_buff, buffer_f32, _ey);
            buffer_write(relay_buff, buffer_u8,  _char);
            for (var i = 0; i < ds_list_size(client_sockets); i++) {
                var target_sock = ds_list_find_value(client_sockets, i);
                if (target_sock == sender_sock) continue;
                network_send_packet(target_sock, relay_buff, buffer_tell(relay_buff));
            }
            buffer_delete(relay_buff);
        }
    }

    // ---------------------------------------------------------------------
    // PAQUETE 41: CONGELADO (ICE SHOCK)
    // ---------------------------------------------------------------------
    if (packet_id == 41) {
        var cg_slot = buffer_read(buff, buffer_u8);
        var cg_dur  = buffer_read(buff, buffer_u16);
        if (instance_exists(oPlayer) && oPlayer.player_index == cg_slot) {
            oPlayer.congelado_timer = cg_dur;
        }
        if (ds_map_exists(clients_map, cg_slot)) {
            var _r = clients_map[? cg_slot];
            if (instance_exists(_r)) _r.congelado_timer = cg_dur;
        }
        if (server_socket >= 0) {
            var sender_sock = async_load[? "id"];
            var relay_buff = buffer_create(4, buffer_fixed, 1);
            buffer_seek(relay_buff, buffer_seek_start, 0);
            buffer_write(relay_buff, buffer_u8, 41);
            buffer_write(relay_buff, buffer_u8, cg_slot);
            buffer_write(relay_buff, buffer_u16, cg_dur);
            for (var i = 0; i < ds_list_size(client_sockets); i++) {
                var target_sock = ds_list_find_value(client_sockets, i);
                if (target_sock == sender_sock) continue;
                network_send_packet(target_sock, relay_buff, buffer_tell(relay_buff));
            }
            buffer_delete(relay_buff);
        }
    }
    // ---------------------------------------------------------------------
    // PAQUETE 50: FIN DE COMBATE (CLIENTES)
    // ---------------------------------------------------------------------
    if (packet_id == 50) {
        var _ganador = buffer_read(buff, buffer_u8);
        global.combate_terminado = true;
        global.ganador_slot = _ganador;
    }

    // ---------------------------------------------------------------------
    // PAQUETE 51: VOLVER AL LOBBY (CLIENTES)
    // ---------------------------------------------------------------------
    if (packet_id == 51) {
        // [FIX] Guardar sockets en globales antes de cambiar de room
        global.game_server = server_socket;
        global.game_socket = socket;
        global.game_my_slot = my_slot;
        global.game_is_host = is_host;
        global.game_client_sockets = client_sockets;
        global.game_player_chars = player_chars;

        room_goto(rm_lobby);
		audio_stop_all();
    }
}