// ==========================================
// CONGELADO POR FIN DE COMBATE (GANADOR)
// ==========================================
if (variable_global_exists("combate_terminado") && global.combate_terminado) {
    if (global.ganador_slot == player_index) {
        h_speed = 0;
        v_speed = 0;

        if (variable_struct_exists(datos_personaje, "sprite_victory") && sprite_exists(datos_personaje.sprite_victory)) {
            sprite_index = datos_personaje.sprite_victory;
        } else if (variable_struct_exists(datos_personaje, "sprite_pose") && sprite_exists(datos_personaje.sprite_pose)) {
            sprite_index = datos_personaje.sprite_pose;
        }
        image_index = 0;
        image_speed = 1;
    }
    exit;
}
mp = 100;

_gp_id = function() {
    if (!variable_global_exists("gp_index")) return -1;
    if (global.gp_index >= 0) {
        return gamepad_is_connected(global.gp_index) ? global.gp_index : -1;
    }
    for (var _g = 0; _g < 12; _g++) {
        if (gamepad_is_connected(_g)) return _g;
    }
    return -1;
};

if (!variable_global_exists("key_jump"))    global.key_jump    = vk_space;
if (!variable_global_exists("key_attack"))  global.key_attack  = ord("X");
if (!variable_global_exists("key_magic"))   global.key_magic   = ord("K");
if (!variable_global_exists("key_ability")) global.key_ability = ord("V");
if (!variable_global_exists("key_dash"))    global.key_dash    = vk_shift;
if (!variable_global_exists("key_right"))   global.key_right   = vk_right;
if (!variable_global_exists("key_left"))    global.key_left    = vk_left;
if (!variable_global_exists("pad_jump"))    global.pad_jump    = 0;
if (!variable_global_exists("pad_attack"))  global.pad_attack  = 2;
if (!variable_global_exists("pad_magic"))   global.pad_magic   = 1;
if (!variable_global_exists("pad_ability")) global.pad_ability = 3;
if (!variable_global_exists("pad_dash"))    global.pad_dash    = 7;
if (!variable_global_exists("pad_left"))    global.pad_left    = 10;
if (!variable_global_exists("pad_right"))   global.pad_right   = 11;
if (!variable_global_exists("gp_index"))    global.gp_index    = -1;

var _gp = _gp_id();
var _gp_ok = (_gp >= 0);

var _kb_jump    = keyboard_check_pressed(global.key_jump);
var _kb_jump_rel= keyboard_check_released(global.key_jump);
var _kb_attack  = keyboard_check_pressed(global.key_attack);
var _kb_magic   = keyboard_check_pressed(global.key_magic);
var _kb_ability = keyboard_check_pressed(global.key_ability);
var _kb_dash    = keyboard_check_pressed(global.key_dash);
var _kb_right   = keyboard_check(global.key_right);
var _kb_left    = keyboard_check(global.key_left);

var _pad_jump = false; var _pad_jump_rel = false;
var _pad_attack = false; var _pad_magic = false; var _pad_ability = false; var _pad_dash = false;
var _pad_right = false; var _pad_left = false;
if (_gp_ok) {
    _pad_jump    = gamepad_button_check_pressed(_gp, global.pad_jump);
    _pad_jump_rel= !gamepad_button_check(_gp, global.pad_jump);
    _pad_attack  = gamepad_button_check_pressed(_gp, global.pad_attack);
    _pad_magic   = gamepad_button_check_pressed(_gp, global.pad_magic);
    _pad_ability = gamepad_button_check_pressed(_gp, global.pad_ability);
    _pad_dash    = gamepad_button_check_pressed(_gp, global.pad_dash);
    _pad_right   = (gamepad_button_check(_gp, global.pad_right) || gamepad_axis_value(_gp, gp_axislh) > 0.5);
    _pad_left    = (gamepad_button_check(_gp, global.pad_left)  || gamepad_axis_value(_gp, gp_axislh) < -0.5);
}

var _key_jump         = _kb_jump    || _pad_jump;
var _key_jump_release = _kb_jump_rel || _pad_jump_rel;
var _key_attack       = _kb_attack  || _pad_attack;
var _key_magia        = _kb_magic   || _pad_magic;
var _key_habilidad    = _kb_ability || _pad_ability;
var _key_dash         = _kb_dash    || _pad_dash;

var _move = 0;
if (_kb_right || _pad_right) _move += 1;
if (_kb_left  || _pad_left)  _move -= 1;

// 1. DAMAGE SPRITE TIMER
if (damage_sprite_timer > 0) {
    damage_sprite_timer--;
    if (sprite_idle_guardado == -1) sprite_idle_guardado = sprite_index;
    if (variable_struct_exists(datos_personaje, "sprite_damage") && datos_personaje.sprite_damage != -1 && sprite_exists(datos_personaje.sprite_damage)) {
        sprite_index = datos_personaje.sprite_damage;
    }
    if (flash_timer > 0) flash_timer--;

    v_speed += grav;
    if (place_meeting(x + h_speed, y, oFloor) || place_meeting(x + h_speed, y, oTvPlatform)) {
        while (!place_meeting(x + sign(h_speed), y, oFloor) && !place_meeting(x + sign(h_speed), y, oTvPlatform)) x += sign(h_speed);
        h_speed = 0;
    } else x += h_speed;
    if (place_meeting(x, y + v_speed, oFloor) || place_meeting(x, y + v_speed, oTvPlatform)) {
        while (!place_meeting(x, y + sign(v_speed), oFloor) && !place_meeting(x, y + sign(v_speed), oTvPlatform)) y += sign(v_speed);
        v_speed = 0;
    } else y += v_speed;

    if (abs(h_speed_push) > 0.1) {
        if (!place_meeting(x + h_speed_push, y, oFloor) && !place_meeting(x + h_speed_push, y, oTvPlatform)) x += h_speed_push;
        else h_speed_push = 0;
        h_speed_push = lerp(h_speed_push, 0, 0.25);
    } else h_speed_push = 0;

    if (invuln_timer > 0) invuln_timer--;
    if (invuln_timer > 0) visible = ((invuln_timer div 4) mod 2 == 0);
    else visible = true;

    var _cancel_hurt = keyboard_check_pressed(vk_space) || keyboard_check_pressed(ord("Z"))
                    || keyboard_check_pressed(ord("X")) || keyboard_check_pressed(ord("J"))
                    || keyboard_check_pressed(vk_shift) || keyboard_check_pressed(ord("V"))
                    || (_gp_ok && gamepad_button_check_pressed(_gp, global.pad_jump))
                    || (_gp_ok && gamepad_button_check_pressed(_gp, global.pad_attack))
                    || (_gp_ok && gamepad_button_check_pressed(_gp, global.pad_magic))
                    || (_gp_ok && gamepad_button_check_pressed(_gp, global.pad_ability))
                    || (_gp_ok && gamepad_button_check_pressed(_gp, global.pad_dash));

    if (_cancel_hurt) damage_sprite_timer = 0;
    else {
        mask_index = datos_personaje.sprite_idle;
        exit;
    }
} else {
    if (sprite_idle_guardado != -1) {
        sprite_index = sprite_idle_guardado;
        sprite_idle_guardado = -1;
    }
}

// 2. CAMBIO DE PERSONAJE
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
        puedo_atacar = true;
        hitbox_creada = false;
        habilidad_es_magica = false;
        paralizado_timer = 0;
        xslash_ciclos = 0;
        dash_timer = 0;
        dash_cooldown = 0;
        hide_timer = 0;
        pushback_target = noone;
        pushback_fase = 0;
        pushback_timer = 0;
        aereo_estado_anterior = 0;
        grav = 0.4;
        visible = true;
        omega_timer = 0;
        damage_sprite_timer = 0;
        sprite_idle_guardado = -1;
        doble_salto_usado = false;
        escudo_activo = false;
        escudo_roto = false;
        habilidad_v_activa = false;
        flowery_fase = 0;
        flowery_prep_timer = 0;
        flowery_trail_x = [];
        flowery_trail_y = [];
        quemadura_timer = 0;
        quemadura_tick_timer = 0;
        congelado_timer = 0;
        fb_timer = 0;
        fb_fase = 0;
        if (instance_exists(fb_hitbox)) instance_destroy(fb_hitbox);
        fb_hitbox = noone;
        fb_tick_timer = 0;
        fb_oleadas_hechas = 0;
    }
}

// ==========================================
// 3. ESTADO MUERTE (oPlayer) - CORREGIDO
// ==========================================
if (estado_muerte) {
    // [FIX] Siempre irse fuera de la room al morir (para evitar colisiones)
    x = 10000;
    y = 10000;
    
    visible = false;
    mask_index = -1;

    if (vidas > 0) {
        // Aún tiene vidas → esperar respawn
        if (respawn_timer > 0) {
            respawn_timer--;
            exit;
        } else {
            // [FIX] Host: respawnear localmente
            if (instance_exists(oNetwork) && oNetwork.server_socket >= 0) {
                oNetwork.respawnar_jugador(player_index, character_id);
            }
            exit;
        }
    } else {
        // 0 vidas → Muerto definitivo (espectador)
        // Se queda en x=10000 para siempre
        respawn_timer = 0;
        exit;
    }
}

if (invuln_timer > 0) invuln_timer--;

// 4. QUEMADURA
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
            estado_muerte = true;
            vidas = max(0, vidas - 1);
            if (vidas > 0) respawn_timer = 120;
            else           respawn_timer = 0;
            if (instance_exists(oNetwork)) {
                if (oNetwork.server_socket >= 0) oNetwork.iniciar_muerte(player_index);
                else if (oNetwork.socket >= 0) oNetwork.avisar_muerte(player_index);
            }
        }
        quemadura_tick_timer = 60;
    }
}

