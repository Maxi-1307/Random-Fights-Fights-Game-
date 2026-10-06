// =========================================================================
// CAMBIO DE PERSONAJE CON TECLAS 1-5
// =========================================================================
if (!estado_muerte) {
    var _nuevo_char = -1;

    if (keyboard_check_pressed(ord("1"))) _nuevo_char = PERSONAJE.KRIS;
    if (keyboard_check_pressed(ord("2"))) _nuevo_char = PERSONAJE.SUSIE;
    if (keyboard_check_pressed(ord("3"))) _nuevo_char = PERSONAJE.RALSEI;
    if (keyboard_check_pressed(ord("4"))) _nuevo_char = PERSONAJE.NOELLE;
    if (keyboard_check_pressed(ord("5"))) _nuevo_char = PERSONAJE.FLOWERY;

    if (_nuevo_char != -1 && _nuevo_char != character_id) {
        character_id    = _nuevo_char;
        datos_personaje = obtener_datos_personaje(character_id);
        max_hp          = datos_personaje.max_hp;
        hp              = max_hp;
        mp              = 0;
        spd             = datos_personaje.spd;
        atk             = 0;
        def             = 0;

        sprite_index = datos_personaje.sprite_idle;
        mask_index   = datos_personaje.sprite_idle;
        image_index  = 0;

        combo_step = 0;
        state = ESTADO.NORMAL;
        hitbox_creada = false;
        habilidad_es_magica = false;
        paralizado_timer = 0;
        xslash_ciclos = 0;
    }
}

// =========================================================================
// oPlayer - Step
// =========================================================================

if (estado_muerte) {
    if (instance_exists(oNetwork) && oNetwork.server_socket >= 0) {
        if (respawn_timer > 0) {
            respawn_timer--;
        } else {
            oNetwork.respawnar_jugador(player_index, character_id);
        }
    } else {
        if (respawn_timer > 0) respawn_timer--;
    }
    if (invuln_timer > 0) invuln_timer--;

    h_speed = 0;
    v_speed += grav;

    if (place_meeting(x + h_speed, y, oFloor)) {
        while (!place_meeting(x + sign(h_speed), y, oFloor)) x += sign(h_speed);
        h_speed = 0;
    }
    x += h_speed;

    if (place_meeting(x, y + v_speed, oFloor)) {
        while (!place_meeting(x, y + sign(v_speed), oFloor)) y += sign(v_speed);
        v_speed = 0;
    }
    y += v_speed;
    exit;
}

if (invuln_timer > 0) invuln_timer--;

// =========================================================================
// PARÁLISIS
// =========================================================================
if (paralizado_timer > 0) {
    paralizado_timer--;

    h_speed = 0;
    v_speed += grav;

    if (place_meeting(x + h_speed, y, oFloor)) {
        while (!place_meeting(x + sign(h_speed), y, oFloor)) x += sign(h_speed);
        h_speed = 0;
    }
    x += h_speed;

    if (place_meeting(x, y + v_speed, oFloor)) {
        while (!place_meeting(x, y + sign(v_speed), oFloor)) y += sign(v_speed);
        v_speed = 0;
    }
    y += v_speed;

    if (flash_timer > 0) flash_timer--;

    if (invuln_timer > 0) {
        visible = ((invuln_timer div 4) mod 2 == 0);
    } else {
        visible = true;
    }
    exit;
}

var _key_right        = keyboard_check(vk_right) || keyboard_check(ord("D"));
var _key_left         = keyboard_check(vk_left)  || keyboard_check(ord("A"));
var _key_jump         = keyboard_check_pressed(vk_space) || keyboard_check_pressed(ord("Z"));
var _key_jump_release = keyboard_check_released(vk_space) || keyboard_check_released(ord("Z"));
var _key_attack       = keyboard_check_pressed(ord("X")) || keyboard_check_pressed(ord("J"));
var _key_habilidad    = keyboard_check_pressed(ord("V"));

var _move = _key_right - _key_left;

if (cooldown_ataque > 0) cooldown_ataque--;
if (cooldown_habilidad > 0) cooldown_habilidad--;

