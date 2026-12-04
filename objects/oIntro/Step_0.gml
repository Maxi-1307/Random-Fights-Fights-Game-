// ==========================================
// oIntro - STEP
// ==========================================
timer++;

// Congelar jugadores hasta fase 5
if (fase < 5) {
    with (oPlayer) {
        state = ESTADO.HURT;
        h_speed = 0; v_speed = 0; grav = 0;
    }
    with (oRival) {
        state = ESTADO_RIVAL.NORMAL;
        h_speed = 0; v_speed = 0; grav = 0;
    }
}

switch (fase) {
    // ==========================================
    // FASE 0: FADE IN
    // ==========================================
    case 0:
        fade_alpha = lerp(fade_alpha, 0, 0.05);
        if (timer >= 30) { fase = 1; timer = 0; fade_alpha = 0; }
        break;

    // ==========================================
    // FASE 1: PAUSA
    // ==========================================
    case 1:
        if (timer >= 30) { fase = 2; timer = 0; carta_actual = 0; carta_timer = 0; }
        break;

    // ==========================================
    // FASE 2: CARTAS ENTRANDO (una por una)
    // ==========================================
    case 2:
        if (carta_actual < cantidad) {
            var _j = jugadores[carta_actual];
            carta_timer++;

            // Progreso de la entrada (0 → 1)
            var _t = min(1, carta_timer / CARTA_ENTRADA_DURACION);
            // Easing suave
            var _ease = _t * _t * (3 - 2 * _t);

            // Carta desliza desde su offset hasta su posición final
            var _offset = _j.carta_y_off * (1 - _ease);
            _j.carta_x = _j.carta_x;  // x fija
            _j.carta_y = CARTA_BASE_Y + _offset;
            _j.carta_alpha = _ease;

            // P#, nombre y sprite aparecen cuando la carta casi está
            if (_ease > 0.7) {
                var _sub = (_ease - 0.7) / 0.3;
                _j.p_alpha = _sub;
                _j.nombre_alpha = _sub;
                _j.spr_alpha = _sub;
            }

            // Cuando termina de entrar, siguiente carta
            if (carta_timer >= CARTA_ENTRADA_DURACION) {
                _j.carta_y = CARTA_BASE_Y;
                _j.carta_alpha = 1;
                _j.p_alpha = 1;
                _j.nombre_alpha = 1;
                _j.spr_alpha = 1;

                carta_actual++;
                carta_timer = 0;

                // Si era la última, pasar a fase 3
                if (carta_actual >= cantidad) {
                    fase = 3;
                    timer = 0;
                    carta_hold_timer = 0;
                }
            }
        }
        break;

    // ==========================================
    // FASE 3: CARTAS EN POSICIÓN FIJA (hold)
    // ==========================================
    case 3:
        carta_hold_timer++;
        if (carta_hold_timer >= CARTA_HOLD_DURACION) {
            fase = 4;
            timer = 0;
            carta_actual = 0;
            carta_timer = 0;
        }
        break;

    // ==========================================
    // FASE 4: CARTAS SALIENDO (una por una)
    // ==========================================
    case 4:
        if (carta_actual < cantidad) {
            var _j = jugadores[carta_actual];
            carta_timer++;

            var _t = min(1, carta_timer / CARTA_SALIDA_DURACION);
            var _ease = _t * _t * (3 - 2 * _t);

            // Sale por el lado CONTRARIO al que entró
            var _offset = _j.carta_y_off * _ease * -1;  // signo invertido
            _j.carta_y = CARTA_BASE_Y + _offset;
            _j.carta_alpha = 1 - _ease;
            _j.p_alpha = 1 - _ease;
            _j.nombre_alpha = 1 - _ease;
            _j.spr_alpha = 1 - _ease;

            if (carta_timer >= CARTA_SALIDA_DURACION) {
                _j.carta_alpha = 0;
                _j.p_alpha = 0;
                _j.nombre_alpha = 0;
                _j.spr_alpha = 0;

                carta_actual++;
                carta_timer = 0;

                if (carta_actual >= cantidad) {
                    fase = 5;
                    timer = 0;
                }
            }
        }
        break;

    // ==========================================
    // FASE 5: COUNTDOWN 3, 2, 1 + POSE + FIGHT
    // ==========================================
    case 5:
        // Pose al inicio del countdown
        if (timer == 1) {
            if (!sfx_reproducido) {
                sfx_reproducido = true;
                for (var _i = 0; _i < cantidad; _i++) {
                    var _datos = jugadores[_i].datos;
                    if (variable_struct_exists(_datos, "sfx_intro") && audio_exists(_datos.sfx_intro)) {
                        audio_play_sound(_datos.sfx_intro, 5, false);
                    }
                }
            }
            with (oPlayer) {
                if (datos_personaje.sprite_pose != -1) {
                    sprite_index = datos_personaje.sprite_pose;
                    image_index = 0;
                    image_speed = 1;
                }
            }
            with (oRival) {
                if (datos_personaje.sprite_pose != -1) {
                    sprite_index = datos_personaje.sprite_pose;
                    image_index = 0;
                    image_speed = 1;
                }
            }
        }

        // Mantener pose congelada
        with (oPlayer) {
            if (datos_personaje.sprite_pose != -1) {
                if (sprite_index != datos_personaje.sprite_pose) {
                    sprite_index = datos_personaje.sprite_pose;
                    image_index = 0;
                    image_speed = 1;
                }
                if (image_index >= sprite_get_number(sprite_index) - 1) image_speed = 0;
                else image_speed = 1;
            }
        }
        with (oRival) {
            if (datos_personaje.sprite_pose != -1) {
                if (sprite_index != datos_personaje.sprite_pose) {
                    sprite_index = datos_personaje.sprite_pose;
                    image_index = 0;
                    image_speed = 1;
                }
                if (image_index >= sprite_get_number(sprite_index) - 1) image_speed = 0;
                else image_speed = 1;
            }
        }

        if (timer >= 180) { fase = 6; timer = 0; }
        break;

    // ==========================================
    // FASE 6: FIGHT! (30 frames extra)
    // ==========================================
    case 6:
        with (oPlayer) {
            if (datos_personaje.sprite_pose != -1) {
                if (sprite_index != datos_personaje.sprite_pose) {
                    sprite_index = datos_personaje.sprite_pose;
                    image_index = 0;
                    image_speed = 1;
                }
                if (image_index >= sprite_get_number(sprite_index) - 1) image_speed = 0;
            }
        }
        with (oRival) {
            if (datos_personaje.sprite_pose != -1) {
                if (sprite_index != datos_personaje.sprite_pose) {
                    sprite_index = datos_personaje.sprite_pose;
                    image_index = 0;
                    image_speed = 1;
                }
                if (image_index >= sprite_get_number(sprite_index) - 1) image_speed = 0;
            }
        }

        if (timer >= 30) {
            with (oPlayer) {
                state = ESTADO.NORMAL;
                grav = 0.4;
                sprite_index = datos_personaje.sprite_idle;
                image_speed = 1;
            }
            with (oRival) {
                state = ESTADO_RIVAL.NORMAL;
                grav = 0.4;
                sprite_index = datos_personaje.sprite_idle;
                image_speed = 1;
            }
            instance_destroy();
        }
        break;
}