// 5. PARÁLISIS
if (state == ESTADO.OMEGA_POWERUP) {
    paralizado_timer = 0;
    quemadura_timer = 0;
}

if (paralizado_timer > 0 && state != ESTADO.OMEGA_JARONA && state != ESTADO.OMEGA_DEFLECT && state != ESTADO.OMEGA_POWERUP) {
    paralizado_timer--;
    if (variable_struct_exists(datos_personaje, "sprite_damage") && datos_personaje.sprite_damage != -1) {
        sprite_index = datos_personaje.sprite_damage;
        image_speed = 0;
    }
    h_speed = 0;
    v_speed += grav;
    if (place_meeting(x + h_speed, y, oFloor) || place_meeting(x + h_speed, y, oTvPlatform)) {
        while (!place_meeting(x + sign(h_speed), y, oFloor) && !place_meeting(x + sign(h_speed), y, oTvPlatform)) x += sign(h_speed);
        h_speed = 0;
    }
    x += h_speed;
    if (place_meeting(x, y + v_speed, oFloor) || place_meeting(x, y + v_speed, oTvPlatform)) {
        while (!place_meeting(x, y + sign(v_speed), oFloor) && !place_meeting(x, y + sign(v_speed), oTvPlatform)) y += sign(v_speed);
        v_speed = 0;
    }
    y += v_speed;
    if (flash_timer > 0) flash_timer--;
    if (invuln_timer > 0) visible = ((invuln_timer div 4) mod 2 == 0);
    else visible = true;
    mask_index = datos_personaje.sprite_idle;
    if (paralizado_timer <= 0) {
        image_speed = 1;
        damage_sprite_timer = 0;
        sprite_idle_guardado = -1;
        if (state != ESTADO.HABILIDAD && state != ESTADO.HIDE) {
            state = ESTADO.NORMAL;
            sprite_index = datos_personaje.sprite_idle;
        }
    }
    exit;
}

// 6. COOLDOWNS
if (cooldown_ataque > 0) cooldown_ataque--;
if (cooldown_habilidad > 0) cooldown_habilidad--;
if (dash_cooldown > 0) dash_cooldown--;
if (magia_activa_timer > 0) magia_activa_timer--;

