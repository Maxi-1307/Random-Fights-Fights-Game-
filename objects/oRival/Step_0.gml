// ==========================================
// oRival - STEP (CORREGIDO con gravedad)
// ==========================================
if (damage_sprite_timer > 0) {
    damage_sprite_timer--;

    if (sprite_idle_guardado == -1) sprite_idle_guardado = sprite_index;

    if (variable_struct_exists(datos_personaje, "sprite_damage")
        && datos_personaje.sprite_damage != -1
        && sprite_exists(datos_personaje.sprite_damage)) {
        sprite_index = datos_personaje.sprite_damage;
        mask_index   = datos_personaje.sprite_damage;
    }

    if (flash_timer > 0) flash_timer--;

    if (abs(h_speed_push) > 0.1) {
        if (!place_meeting(x + h_speed_push, y, oFloor)) x += h_speed_push;
        else h_speed_push = 0;
        h_speed_push = lerp(h_speed_push, 0, 0.25);
    } else h_speed_push = 0;

    if (invuln_timer > 0) invuln_timer--;
    if (invuln_timer > 0) visible = ((invuln_timer div 4) mod 2 == 0);
    else visible = true;

    // [FIX] Aplicar gravedad y movimiento vertical también en damage
    v_speed += grav;
    if (place_meeting(x, y + v_speed, oFloor)) {
        while (!place_meeting(x, y + sign(v_speed), oFloor)) y += sign(v_speed);
        v_speed = 0;
    } else y += v_speed;

    x_prev = x;
    y_prev = y;
    exit;
} else {
    if (sprite_idle_guardado != -1) {
        sprite_index = sprite_idle_guardado;
        mask_index   = sprite_idle_guardado;
        sprite_idle_guardado = -1;
    }
}

// CONGELAMIENTO
if (congelado_timer > 0) {
    congelado_timer--;
}

if (estado_muerte) {
    if (respawn_timer > 0) respawn_timer--;
    else {
        if (instance_exists(oNetwork) && oNetwork.server_socket >= 0) {
            oNetwork.respawnar_jugador(player_index, character_id);
        }
    }
    if (invuln_timer > 0) invuln_timer--;
    exit;
}

if (invuln_timer > 0) invuln_timer--;

if (quemadura_timer > 0) {
    quemadura_timer--;
    quemadura_tick_timer--;

    if (quemadura_tick_timer <= 0) {
        hp = max(0, hp - quemadura_dano);
        flash_timer = 12;

        for (var i = 0; i < 3; i++) {
            var _flama = instance_create_layer(x + random_range(-10, 10), y - 30, "Instances", oFireShockEmber);
            if (instance_exists(_flama)) {
                _flama.v_speed = random_range(1, 3);
                _flama.h_speed = random_range(-2, 2);
            }
        }

        if (hp <= 0 && !estado_muerte) {
            hp = 0;
            if (instance_exists(oNetwork)) {
                if (oNetwork.server_socket >= 0) oNetwork.iniciar_muerte(player_index);
                else if (oNetwork.socket >= 0) oNetwork.avisar_muerte(player_index);
            }
        }

        quemadura_tick_timer = 60;
    }
}

// --- PARÁLISIS ---
if (paralizado_timer > 0) {
    paralizado_timer--;
    if (sprite_exists(datos_personaje.sprite_idle)) sprite_index = datos_personaje.sprite_idle;
    image_speed = 0;
    if (flash_timer > 0) flash_timer--;
    if (invuln_timer > 0) visible = ((invuln_timer div 4) mod 2 == 0);
    else visible = true;

    // [FIX] Aplicar gravedad incluso en parálisis
    v_speed += grav;
    if (place_meeting(x, y + v_speed, oFloor)) {
        while (!place_meeting(x, y + sign(v_speed), oFloor)) y += sign(v_speed);
        v_speed = 0;
    } else y += v_speed;

    // Pushback horizontal también en parálisis
    if (abs(h_speed_push) > 0.1) {
        if (!place_meeting(x + h_speed_push, y, oFloor)) x += h_speed_push;
        else h_speed_push = 0;
        h_speed_push = lerp(h_speed_push, 0, 0.25);
    } else h_speed_push = 0;

    x_prev = x;
    y_prev = y;

    if (paralizado_timer <= 0) {
        image_speed = 1;
        damage_sprite_timer = 0;
        sprite_idle_guardado = -1;

        if (state != ESTADO_RIVAL.HABILIDAD && state != ESTADO_RIVAL.HIDE) {
            state = ESTADO_RIVAL.NORMAL;
            sprite_index = datos_personaje.sprite_idle;
        }
    }

    exit;
}