switch (state) {
    case ESTADO.NORMAL:
        h_speed = _move * datos_personaje.spd;

        if (_move != 0) {
            image_xscale = _move;
            if (place_meeting(x, y + 1, oFloor) && sprite_exists(datos_personaje.sprite_walk)) {
                sprite_index = datos_personaje.sprite_walk;
            }
        } else {
            if (place_meeting(x, y + 1, oFloor) && sprite_exists(datos_personaje.sprite_idle)) {
                sprite_index = datos_personaje.sprite_idle;
            }
        }

        if (place_meeting(x, y + 1, oFloor) && _key_jump) {
            v_speed = -10;
        }

        // ATAQUE NORMAL
        if (_key_attack && puedo_atacar && cooldown_ataque <= 0) {
            state = ESTADO.ATACANDO;
            puedo_atacar = false;
            cooldown_ataque = 15;
            image_index = 0;
            hitbox_creada = false;

            var _lista_ataques = datos_personaje.sprites_attack;
            var _max_combos = array_length(_lista_ataques);
            if (combo_step >= _max_combos) combo_step = 0;

            sprite_index = _lista_ataques[combo_step];

            if (variable_struct_exists(datos_personaje, "sfx_ataque")
                && is_array(datos_personaje.sfx_ataque)
                && array_length(datos_personaje.sfx_ataque) > 0) {

                var _sfx_list = datos_personaje.sfx_ataque;
                var _sfx_pick = _sfx_list[irandom(array_length(_sfx_list) - 1)];

                if (audio_exists(_sfx_pick)) {
                    audio_play_sound(_sfx_pick, 10, false);
                }
            }
        }

        // HABILIDAD ESPECIAL (V)
        if (_key_habilidad && cooldown_habilidad <= 0) {
            var _hab_tipo = variable_struct_exists(datos_personaje, "habilidad_tipo")
                            ? datos_personaje.habilidad_tipo
                            : HABILIDAD.NINGUNA;

            if (_hab_tipo != HABILIDAD.NINGUNA) {
                state = ESTADO.HABILIDAD;
                habilidad_es_magica = false;
                image_index = 0;
                hitbox_creada = false;
                habilidad_ya_spawneada = false;

                if (variable_struct_exists(datos_personaje, "habilidad_anim")
                    && sprite_exists(datos_personaje.habilidad_anim)) {
                    sprite_index = datos_personaje.habilidad_anim;
                }
            }
        }

        // HABILIDADES MÁGICAS (C + dirección)
        var _hab_slot = -1;

        if (keyboard_check_pressed(ord("C"))) {
            if (keyboard_check(vk_up))         _hab_slot = 1;
            else if (keyboard_check(vk_down))  _hab_slot = 2;
            else if (keyboard_check(vk_right)) _hab_slot = 3;
            else                               _hab_slot = 0;
        }

        if (_hab_slot != -1 && state == ESTADO.NORMAL) {
            var _hab_mag = datos_personaje.habilidades[_hab_slot];

            if (_hab_mag.tipo != HABILIDAD_MAGICA.NINGUNA) {
                if (mp >= _hab_mag.costo_mp) {

                    mp = max(0, mp - _hab_mag.costo_mp);

                    if (instance_exists(oNetwork)) {
                        oNetwork.enviar_habilidad_magica(
                            player_index,
                            _hab_mag.tipo,
                            x, y,
                            hp,
                            mp,
                            1,
                            0
                        );
                    }

                    state = ESTADO.HABILIDAD;
                    habilidad_es_magica    = true;
                    habilidad_actual       = _hab_slot;
                    hab_efecto_ya_aplicado = false;
                    hab_en_fase_cast       = false;
                    hab_sprite_pray        = _hab_mag.sprite_pray;
                    hab_sprite_cast        = _hab_mag.sprite_cast;
                    hab_frame_efecto       = _hab_mag.frame_efecto;
                    image_index = 0;
                    image_speed = 1;
                    xslash_ciclos = 0;

                    if (sprite_exists(_hab_mag.sprite_pray)) {
                        sprite_index = _hab_mag.sprite_pray;
                    }

                    if (is_array(_hab_mag.sfx) && array_length(_hab_mag.sfx) > 0) {
                        if (audio_exists(_hab_mag.sfx[0])) {
                            audio_play_sound(_hab_mag.sfx[0], 10, false);
                        }
                    }
                }
            }
        }
        break;

    case ESTADO.ATACANDO:
        if (place_meeting(x, y + 1, oFloor)) {
            h_speed = lerp(h_speed, 0, 0.2);
        }

        if (datos_personaje.es_distancia) {
            if (image_index >= image_number * 0.4 && !hitbox_creada) {
                hitbox_creada = true;

                var _spawn_x = x + (image_xscale * 20);
                var _spawn_y = y - 10;

                var _dmg = variable_struct_exists(datos_personaje, "dano_proyectil")
                           ? datos_personaje.dano_proyectil
                           : 15;

                var _proj = instance_create_layer(_spawn_x, _spawn_y, "Instances", oProjectile);
                if (instance_exists(_proj)) {
                    if (variable_struct_exists(datos_personaje, "sprite_proyectil")
                        && sprite_exists(datos_personaje.sprite_proyectil)) {
                        _proj.sprite_index = datos_personaje.sprite_proyectil;
                    } else if (sprite_exists(sprRalseiBullet)) {
                        _proj.sprite_index = sprRalseiBullet;
                    }

                    _proj.dir          = (image_xscale >= 0) ? 1 : -1;
                    _proj.spd          = 12;
                    _proj.image_xscale = image_xscale;
                    _proj.owner_slot   = player_index;
                    _proj.owner_id     = player_index;
                    _proj.owner_inst   = id;
                    _proj.damage       = _dmg + atk;
                }

                if (instance_exists(oNetwork)) {
                    oNetwork.enviar_ataque(player_index, character_id, combo_step, 0, 0);
                    oNetwork.enviar_proyectil(
                        _spawn_x, _spawn_y,
                        (image_xscale >= 0) ? 1 : -1,
                        12, _dmg + atk,
                        player_index,
                        character_id
                    );
                }
            }
        }
        else {
            if (image_index >= image_number * 0.3 && !hitbox_creada) {
                hitbox_creada = true;

                var _face = (image_xscale >= 0) ? 1 : -1;
                var _hit_x1 = (_face == 1) ? x        : x - 32;
                var _hit_x2 = (_face == 1) ? x + 32   : x;
                var _hit_y1 = y - 32;
                var _hit_y2 = y + 10;

                var _shield_hit = collision_rectangle(_hit_x1, _hit_y1, _hit_x2, _hit_y2, oShield, false, true);
                if (instance_exists(_shield_hit) && _shield_hit.owner_slot != player_index) {
                    var _dmg_shield = 20 + atk;
                    if (instance_exists(oNetwork)) {
                        if (oNetwork.server_socket >= 0) {
                            _shield_hit.hp -= _dmg_shield;
                            _shield_hit.flash_timer = 12;
                            if (_shield_hit.hp <= 0) {
                                oNetwork.enviar_destruir_escudo(_shield_hit.x, _shield_hit.y);
                                instance_destroy(_shield_hit);
                            }
                        } else if (oNetwork.socket >= 0) {
                            oNetwork.enviar_hit_shield(_shield_hit.x, _shield_hit.y, _dmg_shield);
                        }
                    } else {
                        _shield_hit.hp -= _dmg_shield;
                        _shield_hit.flash_timer = 12;
                        if (_shield_hit.hp <= 0) instance_destroy(_shield_hit);
                    }
                }

                var _rival_impactado = collision_rectangle(_hit_x1, _hit_y1, _hit_x2, _hit_y2, oRival, false, true);

                var _target_slot = 0;
                var _hit_dir     = 0;

                if (instance_exists(_rival_impactado)) {
                    _target_slot = _rival_impactado.player_index;
                    _hit_dir     = (_rival_impactado.x >= x) ? 1 : -1;
                }

                var _dmg_melee = 20 + atk;

                if (instance_exists(oNetwork)) {
                    if (oNetwork.server_socket >= 0) {
                        if (instance_exists(_rival_impactado)) {
                            _rival_impactado.recibir_dano(_dmg_melee, _hit_dir, 10);
                        }
                        oNetwork.enviar_ataque(player_index, character_id, combo_step, _target_slot, _hit_dir);
                    } else if (oNetwork.socket >= 0) {
                        oNetwork.enviar_ataque(player_index, character_id, combo_step, _target_slot, _hit_dir);
                    }
                } else {
                    if (instance_exists(_rival_impactado)) {
                        _rival_impactado.recibir_dano(_dmg_melee, _hit_dir, 10);
                    }
                }
            }
        }

        if (image_index >= image_number - 1) {
            state = ESTADO.NORMAL;
            hitbox_creada = false;
            puedo_atacar = true;
            combo_step++;
            if (combo_step >= array_length(datos_personaje.sprites_attack)) combo_step = 0;
        }
        break;

    case ESTADO.HABILIDAD:
        if (place_meeting(x, y + 1, oFloor)) {
            h_speed = lerp(h_speed, 0, 0.2);
        }

        // RAMA 1: HABILIDAD ESPECIAL (V)
        if (!habilidad_es_magica) {
            if (!habilidad_ya_spawneada
                && image_index >= habilidad_frame_spawn) {

                var _spawn_x = x + (image_xscale * 30);
                var _spawn_y = y;

                var _hay_suelo = false;
                var _check_y = _spawn_y;
                var _max_iter = 200;
                while (_check_y < _spawn_y + 200 && _max_iter > 0) {
                    if (place_meeting(_spawn_x, _check_y, oFloor)) {
                        _hay_suelo = true;
                        break;
                    }
                    _check_y++;
                    _max_iter--;
                }

                if (_hay_suelo) {
                    habilidad_ya_spawneada = true;

                    var _hab_tipo = datos_personaje.habilidad_tipo;

                    if (_hab_tipo == HABILIDAD.ESCUDO) {
                        var _shield = instance_create_layer(_spawn_x, _spawn_y, "Instances", oShield);
                        if (instance_exists(_shield)) {
                            _shield.owner_slot   = player_index;
                            _shield.owner_inst   = id;
                            _shield.dir_x        = (image_xscale >= 0) ? 1 : -1;
                            _shield.image_xscale = (image_xscale >= 0) ? 1 : -1;
                            _shield.hp_max       = datos_personaje.habilidad_hp;
                            _shield.hp           = datos_personaje.habilidad_hp;
                        }

                        if (instance_exists(oNetwork)) {
                            oNetwork.enviar_habilidad(
                                player_index, character_id,
                                _spawn_x, _spawn_y,
                                (image_xscale >= 0) ? 1 : -1
                            );
                        }

                        cooldown_habilidad = datos_personaje.habilidad_cooldown;
                    }
                } else {
                    state = ESTADO.NORMAL;
                    hitbox_creada = false;
                    habilidad_ya_spawneada = false;
                }
            }

            if (image_index >= image_number - 1) {
                state = ESTADO.NORMAL;
                hitbox_creada = false;
                habilidad_ya_spawneada = false;
            }
        }
        // RAMA 2: HABILIDAD MÁGICA
        else {
            var _hab_actual = datos_personaje.habilidades[habilidad_actual];

            // HEAL PRAYER
            if (_hab_actual.tipo == HABILIDAD_MAGICA.HEAL_PRAYER) {
                if (!hab_en_fase_cast) {
                    if (image_index >= sprite_get_number(sprite_index) - 1) {
                        hab_en_fase_cast = true;
                        image_index = 0;
                        if (sprite_exists(hab_sprite_cast)) {
                            sprite_index = hab_sprite_cast;
                        }
                    }
                }

                if (!hab_efecto_ya_aplicado
                    && hab_en_fase_cast
                    && image_index >= sprite_get_number(sprite_index) - 1) {

                    hab_efecto_ya_aplicado = true;

                    var _curado_real = min(_hab_actual.curacion_hp, max_hp - hp);
                    hp = min(max_hp, hp + _hab_actual.curacion_hp);

                    for (var i = 0; i < 8; i++) {
                        var _p = instance_create_layer(
                            x + random_range(-10, 10),
                            y + random_range(-5, 15),
                            "Instances",
                            oHealParticle
                        );
                        if (instance_exists(_p)) _p.image_index = irandom(7);
                    }

                    if (_curado_real > 0) {
                        var _num = instance_create_layer(x + 20, y - 30, "Instances", oHealNumber);
                        if (instance_exists(_num)) _num.valor = _curado_real;
                    }

                    if (instance_exists(oNetwork)) {
                        oNetwork.enviar_habilidad_magica(
                            player_index,
                            _hab_actual.tipo,
                            x, y,
                            hp,
                            mp,
                            0,
                            _curado_real
                        );
                    }
                }

                if (hab_en_fase_cast) {
                    if (image_index >= sprite_get_number(sprite_index) - 1) {
                        state = ESTADO.NORMAL;
                        habilidad_actual       = -1;
                        hab_efecto_ya_aplicado = false;
                        hab_en_fase_cast       = false;
                        hab_sprite_pray        = -1;
                        hab_sprite_cast        = -1;
                        image_index = 0;
                    }
                }
            }

            // X-SLASH
            if (_hab_actual.tipo == HABILIDAD_MAGICA.X_SLASH) {
                if (image_index >= sprite_get_number(sprite_index) - 1
                    && !hab_efecto_ya_aplicado) {

                    hab_efecto_ya_aplicado = true;

                    var _face = (image_xscale >= 0) ? 1 : -1;
                    var _spr_w = sprite_get_width(sprite_index);
                    var _spr_h = sprite_get_height(sprite_index);
                    var _hit_x1 = (_face == 1) ? x : x - _spr_w;
                    var _hit_x2 = (_face == 1) ? x + _spr_w : x;
                    var _hit_y1 = y - _spr_h / 2;
                    var _hit_y2 = y + _spr_h / 2;

                    var _impacto = false;
                    var _hit_x_final = x;
                    var _hit_y_final = y;

                    var _shield_hit = collision_rectangle(_hit_x1, _hit_y1, _hit_x2, _hit_y2, oShield, false, true);
                    if (instance_exists(_shield_hit) && _shield_hit.owner_slot != player_index) {
                        _impacto = true;
                        _hit_x_final = _shield_hit.x;
                        _hit_y_final = _shield_hit.y;

                        var _dmg_shield = _hab_actual.dano + atk;
                        if (instance_exists(oNetwork)) {
                            if (oNetwork.server_socket >= 0) {
                                _shield_hit.hp -= _dmg_shield;
                                _shield_hit.flash_timer = 12;
                                if (_shield_hit.hp <= 0) {
                                    oNetwork.enviar_destruir_escudo(_shield_hit.x, _shield_hit.y);
                                    instance_destroy(_shield_hit);
                                }
                            } else if (oNetwork.socket >= 0) {
                                oNetwork.enviar_hit_shield(_shield_hit.x, _shield_hit.y, _dmg_shield);
                            }
                        }
                    }

                    if (!_impacto) {
                        var _rival_hit = collision_rectangle(_hit_x1, _hit_y1, _hit_x2, _hit_y2, oRival, false, true);
                        if (instance_exists(_rival_hit)) {
                            _impacto = true;
                            _hit_x_final = _rival_hit.x;
                            _hit_y_final = _rival_hit.y;

                            var _hit_dir = (_rival_hit.x >= x) ? 1 : -1;
                            var _dmg_xslash = _hab_actual.dano + atk;

                            _rival_hit.recibir_dano(_dmg_xslash, _hit_dir, 10);
                            _rival_hit.paralizado_timer = _hab_actual.duracion_paralisis;

                            if (instance_exists(oNetwork) && oNetwork.server_socket >= 0) {
                                oNetwork.enviar_paralisis(_rival_hit.player_index, _hab_actual.duracion_paralisis);
                            }
                        }
                    }

                    if (_impacto) {
                        var _efecto_izq = instance_create_layer(
                            _hit_x_final + (image_xscale * 20),
                            _hit_y_final,
                            "Instances",
                            oXSlashHit
                        );
                        if (instance_exists(_efecto_izq)) {
                            _efecto_izq.image_index = 0;
                            _efecto_izq.image_xscale = (image_xscale >= 0) ? 1 : -1;
                        }

                        var _efecto_der = instance_create_layer(
                            _hit_x_final + (image_xscale * 20),
                            _hit_y_final,
                            "Instances",
                            oXSlashHit
                        );
                        if (instance_exists(_efecto_der)) {
                            _efecto_der.image_index = 1;
                            _efecto_der.image_xscale = (image_xscale >= 0) ? 1 : -1;
                        }

                        if (is_array(_hab_actual.sfx) && array_length(_hab_actual.sfx) > 1) {
                            if (audio_exists(_hab_actual.sfx[1])) {
                                audio_play_sound(_hab_actual.sfx[1], 10, false);
                            }
                        }

                        if (instance_exists(oNetwork)) {
                            oNetwork.enviar_habilidad_magica(
                                player_index,
                                _hab_actual.tipo,
                                _hit_x_final, _hit_y_final,
                                hp,
                                mp,
                                3,
                                (image_xscale >= 0) ? 1 : 0
                            );
                        }
                    }
                }

                if (image_index >= sprite_get_number(sprite_index) - 1) {
                    xslash_ciclos++;
                    if (xslash_ciclos >= 2) {
                        state = ESTADO.NORMAL;
                        habilidad_actual       = -1;
                        hab_efecto_ya_aplicado = false;
                        hab_en_fase_cast       = false;
                        hab_sprite_pray        = -1;
                        hab_sprite_cast        = -1;
                        image_index = 0;
                        xslash_ciclos = 0;
                    } else {
                        image_index = 0;
                    }
                }
            }

            // PIRUETTE
            if (_hab_actual.tipo == HABILIDAD_MAGICA.PIRUETTE) {
                if (!hab_efecto_ya_aplicado
                    && image_index >= hab_frame_efecto) {

                    hab_efecto_ya_aplicado = true;

                    var _soy_host = false;
                    var _hay_red = false;

                    if (instance_exists(oNetwork)) {
                        if (oNetwork.server_socket >= 0) _soy_host = true;
                        if (oNetwork.server_socket >= 0 || oNetwork.socket >= 0) _hay_red = true;
                    }

                    if (!_hay_red) {
                        var _efecto_local = irandom(8);
                        aplicar_piruette(player_index, _efecto_local);
                    } else if (_soy_host) {
                        var _efecto_host = irandom(8);
                        aplicar_piruette(player_index, _efecto_host);
                        oNetwork.enviar_piruette(player_index, _efecto_host);
                    } else {
                        oNetwork.enviar_piruette_solicitud(player_index);
                    }
                }

                if (image_index >= sprite_get_number(sprite_index) - 1) {
                    state = ESTADO.NORMAL;
                    habilidad_actual       = -1;
                    hab_efecto_ya_aplicado = false;
                    hab_en_fase_cast       = false;
                    hab_sprite_pray        = -1;
                    hab_sprite_cast        = -1;
                    image_index = 0;
                }
            }
        }
        break;
}

// =========================================================================
// FÍSICAS (aplicar al final del Step)
// =========================================================================

if (_key_jump_release && v_speed < 0) v_speed *= 0.45;

v_speed += grav;

if (place_meeting(x + h_speed, y, oFloor)) {
    while (!place_meeting(x + sign(h_speed), y, oFloor)) x += sign(h_speed);
    h_speed = 0;
}
x += h_speed;

if (place_meeting(x, y + v_speed, oFloor)) {
    while (!place_meeting(x, y + sign(v_speed), oFloor)) y += sign(v_speed);
    v_speed = 0;
}
y += v_speed;

if (abs(h_speed_push) > 0.1) {
    if (!place_meeting(x + h_speed_push, y, oFloor)) {
        x += h_speed_push;
    } else {
        while (!place_meeting(x + sign(h_speed_push), y, oFloor)) x += sign(h_speed_push);
        h_speed_push = 0;
    }
    h_speed_push = lerp(h_speed_push, 0, 0.25);
} else {
    h_speed_push = 0;
}

if (flash_timer > 0) flash_timer--;

if (invuln_timer > 0) {
    visible = ((invuln_timer div 4) mod 2 == 0);
} else {
    visible = true;
}