// 7. MÁQUINA DE ESTADOS
switch (state) {
    case ESTADO.NORMAL:
        if (!puedo_atacar) puedo_atacar = true;

        if (congelado_timer > 0) {
            congelado_timer--;
            h_speed = _move * datos_personaje.spd * 0.5;
        } else {
            h_speed = _move * datos_personaje.spd;
        }

        if (_move != 0) image_xscale = _move;

        var _en_suelo = place_meeting(x, y + 1, oFloor) || place_meeting(x, y + 1, oTvPlatform) || position_meeting(x, y + 1, oTvPlatform);

        if (_en_suelo) {
            doble_salto_usado = false;
            if (v_speed > 0) v_speed = 0;
            if (_key_jump) {
                v_speed = -10;
                if (audio_exists(sfxJump)) audio_play_sound(sfxJump, 10, false);
            }
        } else {
            if (_key_jump && !doble_salto_usado) {
                v_speed = -8;
                doble_salto_usado = true;
                if (audio_exists(sfxJump)) audio_play_sound(sfxJump, 10, false);
                var _p = instance_create_layer(x, y + (sprite_get_height(sprite_index) / 2), "Instances", oJumpParticle);
                if (instance_exists(_p)) {
                    _p.image_index = irandom(7);
                    _p.spd_x = random_range(-1, 1);
                    _p.spd_y = 2;
                }
            }
        }

        if (_key_dash && dash_cooldown <= 0 && dash_timer <= 0) {
            if (_move == 0) {
                image_xscale = sign(image_xscale);
                if (image_xscale == 0) image_xscale = 1;
            }
            dash_timer    = datos_personaje.dash_duracion;
            dash_cooldown = datos_personaje.dash_cooldown_max;
            v_speed = 0;
            if (instance_exists(oNetwork)) oNetwork.enviar_dash(player_index, image_xscale, dash_timer);
        }
        if (dash_timer > 0) {
            dash_timer--;
            h_speed = image_xscale * datos_personaje.spd * datos_personaje.dash_velocidad;
            v_speed = 0;
        }

        if (dash_timer > 0) {
            if (variable_struct_exists(datos_personaje, "sprite_dash") && sprite_exists(datos_personaje.sprite_dash) && datos_personaje.sprite_dash != -1) {
                sprite_index = datos_personaje.sprite_dash;
            }
        } else {
            if (_en_suelo) {
                if (_move != 0) { if (sprite_exists(datos_personaje.sprite_walk)) sprite_index = datos_personaje.sprite_walk; }
                else { if (sprite_exists(datos_personaje.sprite_idle)) sprite_index = datos_personaje.sprite_idle; }
            } else {
                if (v_speed < 0) { if (sprite_exists(datos_personaje.sprite_jump)) sprite_index = datos_personaje.sprite_jump; }
                else { if (sprite_exists(datos_personaje.sprite_fall)) sprite_index = datos_personaje.sprite_fall; }
            }
        }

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
            if (variable_struct_exists(datos_personaje, "sfx_ataque") && is_array(datos_personaje.sfx_ataque) && array_length(datos_personaje.sfx_ataque) > 0) {
                var _sfx_list = datos_personaje.sfx_ataque;
                var _sfx_pick = _sfx_list[irandom(array_length(_sfx_list) - 1)];
                if (audio_exists(_sfx_pick)) audio_play_sound(_sfx_pick, 10, false);
            }
            var _lampara = instance_place(x, y, oTvLight);
            if (instance_exists(_lampara)) {
                var _dir = sign(_lampara.x - x);
                if (_dir == 0) _dir = image_xscale;
                _lampara.swing_vel += _dir * _lampara.swing_empuje;
            }
        }

        if (_key_habilidad && cooldown_habilidad <= 0) {
            var _hab_tipo = variable_struct_exists(datos_personaje, "habilidad_tipo") ? datos_personaje.habilidad_tipo : HABILIDAD.NINGUNA;

            if (_hab_tipo == HABILIDAD.DEFENDER) {
                state = ESTADO.HABILIDAD; habilidad_es_magica = false;
                escudo_activo = true; escudo_roto = false;
                habilidad_v_activa = true;
                h_speed = 0; v_speed = 0;
                image_index = 0; image_speed = 0.5;
                sprite_index = datos_personaje.habilidad_sprite;
                mask_index = datos_personaje.habilidad_sprite;
                cooldown_habilidad = datos_personaje.habilidad_cooldown;
                if (audio_exists(datos_personaje.habilidad_sfx_inicio)) audio_play_sound(datos_personaje.habilidad_sfx_inicio, 10, false);
                if (instance_exists(oNetwork)) oNetwork.enviar_habilidad(player_index, character_id, x, y, sign(image_xscale), false);
            }
            else if (_hab_tipo == HABILIDAD.HIDE) {
                state = ESTADO.HIDE;
                hide_timer = datos_personaje.habilidad_duracion;
                h_speed = 0; v_speed = 0;
                habilidad_v_activa = true;
                if (sprite_exists(datos_personaje.habilidad_anim)) {
                    sprite_index = datos_personaje.habilidad_anim;
                    mask_index = datos_personaje.habilidad_anim;
                }
                image_index = 0; image_speed = 1;
                if (audio_exists(datos_personaje.habilidad_sfx_inicio)) audio_play_sound(datos_personaje.habilidad_sfx_inicio, 10, false);
                if (instance_exists(oNetwork)) oNetwork.enviar_hide(player_index, 1);
            }
            else if (_hab_tipo == HABILIDAD.PUSHBACK) {
                var _face = (image_xscale >= 0) ? 1 : -1;
                var _hit_x1 = (_face == 1) ? x : x - 48;
                var _hit_x2 = (_face == 1) ? x + 48 : x;
                var _hit_y1 = y - 40; var _hit_y2 = y + 20;
                var _target = collision_rectangle(_hit_x1, _hit_y1, _hit_x2, _hit_y2, oRival, false, true);
                if (instance_exists(_target)) {
                    state = ESTADO.HABILIDAD; habilidad_es_magica = false;
                    habilidad_v_activa = true;
                    pushback_target = _target; pushback_fase = 1; pushback_timer = 0; pushback_dir = _face;
                    _target.paralizado_timer = 9999; _target.invuln_timer = max(_target.invuln_timer, 9999); _target.h_speed = 0; _target.v_speed = 0;
                    if (sprite_exists(datos_personaje.habilidad_anim)) { sprite_index = datos_personaje.habilidad_anim; image_index = 0; image_speed = 1; }
                    if (audio_exists(sfxGrab)) audio_play_sound(sfxGrab, 10, false);
                    if (instance_exists(oNetwork)) oNetwork.enviar_susie_agarre(player_index, _target.player_index, _face);
                }
            }
            else if (_hab_tipo == HABILIDAD.ESCUDO) {
                var _face_esc = (image_xscale >= 0) ? 1 : -1;
                var _check_x  = x + (_face_esc * 30);
                var _check_y  = y;
                var _hay_suelo_esc = place_meeting(_check_x, _check_y + 32, oFloor);
                var _escudo_cerca = false;
                var _num_esc = instance_number(oShield);
                for (var _i = 0; _i < _num_esc; _i++) {
                    var _sh = instance_find(oShield, _i);
                    if (instance_exists(_sh)) {
                        if (point_distance(_sh.x, _sh.y, _check_x, _check_y) < 60) { _escudo_cerca = true; break; }
                    }
                }
                if (_hay_suelo_esc && !_escudo_cerca) {
                    state = ESTADO.HABILIDAD; habilidad_es_magica = false;
                    habilidad_v_activa = true;
                    image_index = 0; hitbox_creada = false; habilidad_ya_spawneada = false;
                    if (variable_struct_exists(datos_personaje, "habilidad_anim") && sprite_exists(datos_personaje.habilidad_anim)) {
                        sprite_index = datos_personaje.habilidad_anim;
                    }
                }
            }
            else if (_hab_tipo == HABILIDAD.FLOWERY_RUSH) {
                state = ESTADO.HABILIDAD; habilidad_es_magica = false;
                habilidad_v_activa = true;
                h_speed = 0; v_speed = 0;
                image_index = 0; image_speed = 1;
                sprite_index = datos_personaje.habilidad_sprite;
                mask_index = datos_personaje.habilidad_sprite;
                cooldown_habilidad = datos_personaje.habilidad_cooldown;
                flowery_fase = 0;
                flowery_prep_timer = 0;
                flowery_rush_dir = image_xscale;
                flowery_rush_pos_inicial = x;
                flowery_rush_pos_final = x + (flowery_rush_dir * 500);
                flowery_trail_x = array_create(10, x);
                flowery_trail_y = array_create(10, y);
                flowery_trail_timer = 0;
                if (audio_exists(datos_personaje.habilidad_sfx_inicio)) audio_play_sound(datos_personaje.habilidad_sfx_inicio, 10, false);
                if (instance_exists(oNetwork)) oNetwork.enviar_habilidad(player_index, character_id, x, y, sign(image_xscale), false);
            }
        }

        // MAGIA
        var _hab_slot = -1;
        if (_key_magia) {
            if (_gp_ok) {
                if (gamepad_button_check(_gp, gp_padu) || gamepad_axis_value(_gp, gp_axislv) < -0.5)         _hab_slot = 1;
                else if (gamepad_button_check(_gp, gp_padd) || gamepad_axis_value(_gp, gp_axislv) > 0.5)  _hab_slot = 2;
                else if (gamepad_button_check(_gp, gp_padr) || gamepad_axis_value(_gp, gp_axislh) > 0.5) _hab_slot = 3;
                else                _hab_slot = 0;
            } else {
                if (keyboard_check(vk_up))         _hab_slot = 1;
                else if (keyboard_check(vk_down))  _hab_slot = 2;
                else if (keyboard_check(vk_right)) _hab_slot = 3;
                else                               _hab_slot = 0;
            }
        }

        if (_hab_slot != -1 && state == ESTADO.NORMAL) {
            var _hab_mag = datos_personaje.habilidades[_hab_slot];
            if (_hab_mag.tipo != HABILIDAD_MAGICA.NINGUNA) {
                if (mp >= _hab_mag.costo_mp) {
                    mp = max(0, mp - _hab_mag.costo_mp);
                    magia_activa_timer = 40;
                    if (instance_exists(oNetwork)) oNetwork.enviar_habilidad_magica(player_index, _hab_mag.tipo, x, y, hp, mp, 1, 0);

                    if (_hab_mag.tipo == HABILIDAD_MAGICA.OMEGA_FLOWERY) {
                        state = ESTADO.OMEGA_POWERUP; habilidad_es_magica = false; habilidad_actual = _hab_slot;
                        omega_timer = 0; omega_parpadeo_timer = 0; omega_parry_timer = 0; omega_hit_cd = 0; omega_sfx_playing = -1;
                        sprite_index = datos_personaje.omega_spr_powerup;
                        image_index = 0; image_speed = 1;
                        omega_trail_count = datos_personaje.omega_trail_count; omega_trail_x = array_create(omega_trail_count, x); omega_trail_y = array_create(omega_trail_count, y); omega_trail_timer = 0;
                        omega_sfx_fase = 1;
                        if (audio_exists(datos_personaje.omega_sfx_inicio)) omega_sfx_playing = audio_play_sound(datos_personaje.omega_sfx_inicio, 10, false);
                        if (instance_exists(oNetwork)) oNetwork.enviar_omega_flowery(player_index, 1, x, y);
                    }
                    else if (_hab_mag.tipo == HABILIDAD_MAGICA.CHARGE_BUSTER) {
                        state = ESTADO.HABILIDAD; habilidad_es_magica = true; habilidad_actual = _hab_slot;
                        hab_efecto_ya_aplicado = false; hab_en_fase_cast = false; hab_sprite_pray = _hab_mag.sprite_pray; hab_sprite_cast = -1; hab_frame_efecto = _hab_mag.frame_efecto;
                        image_index = 0; image_speed = 1;
                        charge_dir = (image_xscale >= 0) ? 1 : -1; charge_timer = 30; charge_hit = false;
                        if (sprite_exists(_hab_mag.sprite_pray)) sprite_index = _hab_mag.sprite_pray;
                        if (is_array(_hab_mag.sfx) && array_length(_hab_mag.sfx) > 0) { if (audio_exists(_hab_mag.sfx[0])) audio_play_sound(_hab_mag.sfx[0], 10, false); }
                    }
                    else if (_hab_mag.tipo == HABILIDAD_MAGICA.OK_HEAL) {
                        state = ESTADO.HABILIDAD; habilidad_es_magica = true; habilidad_actual = _hab_slot;
                        hab_efecto_ya_aplicado = false; hab_en_fase_cast = false; hab_sprite_pray = _hab_mag.sprite_pray; hab_sprite_cast = -1; hab_frame_efecto = _hab_mag.frame_efecto;
                        image_index = 0; image_speed = 1;
                        if (sprite_exists(_hab_mag.sprite_pray)) sprite_index = _hab_mag.sprite_pray;
                        if (is_array(_hab_mag.sfx) && array_length(_hab_mag.sfx) > 0) { if (audio_exists(_hab_mag.sfx[0])) audio_play_sound(_hab_mag.sfx[0], 10, false); }
                    }
                    else if (_hab_mag.tipo == HABILIDAD_MAGICA.FIRE_SHOCK) {
                        state = ESTADO.HABILIDAD; habilidad_es_magica = true; habilidad_actual = _hab_slot;
                        hab_efecto_ya_aplicado = false; hab_en_fase_cast = false; hab_sprite_pray = _hab_mag.sprite_pray; hab_sprite_cast = -1; hab_frame_efecto = _hab_mag.frame_efecto;
                        image_index = 0; image_speed = 1;
                        if (sprite_exists(_hab_mag.sprite_pray)) sprite_index = _hab_mag.sprite_pray;
                        if (is_array(_hab_mag.sfx) && array_length(_hab_mag.sfx) > 0) { if (audio_exists(_hab_mag.sfx[0])) audio_play_sound(_hab_mag.sfx[0], 10, false); }
                    }
                    else if (_hab_mag.tipo == HABILIDAD_MAGICA.FLOWER_BLOOM) {
                        state = ESTADO.HABILIDAD; habilidad_es_magica = true; habilidad_actual = _hab_slot;
                        hab_efecto_ya_aplicado = false; hab_en_fase_cast = false; hab_sprite_pray = _hab_mag.sprite_pray; hab_sprite_cast = -1; hab_frame_efecto = _hab_mag.frame_efecto;
                        image_index = 0; image_speed = 1;
                        if (sprite_exists(_hab_mag.sprite_pray)) sprite_index = _hab_mag.sprite_pray;
                        if (is_array(_hab_mag.sfx) && array_length(_hab_mag.sfx) > 0) { if (audio_exists(_hab_mag.sfx[0])) audio_play_sound(_hab_mag.sfx[0], 10, false); }
                        fb_timer = 0;
                        fb_fase = 0;
                    }
                    else if (_hab_mag.tipo == HABILIDAD_MAGICA.JARONA) {
                        state = ESTADO.HABILIDAD; habilidad_es_magica = true; habilidad_actual = _hab_slot;
                        hab_efecto_ya_aplicado = false; hab_en_fase_cast = false; hab_sprite_pray = _hab_mag.sprite_pray; hab_sprite_cast = -1; hab_frame_efecto = _hab_mag.frame_efecto;
                        image_index = 0; image_speed = 1;
                        if (sprite_exists(_hab_mag.sprite_pray)) sprite_index = _hab_mag.sprite_pray;
                        if (is_array(_hab_mag.sfx) && array_length(_hab_mag.sfx) > 0) { if (audio_exists(_hab_mag.sfx[0])) audio_play_sound(_hab_mag.sfx[0], 10, false); }
                        flowery_fase = 0;
                        flowery_prep_timer = 0;
                        flowery_rush_dir = image_xscale;
                        flowery_rush_pos_inicial = x;
                        flowery_rush_pos_final = x + (flowery_rush_dir * _hab_mag.jarona_distancia_total);
                    }
                    else {
                        state = ESTADO.HABILIDAD; habilidad_es_magica = true; habilidad_actual = _hab_slot;
                        hab_efecto_ya_aplicado = false; hab_en_fase_cast = false; hab_sprite_pray = _hab_mag.sprite_pray; hab_sprite_cast = _hab_mag.sprite_cast; hab_frame_efecto = _hab_mag.frame_efecto;
                        image_index = 0; image_speed = 1; xslash_ciclos = 0;
                        if (sprite_exists(_hab_mag.sprite_pray)) sprite_index = _hab_mag.sprite_pray;
                        if (is_array(_hab_mag.sfx) && array_length(_hab_mag.sfx) > 0) { if (audio_exists(_hab_mag.sfx[0])) audio_play_sound(_hab_mag.sfx[0], 10, false); }
                    }
                }
            }
        }
        break;

    // ESTADO HIDE
    case ESTADO.HIDE:
        h_speed = 0; v_speed = 0;
        if (hide_timer > 0) hide_timer--;
        if (sprite_exists(datos_personaje.habilidad_anim)) {
            sprite_index = datos_personaje.habilidad_anim;
            mask_index = datos_personaje.habilidad_anim;
        }

        var _salir_hide = keyboard_check(global.key_right) || keyboard_check(vk_right)
                        || keyboard_check(global.key_left)  || keyboard_check(vk_left)
                        || keyboard_check_pressed(global.key_jump) || keyboard_check_pressed(vk_space) || keyboard_check_pressed(ord("Z"))
                        || keyboard_check_pressed(global.key_attack) || keyboard_check_pressed(ord("X")) || keyboard_check_pressed(ord("J"))
                        || keyboard_check_pressed(global.key_ability) || keyboard_check_pressed(ord("V")) || keyboard_check_pressed(ord("L"));
        if (_gp_ok) {
            _salir_hide = _salir_hide
                || gamepad_button_check(_gp, global.pad_right) || gamepad_button_check(_gp, global.pad_left)
                || gamepad_button_check_pressed(_gp, global.pad_jump)
                || gamepad_button_check_pressed(_gp, global.pad_attack)
                || gamepad_button_check_pressed(_gp, global.pad_ability);
        }
        if (_salir_hide) hide_timer = 0;

        if (hide_timer <= 0) {
            state = ESTADO.NORMAL;
            puedo_atacar = true;
            sprite_index = datos_personaje.sprite_idle;
            mask_index   = datos_personaje.sprite_idle;
            habilidad_v_activa = false;
            image_index = 0; image_speed = 1;
            cooldown_habilidad = 300;
            if (instance_exists(oNetwork)) oNetwork.enviar_hide(player_index, 0);
        }
        break;

    // ESTADO OMEGA_POWERUP
    case ESTADO.OMEGA_POWERUP:
        h_speed = 0; v_speed = 0;
        invuln_timer = max(invuln_timer, 2);
        paralizado_timer = 0;
        quemadura_timer = 0;
        congelado_timer = 0;
        damage_sprite_timer = 0;

        sprite_index = datos_personaje.omega_spr_powerup;
        omega_trail_timer++;
        if (omega_trail_timer >= datos_personaje.omega_trail_interval) {
            omega_trail_timer = 0;
            for (var _i = omega_trail_count - 1; _i > 0; _i--) { omega_trail_x[_i] = omega_trail_x[_i - 1]; omega_trail_y[_i] = omega_trail_y[_i - 1]; }
            omega_trail_x[0] = x; omega_trail_y[0] = y;
        }
        if (omega_sfx_fase == 1) {
            var _sfx1_termino = true;
            if (omega_sfx_playing != -1) { if (audio_is_playing(omega_sfx_playing)) _sfx1_termino = false; }
            if (_sfx1_termino) {
                omega_sfx_fase = 2;
                if (audio_exists(datos_personaje.omega_sfx_jarona)) { omega_sfx_jarona_playing = audio_play_sound(datos_personaje.omega_sfx_jarona, 9, false); }
            }
        }
        else if (omega_sfx_fase == 2) {
            var _sfx2_termino = true;
            if (omega_sfx_jarona_playing != -1) { if (audio_is_playing(omega_sfx_jarona_playing)) _sfx2_termino = false; }
            if (_sfx2_termino) {
                omega_sfx_fase = 0; state = ESTADO.OMEGA_JARONA; omega_timer = datos_personaje.omega_duracion; omega_parpadeo_timer = 0; omega_hit_cd = 0;
                sprite_index = datos_personaje.omega_spr_jarona;
                image_index = 0; image_speed = 1; grav = 0;
                if (audio_exists(datos_personaje.omega_sfx_jarona_loop)) { audio_play_sound(datos_personaje.omega_sfx_jarona_loop, 8, false); }
                if (instance_exists(oNetwork)) { oNetwork.enviar_omega_flowery(player_index, 2, x, y); }
            }
        }
        break;

    // ESTADO OMEGA_JARONA
    case ESTADO.OMEGA_JARONA:
        if (omega_timer > 0) omega_timer--;
        if (omega_timer <= datos_personaje.omega_windup_parpadeo) { omega_parpadeo_timer++; visible = ((omega_parpadeo_timer div 4) mod 2 == 0); }
        else { visible = true; }
        if (omega_timer <= 0) {
            state = ESTADO.NORMAL; grav = 0.4; visible = true; sprite_index = datos_personaje.sprite_idle; image_index = 0; image_speed = 1;
            if (instance_exists(oNetwork)) oNetwork.enviar_omega_flowery(player_index, 0, x, y);
            break;
        }

        var _mx = 0;
        var _my = 0;
        if (keyboard_check(global.key_right) || keyboard_check(vk_right)) _mx += 1;
        if (keyboard_check(global.key_left)  || keyboard_check(vk_left))  _mx -= 1;
        if (keyboard_check(global.key_jump)  || keyboard_check(vk_up))    _my -= 1;
        if (keyboard_check(ord("S"))         || keyboard_check(vk_down))  _my += 1;
        if (_gp_ok) {
            if (gamepad_button_check(_gp, gp_padr) || gamepad_axis_value(_gp, gp_axislh) > 0.5) _mx += 1;
            if (gamepad_button_check(_gp, gp_padl) || gamepad_axis_value(_gp, gp_axislh) < -0.5) _mx -= 1;
            if (gamepad_button_check(_gp, gp_padu) || gamepad_axis_value(_gp, gp_axislv) < -0.5) _my -= 1;
            if (gamepad_button_check(_gp, gp_padd) || gamepad_axis_value(_gp, gp_axislv) > 0.5) _my += 1;
        }
        _mx = clamp(_mx, -1, 1);
        _my = clamp(_my, -1, 1);
        h_speed = _mx * datos_personaje.omega_spd_h;
        v_speed = _my * datos_personaje.omega_spd_v;
        if (_mx != 0) image_xscale = sign(_mx);
        sprite_index = datos_personaje.omega_spr_jarona;
        omega_trail_timer++;
        if (omega_trail_timer >= datos_personaje.omega_trail_interval) {
            omega_trail_timer = 0;
            for (var _i = omega_trail_count - 1; _i > 0; _i--) { omega_trail_x[_i] = omega_trail_x[_i - 1]; omega_trail_y[_i] = omega_trail_y[_i - 1]; }
            omega_trail_x[0] = x; omega_trail_y[0] = y;
        }
        if (omega_hit_cd > 0) omega_hit_cd--;
        if (omega_hit_cd <= 0) {
            var _rival_hit = instance_place(x, y, oRival);
            if (instance_exists(_rival_hit)) {
                var _face = sign(x - _rival_hit.x); if (_face == 0) _face = 1;
                var _dmg = datos_personaje.omega_dano_contacto + atk; var _emp = datos_personaje.omega_empuje_contacto;
                if (instance_exists(oNetwork)) {
                    if (oNetwork.server_socket >= 0) { _rival_hit.recibir_dano(_dmg, _face, _emp); oNetwork.enviar_dano_directo(_rival_hit.player_index, _dmg, _face, _emp); }
                    else { oNetwork.enviar_dano_directo(_rival_hit.player_index, _dmg, _face, _emp); }
                } else { _rival_hit.recibir_dano(_dmg, _face, _emp); }
                omega_hit_cd = 20;
            }
        }
        break;

    // ESTADO OMEGA_DEFLECT
    case ESTADO.OMEGA_DEFLECT:
        h_speed = 0; v_speed = 0;
        sprite_index = datos_personaje.omega_spr_deflect;
        omega_parry_timer--;
        if (omega_parry_timer <= 0) {
            state = ESTADO.OMEGA_JARONA; sprite_index = datos_personaje.omega_spr_jarona;
            image_index = 0; image_speed = 1;
            if (audio_exists(datos_personaje.omega_sfx_jarona_loop)) { audio_play_sound(datos_personaje.omega_sfx_jarona_loop, 8, false); }
        }
        break;

    // ESTADO ATACANDO
    case ESTADO.ATACANDO:
        if (place_meeting(x, y + 1, oFloor) || place_meeting(x, y + 1, oTvPlatform)) h_speed = lerp(h_speed, 0, 0.2);

        if (datos_personaje.es_distancia) {
            if (image_index >= image_number * 0.4 && !hitbox_creada) {
                hitbox_creada = true;
                var _spawn_x = x + (image_xscale * 20);
                var _spawn_y = y - 10;
                var _dmg = variable_struct_exists(datos_personaje, "dano_proyectil") ? datos_personaje.dano_proyectil : 15;

                var _proj = instance_create_layer(_spawn_x, _spawn_y, "Instances", oProjectile);
                if (instance_exists(_proj)) {
                    if (variable_struct_exists(datos_personaje, "sprite_proyectil") && sprite_exists(datos_personaje.sprite_proyectil))
                        _proj.sprite_index = datos_personaje.sprite_proyectil;
                    else if (sprite_exists(sprRalseiBullet))
                        _proj.sprite_index = sprRalseiBullet;

                    _proj.dir = (image_xscale >= 0) ? 1 : -1;
                    _proj.spd = 12;
                    _proj.image_xscale = image_xscale;
                    _proj.owner_slot = player_index;
                    _proj.owner_id = player_index;
                    _proj.owner_inst = id;
                    _proj.damage = _dmg + atk;
                }
                mp = min(max_mp, mp + mp_por_golpe);

                if (instance_exists(oNetwork)) {
                    oNetwork.enviar_proyectil(_spawn_x, _spawn_y, (image_xscale >= 0) ? 1 : -1, 12, _dmg + atk, player_index, character_id, false);
                }
            }
        } else {
            if (image_index >= image_number * 0.3 && !hitbox_creada) {
                hitbox_creada = true;
                

	            // [FIX CRÍTICO] Asignar el sprite del efecto según el personaje
	            var _spr_efecto = -1;
	            if (character_id == PERSONAJE.RALSEI) _spr_efecto = sprAttackEffectRalsei;
	            else if (character_id == PERSONAJE.NOELLE) _spr_efecto = sprAttackEffectRalsei; // Reutiliza el de Ralsei
	            else if (character_id == PERSONAJE.KRIS) _spr_efecto = sprAttackEffectKris;
	            else if (character_id == PERSONAJE.SUSIE) _spr_efecto = sprAttackEffectSusie;
	            else if (character_id == PERSONAJE.FLOWERY) _spr_efecto = sprAttackEffectFlowery;

	            if (_spr_efecto != -1) {
	                var _efecto = instance_create_layer(x + (image_xscale * 35), y, "Instances", oAttackEffect);
	                if (instance_exists(_efecto)) {
	                    _efecto.sprite_index = _spr_efecto;
	                    _efecto.image_xscale = image_xscale; // Para que mire en la dirección correcta
	                    _efecto.sigue_rival  = false;
	                }
	            }


                var _hitbox = instance_create_depth(x, y, depth - 1, oHitbox);
                if (instance_exists(_hitbox)) {
                    _hitbox.sprite_index = sprite_index;
                    _hitbox.mask_index   = sprite_index;
                    _hitbox.image_index  = image_index;
                    _hitbox.image_xscale = image_xscale;
                    _hitbox.image_yscale = image_yscale;
                    _hitbox.x = x;
                    _hitbox.y = y;
                    _hitbox.owner_slot = player_index;
                    _hitbox.owner_inst = id;
                    _hitbox.damage = datos_personaje.dano_melee + atk;
                }

                var _rival_impactado = collision_rectangle(_hitbox.bbox_left, _hitbox.bbox_top, _hitbox.bbox_right, _hitbox.bbox_bottom, oRival, false, true);
                var _shield_hit      = collision_rectangle(_hitbox.bbox_left, _hitbox.bbox_top, _hitbox.bbox_right, _hitbox.bbox_bottom, oShield, false, true);

                if (instance_exists(_rival_impactado)) {
                    var _target_slot = _rival_impactado.player_index;
                    var _hit_dir = (_rival_impactado.x >= x) ? 1 : -1;

                    _rival_impactado.recibir_dano(datos_personaje.dano_melee + atk, _hit_dir, datos_personaje.empuje_melee);

                    if (instance_exists(oNetwork)) {
                        if (oNetwork.server_socket >= 0) oNetwork.enviar_ataque(player_index, character_id, combo_step, _target_slot, _hit_dir);
                        else if (oNetwork.socket >= 0) oNetwork.enviar_ataque(player_index, character_id, combo_step, _target_slot, _hit_dir);
                    }
                    mp = min(max_mp, mp + mp_por_golpe);
                }

                if (instance_exists(_shield_hit) && _shield_hit.owner_slot != player_index) {
                    var _dmg_shield = datos_personaje.dano_melee + atk;
                    if (instance_exists(oNetwork)) {
                        if (oNetwork.server_socket >= 0) { _shield_hit.hp -= _dmg_shield; _shield_hit.flash_timer = 12; if (_shield_hit.hp <= 0) { oNetwork.enviar_destruir_escudo(_shield_hit.x, _shield_hit.y); instance_destroy(_shield_hit); } }
                        else if (oNetwork.socket >= 0) { oNetwork.enviar_hit_shield(_shield_hit.x, _shield_hit.y, _dmg_shield); }
                    } else { _shield_hit.hp -= _dmg_shield; _shield_hit.flash_timer = 12; if (_shield_hit.hp <= 0) instance_destroy(_shield_hit); }
                }

                instance_destroy(_hitbox);
            }
        }

        var _ataque_termino = (image_number > 0 && image_index >= image_number - 1)
                           || (image_number <= 0)
                           || (cooldown_ataque <= 0 && image_index > 30);

        if (_ataque_termino) {
            state = ESTADO.NORMAL;
            hitbox_creada = false;
            puedo_atacar = true;
            combo_step++;
            if (combo_step >= array_length(datos_personaje.sprites_attack)) combo_step = 0;
        }
        break;

    // ESTADO HABILIDAD
    case ESTADO.HABILIDAD:
        // JARONA
        if (habilidad_es_magica && datos_personaje.habilidades[habilidad_actual].tipo == HABILIDAD_MAGICA.JARONA) {
            var _hab_actual = datos_personaje.habilidades[habilidad_actual];
            sprite_index = _hab_actual.sprite_pray;
            mask_index = _hab_actual.sprite_pray;
            grav = 0;
            v_speed = 0;

            var _step_x = flowery_rush_dir * _hab_actual.jarona_velocidad;
            if (!place_meeting(x + _step_x, y, oFloor)) {
                x += _step_x;
            } else {
                flowery_rush_dir *= -1;
                image_xscale = flowery_rush_dir;
                while (!place_meeting(x + sign(_step_x), y, oFloor) && place_meeting(x + sign(_step_x) * 2, y, oFloor)) {
                    x += sign(_step_x);
                }
                if (audio_exists(sfxThrow)) audio_play_sound(sfxThrow, 10, false);
                state = ESTADO.NORMAL;
                puedo_atacar = true;
                grav = 0.4;
                habilidad_v_activa = false;
                sprite_index = datos_personaje.sprite_idle;
                mask_index = datos_personaje.sprite_idle;
                image_index = 0; image_speed = 1;
                h_speed = 0;
                break;
            }

            var _rival_hit = instance_place(x, y, oRival);
            if (instance_exists(_rival_hit)) {
                var _dmg = _hab_actual.dano + atk;
                var _dir = flowery_rush_dir;

                _rival_hit.recibir_dano(_dmg, _dir, 0);

                _rival_hit.h_speed_push = _dir * _hab_actual.jarona_empuje_x;
                _rival_hit.v_speed      = _hab_actual.jarona_empuje_y;
                _rival_hit.paralizado_timer = 0;
                _rival_hit.damage_sprite_timer = 0;
                _rival_hit.x_prev = _rival_hit.x;
                _rival_hit.y_prev = _rival_hit.y;

                if (instance_exists(oNetwork)) {
                    if (oNetwork.server_socket >= 0) {
                        oNetwork.enviar_dano_directo(_rival_hit.player_index, _dmg, _dir, _hab_actual.jarona_empuje_x);
                    } else {
                        oNetwork.enviar_dano_directo(_rival_hit.player_index, _dmg, _dir, _hab_actual.jarona_empuje_x);
                    }
                }

                state = ESTADO.NORMAL;
                puedo_atacar = true;
                grav = 0.4;
                habilidad_v_activa = false;
                sprite_index = datos_personaje.sprite_idle;
                mask_index = datos_personaje.sprite_idle;
                image_index = 0; image_speed = 1;
                h_speed = 0;
                break;
            }
            if ((flowery_rush_dir > 0 && x >= flowery_rush_pos_final) || (flowery_rush_dir < 0 && x <= flowery_rush_pos_final)) {
                state = ESTADO.NORMAL;
                puedo_atacar = true;
                grav = 0.4;
                habilidad_v_activa = false;
                sprite_index = datos_personaje.sprite_idle;
                mask_index = datos_personaje.sprite_idle;
                image_index = 0; image_speed = 1;
                h_speed = 0;
            }
            break;
        }

        // FLOWERY RUSH
        if (!habilidad_es_magica && datos_personaje.habilidad_tipo == HABILIDAD.FLOWERY_RUSH) {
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
            }
            else if (flowery_fase == 1) {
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
                    state = ESTADO.NORMAL;
                    puedo_atacar = true;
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
                    state = ESTADO.NORMAL;
                    puedo_atacar = true;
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

        // DEFENDER
        if (!habilidad_es_magica && escudo_activo) {
            h_speed = 0; v_speed = 0;
            sprite_index = datos_personaje.habilidad_sprite;
            mask_index = datos_personaje.habilidad_sprite;
            if (image_index >= datos_personaje.escudo_frame) {
                image_index = datos_personaje.escudo_frame;
                image_speed = 0;
            }
            var _salir_voluntario = keyboard_check(global.key_right) || keyboard_check(vk_right)
                                  || keyboard_check(global.key_left)  || keyboard_check(vk_left)
                                  || keyboard_check_pressed(global.key_jump) || keyboard_check_pressed(vk_space) || keyboard_check_pressed(ord("Z"))
                                  || keyboard_check_pressed(global.key_attack) || keyboard_check_pressed(ord("X")) || keyboard_check_pressed(ord("J"))
                                  || keyboard_check_pressed(global.key_dash) || keyboard_check_pressed(vk_shift) || keyboard_check_pressed(ord("C"));
            if (_gp_ok) {
                _salir_voluntario = _salir_voluntario
                    || gamepad_button_check(_gp, global.pad_right) || gamepad_button_check(_gp, global.pad_left)
                    || gamepad_button_check_pressed(_gp, global.pad_jump)
                    || gamepad_button_check_pressed(_gp, global.pad_attack)
                    || gamepad_button_check_pressed(_gp, global.pad_dash);
            }
            if (escudo_roto) { _salir_voluntario = true; }
            if (_salir_voluntario) {
                state = ESTADO.NORMAL;
                puedo_atacar = true;
                escudo_activo = false;
                habilidad_v_activa = false;
                sprite_index = datos_personaje.sprite_idle;
                mask_index = datos_personaje.sprite_idle;
                image_index = 0;
                image_speed = 1;
            }
            break;
        }

        if (place_meeting(x, y + 1, oFloor) || place_meeting(x, y + 1, oTvPlatform)) h_speed = lerp(h_speed, 0, 0.2);

        // PUSHBACK
        if (!habilidad_es_magica && datos_personaje.habilidad_tipo == HABILIDAD.PUSHBACK) {
            h_speed = 0; v_speed = 0; pushback_timer++;
            if (instance_exists(pushback_target)) {
                pushback_target.x = x + (image_xscale * 24);
                pushback_target.y = y;
                pushback_target.h_speed = 0;
                pushback_target.v_speed = 0;
                pushback_target.paralizado_timer = 9999;
            }
            if (pushback_fase == 1) {
                depth = -100;
                if (sprite_exists(datos_personaje.habilidad_anim)) {
                    sprite_index = datos_personaje.habilidad_anim;
                }
                if (pushback_timer >= 20) {
                    pushback_fase = 2;
                    if (variable_struct_exists(datos_personaje, "habilidad_sprite_throw") && sprite_exists(datos_personaje.habilidad_sprite_throw)) {
                        sprite_index = datos_personaje.habilidad_sprite_throw;
                        image_index = 0;
                    }
                    if (instance_exists(pushback_target)) {
                        var _dir_lanzar = sign(pushback_target.x - x);
                        if (_dir_lanzar != 0) image_xscale = _dir_lanzar;
                    }
                    if (audio_exists(sfxThrow)) audio_play_sound(sfxThrow, 10, false);
                    if (instance_exists(pushback_target)) {
                        var _lanzar_dist = 80;
                        var _lanzar_dir = image_xscale;
                        pushback_target.x += _lanzar_dir * _lanzar_dist;
                        pushback_target.paralizado_timer = 60;
                        pushback_target.invuln_timer = 30;
                        pushback_target.h_speed_push = _lanzar_dir * 8;
                        if (instance_exists(oNetwork)) {
                            oNetwork.enviar_susie_lanzamiento(pushback_target.player_index, _lanzar_dir, _lanzar_dist);
                        }
                        pushback_target = noone;
                    }
                }
            }
            if (pushback_fase == 2 && pushback_timer >= 40) {
                state = ESTADO.NORMAL;
                puedo_atacar = true;
                depth = depth_normal;
                sprite_index = datos_personaje.sprite_idle;
                image_index = 0;
                habilidad_v_activa = false;
                image_speed = 1;
                cooldown_habilidad = datos_personaje.habilidad_cooldown;
                pushback_fase = 0;
                pushback_timer = 0;
                if (instance_exists(oNetwork)) oNetwork.enviar_susie_fin(player_index);
            }
        }
        else if (!habilidad_es_magica) {
            if (!habilidad_ya_spawneada && image_index >= habilidad_frame_spawn) {
                var _spawn_x = x + (image_xscale * 30); var _spawn_y = y;
                var _hay_suelo = place_meeting(_spawn_x, _spawn_y + 32, oFloor);
                if (_hay_suelo) {
                    habilidad_ya_spawneada = true;
                    var _hab_tipo = datos_personaje.habilidad_tipo;
                    if (_hab_tipo == HABILIDAD.ESCUDO) {
                        var _shield = instance_create_layer(_spawn_x, _spawn_y, "Instances", oShield);
                        if (instance_exists(_shield)) {
                            _shield.owner_slot = player_index; _shield.owner_inst = id; _shield.dir_x = (image_xscale >= 0) ? 1 : -1; _shield.image_xscale = (image_xscale >= 0) ? 1 : -1;
                            _shield.max_hp = datos_personaje.habilidad_hp; _shield.hp = datos_personaje.habilidad_hp;
                        }
                        if (instance_exists(oNetwork)) { oNetwork.enviar_habilidad(player_index, character_id, _spawn_x, _spawn_y, (image_xscale >= 0) ? 1 : -1, false); }
                        cooldown_habilidad = datos_personaje.habilidad_cooldown;
                    }
                } else { state = ESTADO.NORMAL; puedo_atacar = true; hitbox_creada = false; habilidad_ya_spawneada = false; habilidad_v_activa = false; image_speed = 1; }
            }
            if (image_index >= image_number - 1) { state = ESTADO.NORMAL; puedo_atacar = true; hitbox_creada = false; habilidad_ya_spawneada = false; habilidad_v_activa = false; image_speed = 1; }
        }
        // MAGIAS
        else {
            var _hab_actual = datos_personaje.habilidades[habilidad_actual];

            // ICE SHOCK
            if (_hab_actual.tipo == HABILIDAD_MAGICA.ICE_SHOCK) {
                if (!hab_efecto_ya_aplicado && image_index >= hab_frame_efecto) {
                    hab_efecto_ya_aplicado = true;
                    var _face = (image_xscale >= 0) ? 1 : -1;
                    var _spawn_x = x + (_face * 24);
                    var _spawn_y = y - 10;
                    var _dmg = _hab_actual.dano + atk;
                    var _proj = instance_create_layer(_spawn_x, _spawn_y, "Instances", oIceShock);
                    if (instance_exists(_proj)) {
                        _proj.dir          = _face;
                        _proj.image_xscale = _face;
                        _proj.owner_slot   = player_index;
                        _proj.owner_inst   = id;
                        _proj.damage       = _dmg;
                        _proj.paralisis    = _hab_actual.duracion_paralisis;
                    }
                    mp = min(max_mp, mp + mp_por_golpe);
                    if (instance_exists(oNetwork)) {
                        oNetwork.enviar_proyectil(_spawn_x, _spawn_y, _face, 12, _dmg, player_index, character_id, true);
                    }
                }
                if (image_index >= sprite_get_number(sprite_index) - 1) {
                    state = ESTADO.NORMAL;
                    puedo_atacar = true;
                    habilidad_actual       = -1;
                    hab_efecto_ya_aplicado = false;
                    hab_en_fase_cast       = false;
                    hab_sprite_pray        = -1;
                    hab_sprite_cast        = -1;
                    image_index            = 0;
                }
            }

            // FIRE SHOCK
            if (_hab_actual.tipo == HABILIDAD_MAGICA.FIRE_SHOCK) {
                if (!hab_efecto_ya_aplicado && image_index >= hab_frame_efecto) {
                    hab_efecto_ya_aplicado = true;
                    var _face = (image_xscale >= 0) ? 1 : -1;
                    var _spawn_x = x + (_face * 24);
                    var _spawn_y = y - 10;
                    var _proj = instance_create_layer(_spawn_x, _spawn_y, "Instances", oFireShockProjectile);
                    if (instance_exists(_proj)) {
                        _proj.dir = _face;
                        _proj.image_xscale = _face;
                        _proj.owner_slot = player_index;
                        _proj.owner_inst = id;
                        _proj.damage = _hab_actual.dano + atk;
                        _proj.fire_dano_quemadura     = _hab_actual.fire_dano_quemadura;
                        _proj.fire_duracion_quemadura = _hab_actual.fire_duracion_quemadura;
                        _proj.fire_frecuencia_tick    = _hab_actual.fire_frecuencia_tick;
                        _proj.fire_spr_texto          = _hab_actual.fire_spr_texto;
                        _proj.fire_spr_explosion      = _hab_actual.fire_spr_explosion;
                        _proj.fire_spr_flama          = _hab_actual.fire_spr_flama;
                        _proj.fire_spr_flama_shock    = _hab_actual.fire_spr_flama_shock;
                    }
                    mp = min(max_mp, mp + mp_por_golpe);
                    if (instance_exists(oNetwork)) {
                        oNetwork.enviar_proyectil(_spawn_x, _spawn_y, _face, 10, _hab_actual.dano + atk, player_index, character_id, true);
                    }
                }
                if (image_index >= sprite_get_number(sprite_index) - 1) {
                    state = ESTADO.NORMAL;
                    puedo_atacar = true;
                    habilidad_actual       = -1;
                    hab_efecto_ya_aplicado = false;
                    hab_en_fase_cast       = false;
                    hab_sprite_pray        = -1;
                    hab_sprite_cast        = -1;
                    image_index            = 0;
                }
            }

            // FLOWER BLOOM
            if (_hab_actual.tipo == HABILIDAD_MAGICA.FLOWER_BLOOM) {
                fb_timer++;
                if (fb_fase == 0) {
                    h_speed = 0; v_speed = 0; grav = 0;
                    if (sprite_exists(_hab_actual.sprite_pray)) sprite_index = _hab_actual.sprite_pray;
                    image_index = 0; image_speed = 1;
                    if (fb_timer >= 20) {
                        fb_fase = 1;
                        fb_timer = 0;
                        var _face = (image_xscale >= 0) ? 1 : -1;
                        fb_hitbox = instance_create_layer(x, y - 20, "Instances", oFlowerBloomHitbox);
                        if (instance_exists(fb_hitbox)) {
                            fb_hitbox.owner_slot      = player_index;
                            fb_hitbox.owner_inst      = id;
                            fb_hitbox.owner_es_player = true;
                            fb_hitbox.damage          = _hab_actual.dano_tick;
                            fb_hitbox.direction_dir   = _face;
                            fb_hitbox.frecuencia_tick = _hab_actual.frecuencia_tick;
                            fb_hitbox.paralisis_duracion = _hab_actual.duracion_paralisis;
                            fb_hitbox.duracion        = _hab_actual.duracion_oleadas * _hab_actual.frecuencia_tick;
                            fb_hitbox.oleadas_totales = _hab_actual.duracion_oleadas;
                            if (instance_exists(oNetwork)) {
                                oNetwork.enviar_habilidad(player_index, character_id, x, y, _face, true);
                            }
                        }
                        if (is_array(_hab_actual.sfx) && array_length(_hab_actual.sfx) > 0) {
                            if (audio_exists(_hab_actual.sfx[0])) audio_play_sound(_hab_actual.sfx[0], 10, false);
                        }
                    }
                }
                else if (fb_fase == 1) {
                    h_speed = 0; v_speed = 0; grav = 0;
                    if (sprite_exists(_hab_actual.sprite_pray)) sprite_index = _hab_actual.sprite_pray;
                    if (fb_timer >= (_hab_actual.duracion_oleadas * _hab_actual.frecuencia_tick)) {
                        state = ESTADO.NORMAL;
                        puedo_atacar = true;
                        habilidad_actual = -1;
                        hab_efecto_ya_aplicado = false;
                        hab_en_fase_cast = false;
                        hab_sprite_pray = -1;
                        hab_sprite_cast = -1;
                        image_index = 0; fb_fase = 0; fb_timer = 0;
                        grav = 0.4; habilidad_v_activa = false;
                        sprite_index = datos_personaje.sprite_idle;
                        mask_index = datos_personaje.sprite_idle;
                        if (instance_exists(fb_hitbox)) instance_destroy(fb_hitbox);
                        fb_hitbox = noone;
                    }
                }
            }

            // HEAL PRAYER / OK HEAL
            if (_hab_actual.tipo == HABILIDAD_MAGICA.HEAL_PRAYER || _hab_actual.tipo == HABILIDAD_MAGICA.OK_HEAL) {
                if (!hab_en_fase_cast) { if (image_index >= sprite_get_number(sprite_index) - 1) { hab_en_fase_cast = true; image_index = 0; if (sprite_exists(hab_sprite_cast)) sprite_index = hab_sprite_cast; } }
                if (!hab_efecto_ya_aplicado && hab_en_fase_cast && image_index >= sprite_get_number(sprite_index) - 1) {
                    hab_efecto_ya_aplicado = true;
                    var _curado_real = min(_hab_actual.curacion_hp, max_hp - hp); hp = min(max_hp, hp + _hab_actual.curacion_hp);
                    for (var i = 0; i < 8; i++) { var _p = instance_create_layer(x + random_range(-10, 10), y + random_range(-5, 15), "Instances", oHealParticle); if (instance_exists(_p)) _p.image_index = irandom(7); }
                    if (_curado_real > 0) { var _num = instance_create_layer(x + 20, y - 30, "Instances", oHealNumber); if (instance_exists(_num)) _num.valor = _curado_real; }
                    if (instance_exists(oNetwork)) { oNetwork.enviar_habilidad_magica(player_index, _hab_actual.tipo, x, y, hp, mp, 0, _curado_real); }
                }
                if (hab_en_fase_cast) { if (image_index >= sprite_get_number(sprite_index) - 1) { state = ESTADO.NORMAL; puedo_atacar = true; habilidad_actual = -1; hab_efecto_ya_aplicado = false; hab_en_fase_cast = false; hab_sprite_pray = -1; hab_sprite_cast = -1; image_index = 0; habilidad_v_activa = false; } }
            }

            // X-SLASH
            if (_hab_actual.tipo == HABILIDAD_MAGICA.X_SLASH) {
                if (image_index >= sprite_get_number(sprite_index) - 1 && !hab_efecto_ya_aplicado) {
                    hab_efecto_ya_aplicado = true;
                    var _face = (image_xscale >= 0) ? 1 : -1; var _spr_w = sprite_get_width(sprite_index); var _spr_h = sprite_get_height(sprite_index);
                    var _hit_x1 = (_face == 1) ? x : x - _spr_w; var _hit_x2 = (_face == 1) ? x + _spr_w : x; var _hit_y1 = y - _spr_h / 2; var _hit_y2 = y + _spr_h / 2;
                    var _impacto = false; var _hit_x_final = x; var _hit_y_final = y;
                    var _shield_hit = collision_rectangle(_hit_x1, _hit_y1, _hit_x2, _hit_y2, oShield, false, true);
                    if (instance_exists(_shield_hit) && _shield_hit.owner_slot != player_index) {
                        _impacto = true; _hit_x_final = _shield_hit.x; _hit_y_final = _shield_hit.y;
                        var _dmg_shield = _hab_actual.dano + atk;
                        if (instance_exists(oNetwork)) { if (oNetwork.server_socket >= 0) { _shield_hit.hp -= _dmg_shield; _shield_hit.flash_timer = 12; if (_shield_hit.hp <= 0) { oNetwork.enviar_destruir_escudo(_shield_hit.x, _shield_hit.y); instance_destroy(_shield_hit); } } else if (oNetwork.socket >= 0) { oNetwork.enviar_hit_shield(_shield_hit.x, _shield_hit.y, _dmg_shield); } }
                    }
                    if (!_impacto) {
                        var _rival_hit = collision_rectangle(_hit_x1, _hit_y1, _hit_x2, _hit_y2, oRival, false, true);
                        if (instance_exists(_rival_hit)) {
                            _impacto = true; _hit_x_final = _rival_hit.x; _hit_y_final = _rival_hit.y; var _hit_dir = (_rival_hit.x >= x) ? 1 : -1; var _dmg_xslash = _hab_actual.dano + atk;
                            _rival_hit.recibir_dano(_dmg_xslash, _hit_dir, 10); _rival_hit.paralizado_timer = _hab_actual.duracion_paralisis; mp = min(max_mp, mp + mp_por_golpe);
                            if (instance_exists(oNetwork) && oNetwork.server_socket >= 0) { oNetwork.enviar_paralisis(_rival_hit.player_index, _hab_actual.duracion_paralisis); }
                        }
                    }
                    if (_impacto) {
                        var _efecto_izq = instance_create_layer(_hit_x_final + (image_xscale * 20), _hit_y_final, "Instances", oXSlashHit); if (instance_exists(_efecto_izq)) { _efecto_izq.image_index = 0; _efecto_izq.image_xscale = (image_xscale >= 0) ? 1 : -1; }
                        var _efecto_der = instance_create_layer(_hit_x_final + (image_xscale * 20), _hit_y_final, "Instances", oXSlashHit); if (instance_exists(_efecto_der)) { _efecto_der.image_index = 1; _efecto_der.image_xscale = (image_xscale >= 0) ? 1 : -1; }
                        if (is_array(_hab_actual.sfx) && array_length(_hab_actual.sfx) > 1) { if (audio_exists(_hab_actual.sfx[1])) audio_play_sound(_hab_actual.sfx[1], 10, false); }
                        if (instance_exists(oNetwork)) { oNetwork.enviar_habilidad_magica(player_index, _hab_actual.tipo, _hit_x_final, _hit_y_final, hp, mp, 3, (image_xscale >= 0) ? 1 : 0); }
                    }
                }
                if (image_index >= sprite_get_number(sprite_index) - 1) { xslash_ciclos++; if (xslash_ciclos >= 2) { state = ESTADO.NORMAL; puedo_atacar = true; habilidad_actual = -1; hab_efecto_ya_aplicado = false; hab_en_fase_cast = false; hab_sprite_pray = -1; hab_sprite_cast = -1; image_index = 0; xslash_ciclos = 0; habilidad_v_activa = false; } else image_index = 0; }
            }

            // PIRUETTE
            if (_hab_actual.tipo == HABILIDAD_MAGICA.PIRUETTE) {
                if (!hab_efecto_ya_aplicado && image_index >= hab_frame_efecto) {
                    hab_efecto_ya_aplicado = true;
                    var _soy_host = false; var _hay_red = false;
                    if (instance_exists(oNetwork)) { if (oNetwork.server_socket >= 0) _soy_host = true; if (oNetwork.server_socket >= 0 || oNetwork.socket >= 0) _hay_red = true; }
                    if (!_hay_red) { var _efecto_local = irandom(8); aplicar_piruette(player_index, _efecto_local); }
                    else if (_soy_host) { var _efecto_host = irandom(8); aplicar_piruette(player_index, _efecto_host); oNetwork.enviar_piruette(player_index, _efecto_host); }
                    else { oNetwork.enviar_piruette_solicitud(player_index); }
                }
                if (image_index >= sprite_get_number(sprite_index) - 1) { state = ESTADO.NORMAL; puedo_atacar = true; habilidad_actual = -1; hab_efecto_ya_aplicado = false; hab_en_fase_cast = false; hab_sprite_pray = -1; hab_sprite_cast = -1; image_index = 0; habilidad_v_activa = false; }
            }

            // RUDE BUSTER
            if (_hab_actual.tipo == HABILIDAD_MAGICA.RUDE_BUSTER) {
                if (!hab_efecto_ya_aplicado && image_index >= hab_frame_efecto) {
                    hab_efecto_ya_aplicado = true;
                    var _face = (image_xscale >= 0) ? 1 : -1; var _spawn_x = x + (_face * 24); var _spawn_y = y; var _dmg = _hab_actual.dano + atk;
                    var _proj = instance_create_layer(_spawn_x, _spawn_y, "Instances", oRudeBuster);
                    if (instance_exists(_proj)) { _proj.sprite_index = sprRudeBuster_Wave; _proj.dir = _face; _proj.image_xscale = _face; _proj.owner_slot = player_index; _proj.owner_inst = id; _proj.damage = _dmg; _proj.paralisis = _hab_actual.duracion_paralisis; }
                    mp = min(max_mp, mp + mp_por_golpe);
                    if (instance_exists(oNetwork)) {
                        oNetwork.enviar_proyectil(_spawn_x, _spawn_y, _face, 8, _dmg, player_index, character_id, true);
                        oNetwork.enviar_habilidad_magica(player_index, _hab_actual.tipo, x, y, hp, mp, 1, 0);
                    }
                }
                if (image_index >= sprite_get_number(sprite_index) - 1) { state = ESTADO.NORMAL; puedo_atacar = true; habilidad_actual = -1; hab_efecto_ya_aplicado = false; hab_en_fase_cast = false; hab_sprite_pray = -1; hab_sprite_cast = -1; image_index = 0; habilidad_v_activa = false; }
            }

            // CHARGE BUSTER
            if (_hab_actual.tipo == HABILIDAD_MAGICA.CHARGE_BUSTER) {
                if (!hab_efecto_ya_aplicado && image_index >= hab_frame_efecto) { hab_efecto_ya_aplicado = true; image_xscale = charge_dir; h_speed = charge_dir * 14; v_speed = 0; }
                if (image_index >= sprite_get_number(sprite_index) - 1) {
                    if (!charge_hit) {
                        var _face = charge_dir; var _hit_x1 = (_face == 1) ? x : x - 48; var _hit_x2 = (_face == 1) ? x + 48 : x; var _hit_y1 = y - 40; var _hit_y2 = y + 20;
                        var _rival_hit = collision_rectangle(_hit_x1, _hit_y1, _hit_x2, _hit_y2, oRival, false, true);
                        if (instance_exists(_rival_hit)) {
                            var _dmg = _hab_actual.dano + atk;
                            if (instance_exists(oNetwork)) { if (oNetwork.server_socket >= 0) { _rival_hit.recibir_dano(_dmg, _face, 14); oNetwork.enviar_dano_directo(_rival_hit.player_index, _dmg, _face, 14); oNetwork.enviar_paralisis(_rival_hit.player_index, _hab_actual.duracion_paralisis); } else { oNetwork.enviar_dano_directo(_rival_hit.player_index, _dmg, _face, 14); oNetwork.enviar_paralisis(_rival_hit.player_index, _hab_actual.duracion_paralisis); } } else { _rival_hit.recibir_dano(_dmg, _face, 14); }
                            charge_hit = true;
                        }
                        var _shield_hit = collision_rectangle(_hit_x1, _hit_y1, _hit_x2, _hit_y2, oShield, false, true);
                        if (instance_exists(_shield_hit) && _shield_hit.owner_slot != player_index) {
                            var _dmg_shield = _hab_actual.dano + atk;
                            if (instance_exists(oNetwork)) { if (oNetwork.server_socket >= 0) { _shield_hit.hp -= _dmg_shield; _shield_hit.flash_timer = 12; if (_shield_hit.hp <= 0) { oNetwork.enviar_destruir_escudo(_shield_hit.x, _shield_hit.y); instance_destroy(_shield_hit); } } else if (oNetwork.socket >= 0) { oNetwork.enviar_hit_shield(_shield_hit.x, _shield_hit.y, _dmg_shield); } } else { _shield_hit.hp -= _dmg_shield; _shield_hit.flash_timer = 12; if (_shield_hit.hp <= 0) instance_destroy(_shield_hit); }
                        }
                    }
                    state = ESTADO.NORMAL; puedo_atacar = true; h_speed = 0; habilidad_actual = -1; hab_efecto_ya_aplicado = false; hab_en_fase_cast = false; hab_sprite_pray = -1; hab_sprite_cast = -1; image_index = 0; habilidad_v_activa = false;
                }
            }
        }
        break;
}