if (magia_activa_timer > 0) magia_activa_timer--;

switch (state) {
    case ESTADO_RIVAL.NORMAL:
        // --- LÓGICA DE CONGELADO ---
        var _vel_normal = datos_personaje.spd;
        if (congelado_timer > 0) {
            _vel_normal *= 0.5;
        }

        if (dash_timer > 0) {
            dash_timer--;
            if (variable_struct_exists(datos_personaje, "sprite_dash")
                && sprite_exists(datos_personaje.sprite_dash)
                && datos_personaje.sprite_dash != -1) {
                sprite_index = datos_personaje.sprite_dash;
            }
        } else {
            if (aereo_estado == 1) {
                if (sprite_exists(datos_personaje.sprite_jump)) sprite_index = datos_personaje.sprite_jump;
            } else if (aereo_estado == 2) {
                if (sprite_exists(datos_personaje.sprite_fall)) sprite_index = datos_personaje.sprite_fall;
            } else {
                var esta_moviendose = (x != x_prev || y != y_prev);
                if (esta_moviendose) {
                    if (sprite_exists(datos_personaje.sprite_walk)) sprite_index = datos_personaje.sprite_walk;
                } else {
                    if (sprite_exists(datos_personaje.sprite_idle)) sprite_index = datos_personaje.sprite_idle;
                }
            }
        }
        break;

    case ESTADO_RIVAL.ATACANDO:
        if (image_index >= image_number - 1) {
            state = ESTADO_RIVAL.NORMAL;
            hitbox_creada = false;
            ataque_por_red = false;
        }
        var _lampara = instance_place(x, y, oTvLight);
        if (instance_exists(_lampara)) {
            var _dir = sign(_lampara.x - x);
            if (_dir == 0) _dir = image_xscale;
            _lampara.swing_vel += _dir * _lampara.swing_empuje;
        }
        break;

    case ESTADO_RIVAL.REGENERANDO:
        state = ESTADO_RIVAL.NORMAL;
        break;

    case ESTADO_RIVAL.HABILIDAD:
        habilidad_v_activa = true;

        if (datos_personaje.habilidad_tipo == HABILIDAD.FLOWERY_RUSH) {
            invuln_timer = max(invuln_timer, 2);

            if (flowery_fase == 0) {
                h_speed = 0; v_speed = 0;
                grav = 0;
                sprite_index = datos_personaje.habilidad_sprite;
                mask_index = datos_personaje.habilidad_sprite;
                image_speed = 1;

                flowery_prep_timer++;
                if (flowery_prep_timer >= 60) {
                    flowery_fase = 1;
                    sprite_index = datos_personaje.habilidad_anim;
                    mask_index = datos_personaje.habilidad_anim;
                    image_index = 0; image_speed = 1;
                    flowery_prep_timer = 0;
                }
            } else if (flowery_fase == 1) {
                sprite_index = datos_personaje.habilidad_anim;
                mask_index = datos_personaje.habilidad_anim;

                grav = 0;
                v_speed = 0;
                h_speed = 0;

                var _step_x = flowery_rush_dir * flowery_velocidad_carrera;

                var _check_x = x + _step_x;
                var _check_y = y - 16;

                var _hay_pared = false;

                var _hit_floor = collision_rectangle(
                    _check_x - (sprite_get_width(sprite_index) * 0.5), _check_y - 16,
                    _check_x + (sprite_get_width(sprite_index) * 0.5), _check_y + 16,
                    oFloor, false, true
                );

                if (instance_exists(_hit_floor)) {
                    if (_hit_floor.object_index == oFloor) {
                        _hay_pared = true;
                    }
                }

                if (!_hay_pared) {
                    x += _step_x;
                } else {
                    state = ESTADO_RIVAL.NORMAL;
                    grav = 0.4;
                    habilidad_v_activa = false;
                    sprite_index = datos_personaje.sprite_idle;
                    mask_index = datos_personaje.sprite_idle;
                    image_index = 0; image_speed = 1;
                    h_speed = 0;
                    flowery_trail_x = [];
                    flowery_trail_y = [];
                    break;
                }

                flowery_trail_timer++;
                if (flowery_trail_timer >= 2) {
                    flowery_trail_timer = 0;
                    for (var _i = array_length(flowery_trail_x) - 1; _i > 0; _i--) {
                        flowery_trail_x[_i] = flowery_trail_x[_i - 1];
                        flowery_trail_y[_i] = flowery_trail_y[_i - 1];
                    }
                    flowery_trail_x[0] = x;
                    flowery_trail_y[0] = y;
                }

                if (!place_meeting(x, y + 1, oFloor)) {
                    if (flowery_trail_timer == 0) {
                        var _plat = instance_create_layer(x, y + 16, "Instances", oFloweryPlatform);
                        if (instance_exists(_plat)) {
                            _plat.sprite_index = sprFlowery_Flower;
                            _plat.mask_index = sprFlowery_Flower;
                            _plat.image_xscale = flowery_rush_dir;
                        }
                    }
                }

                if ((flowery_rush_dir > 0 && x >= flowery_rush_pos_final) || (flowery_rush_dir < 0 && x <= flowery_rush_pos_final)) {
                    state = ESTADO_RIVAL.NORMAL;
                    grav = 0.4;
                    habilidad_v_activa = false;
                    sprite_index = datos_personaje.sprite_idle;
                    mask_index = datos_personaje.sprite_idle;
                    image_index = 0; image_speed = 1;
                    h_speed = 0;
                    flowery_trail_x = [];
                    flowery_trail_y = [];
                }
            }
            break;
        }

        if (datos_personaje.habilidad_tipo == HABILIDAD.DEFENDER) {
            h_speed = 0; v_speed = 0;
            sprite_index = datos_personaje.habilidad_sprite;
            mask_index = datos_personaje.habilidad_sprite;
            image_index = datos_personaje.escudo_frame;
            image_speed = 0;

            if (escudo_roto) {
                state = ESTADO_RIVAL.NORMAL;
                escudo_activo = false;
                habilidad_v_activa = false;
                sprite_index = datos_personaje.sprite_idle;
                mask_index = datos_personaje.sprite_idle;
                image_index = 0;
                image_speed = 1;
            }
            break;
        }

        if (datos_personaje.habilidad_tipo == HABILIDAD.PUSHBACK) {
            if (pushback_fase == 1) {
                depth = -100;
                if (sprite_exists(datos_personaje.habilidad_anim)) {
                    sprite_index = datos_personaje.habilidad_anim;
                }
            }
            else if (pushback_fase == 2) {
                if (variable_struct_exists(datos_personaje, "habilidad_sprite_throw") && sprite_exists(datos_personaje.habilidad_sprite_throw)) {
                    sprite_index = datos_personaje.habilidad_sprite_throw;
                }
            }
            break;
        }

        if (array_length(datos_personaje.habilidades) > 0
            && datos_personaje.habilidades[0].tipo == HABILIDAD_MAGICA.RUDE_BUSTER) {
            if (!hab_en_fase_cast) {
                if (image_index >= sprite_get_number(sprite_index) - 1) {
                    hab_en_fase_cast = true;
                    image_index = 0;
                }
            } else {
                state = ESTADO_RIVAL.NORMAL;
                sprite_index = datos_personaje.sprite_idle;
                image_index  = 0;
                hab_en_fase_cast = false;
            }
            break;
        }

        if (!hab_en_fase_cast) {
            if (image_index >= sprite_get_number(sprite_index) - 1) {
                hab_en_fase_cast = true;
                image_index = 0;
                if (sprite_exists(hab_sprite_cast)) sprite_index = hab_sprite_cast;
            }
        } else {
            if (image_index >= sprite_get_number(sprite_index) - 1) {
                state = ESTADO_RIVAL.NORMAL;
                sprite_index = datos_personaje.sprite_idle;
                image_index = 0;
                hab_en_fase_cast = false;
                hab_sprite_cast  = -1;
            }
        }
        break;

    case ESTADO_RIVAL.HIDE:
        if (sprite_exists(datos_personaje.habilidad_anim)) {
            sprite_index = datos_personaje.habilidad_anim;
            mask_index = datos_personaje.habilidad_anim;
        }
        break;

    case ESTADO_RIVAL.OMEGA_POWERUP:
        sprite_index = datos_personaje.omega_spr_powerup;
        mask_index   = datos_personaje.omega_spr_powerup;
        omega_trail_timer++;
        if (omega_trail_timer >= datos_personaje.omega_trail_interval) {
            omega_trail_timer = 0;
            for (var _i = omega_trail_count - 1; _i > 0; _i--) {
                omega_trail_x[_i] = omega_trail_x[_i - 1];
                omega_trail_y[_i] = omega_trail_y[_i - 1];
            }
            omega_trail_x[0] = x;
            omega_trail_y[0] = y;
        }
        break;

    case ESTADO_RIVAL.OMEGA_JARONA:
        sprite_index = datos_personaje.omega_spr_jarona;
        mask_index   = datos_personaje.omega_spr_jarona;
        omega_trail_timer++;
        if (omega_trail_timer >= datos_personaje.omega_trail_interval) {
            omega_trail_timer = 0;
            for (var _i = omega_trail_count - 1; _i > 0; _i--) {
                omega_trail_x[_i] = omega_trail_x[_i - 1];
                omega_trail_y[_i] = omega_trail_y[_i - 1];
            }
            omega_trail_x[0] = x;
            omega_trail_y[0] = y;
        }
        break;

    case ESTADO_RIVAL.OMEGA_DEFLECT:
        sprite_index = datos_personaje.omega_spr_deflect;
        mask_index   = datos_personaje.omega_spr_deflect;
        break;
}