// 8. JUMP RELEASE + PLATAFORMAS
if (_key_jump_release && v_speed < 0){
    with (oTvPlatform) {
        if (place_meeting(other.x, other.y + 1, id) || position_meeting(other.x, other.y + 1, id)) {
            other.y += (y - y_anterior);
            if (y < y_anterior) {
                other.y = bbox_top - (other.bbox_bottom - other.y);
                other.v_speed = 0;
            }
        }
    }
    v_speed *= 0.45;
}

if (state != ESTADO.OMEGA_POWERUP && state != ESTADO.OMEGA_JARONA && state != ESTADO.OMEGA_DEFLECT && fb_fase == 0) { v_speed += grav; }

// 9. COLISIONES
if (place_meeting(x + h_speed, y, oFloor) || place_meeting(x + h_speed, y, oTvPlatform)) {
    while (!place_meeting(x + sign(h_speed), y, oFloor) && !place_meeting(x + sign(h_speed), y, oTvPlatform)) x += sign(h_speed);
    h_speed = 0;
} else x += h_speed;

if (place_meeting(x, y + v_speed, oFloor) || place_meeting(x, y + v_speed, oTvPlatform)) {
    while (!place_meeting(x, y + sign(v_speed), oFloor) && !place_meeting(x, y + sign(v_speed), oTvPlatform)) y += sign(v_speed);
    v_speed = 0;
} else y += v_speed;

if (abs(h_speed_push) > 0.1) {
    if (!place_meeting(x + h_speed_push, y, oFloor) && !place_meeting(x + h_speed_push, y, oTvPlatform)) {
        x += h_speed_push;
    } else {
        while (!place_meeting(x + sign(h_speed_push), y, oFloor) && !place_meeting(x + sign(h_speed_push), y, oTvPlatform)) x += sign(h_speed_push);
        h_speed_push = 0;
    }
    h_speed_push = lerp(h_speed_push, 0, 0.25);
} else h_speed_push = 0;

if (flash_timer > 0) flash_timer--;
if (invuln_timer > 0 && state != ESTADO.OMEGA_POWERUP && state != ESTADO.OMEGA_JARONA && state != ESTADO.OMEGA_DEFLECT) { visible = ((invuln_timer div 4) mod 2 == 0); } else if (state != ESTADO.OMEGA_JARONA) { visible = true; }

// 10. ESCUDO EMPUJA ENEMIGOS
if (state == ESTADO.HABILIDAD && escudo_activo) {
    with (oRival) {
        if (place_meeting(other.x, other.y, id)) {
            var _dir = sign(other.x - other.x);
            if (_dir == 0) _dir = 1;
            while (place_meeting(other.x, other.y, id)) {
                other.x += _dir * 1;
            }
        }
    }
}