// Pushback horizontal
if (abs(h_speed_push) > 0.1) {
    if (!place_meeting(x + h_speed_push, y, oFloor)) x += h_speed_push;
    else {
        while (!place_meeting(x + sign(h_speed_push), y, oFloor)) x += sign(h_speed_push);
        h_speed_push = 0;
    }
    h_speed_push = lerp(h_speed_push, 0, 0.25);
} else h_speed_push = 0;

// [FIX] GRAVEDAD Y MOVIMIENTO VERTICAL (indispensable para la parábola del JARONA)
if (state != ESTADO_RIVAL.OMEGA_POWERUP && state != ESTADO_RIVAL.OMEGA_JARONA && state != ESTADO_RIVAL.OMEGA_DEFLECT) {
    v_speed += grav;

    if (place_meeting(x, y + v_speed, oFloor)) {
        while (!place_meeting(x, y + sign(v_speed), oFloor)) y += sign(v_speed);
        v_speed = 0;
    } else {
        y += v_speed;
    }
}

if (flash_timer > 0) flash_timer--;

with (oTvPlatform) {
    if (place_meeting(other.x, other.y + 1, id) || position_meeting(other.x, other.y + 1, id)) {
        other.y += (y - y_anterior);
        if (y < y_anterior) {
            other.y = bbox_top - (other.bbox_bottom - other.y);
            other.v_speed = 0;
        }
    }
}

x_prev = x;
y_prev = y;

if (invuln_timer > 0) visible = ((invuln_timer div 4) mod 2 == 0);
else visible = true;