// 11. RED: SINCRONIZAR ESTADO VISUAL
if (instance_exists(oNetwork)) {
    if (!variable_instance_exists(id, "last_sent_spr")) { last_sent_spr = -1; last_sent_idx = -1; last_sent_xs = 0; }
    if (sprite_index != last_sent_spr || image_index != last_sent_idx || sign(image_xscale) != last_sent_xs) {
        last_sent_spr = sprite_index;
        last_sent_idx = image_index;
        last_sent_xs  = sign(image_xscale);
        oNetwork.enviar_sprite(player_index, sprite_index, image_index, sign(image_xscale));
    }
}

// 12. ESTADO AÉREO (RED)
var _nuevo_estado_aereo =  0;
if (!place_meeting(x, y + 1, oFloor) && !place_meeting(x, y + 1, oTvPlatform) && state == ESTADO.NORMAL) {
    if (v_speed < 0) _nuevo_estado_aereo = 1;
    else _nuevo_estado_aereo = 2;
}
if (_nuevo_estado_aereo != aereo_estado_anterior) {
    aereo_estado_anterior = _nuevo_estado_aereo;
    if (instance_exists(oNetwork)) oNetwork.enviar_aereo(player_index, _nuevo_estado_aereo);
}

// 13. SAFETY NET
var _es_estado_v = false;

if (state == ESTADO.HABILIDAD && !habilidad_es_magica) {
    var _hab_t = variable_struct_exists(datos_personaje, "habilidad_tipo") ? datos_personaje.habilidad_tipo : HABILIDAD.NINGUNA;
    if (_hab_t == HABILIDAD.DEFENDER) {
        if (escudo_activo && !escudo_roto) _es_estado_v = true;
    }
    else if (_hab_t == HABILIDAD.PUSHBACK) {
        if (pushback_fase >= 1 && pushback_fase <= 2) _es_estado_v = true;
    }
    else if (_hab_t == HABILIDAD.FLOWERY_RUSH) {
        if (flowery_fase == 0 || flowery_fase == 1) _es_estado_v = true;
    }
    else if (_hab_t == HABILIDAD.ESCUDO) {
        if (!habilidad_ya_spawneada) _es_estado_v = true;
    }
}

if (state == ESTADO.HIDE && hide_timer > 0) {
    _es_estado_v = true;
}

if (!_es_estado_v && habilidad_v_activa) {
    habilidad_v_activa = false;
}

mask_index = datos_personaje.sprite_idle;