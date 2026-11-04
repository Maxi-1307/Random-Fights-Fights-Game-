// ==========================================
// oIntro - STEP
// ==========================================
timer++;

// BLOQUEO CONTINUO (sin tocar sprite) hasta la fase 3
if (fase < 3) {
    with (oPlayer) {
        state = ESTADO.HURT;
        h_speed = 0;
        v_speed = 0;
        grav = 0;
    }
    with (oRival) {
        state = ESTADO_RIVAL.NORMAL;
        h_speed = 0;
        v_speed = 0;
        grav = 0;
    }
}

switch (fase) {
    case 0: // FADE IN
        fade_alpha = lerp(fade_alpha, 0, 0.05);
        if (timer >= 30) { fase = 1; timer = 0; fade_alpha = 0; }
        break;
    case 1: // PAUSA 1 SEGUNDO
        if (timer >= 60) { fase = 2; timer = 0; }
        break;
    case 2: // CARTAS ENTRANDO
        for (var i = 0; i < cantidad; i++) {
            var _p = jugadores[i];
            _p.pos_x = lerp(_p.pos_x, _p.target_x, 0.1);
            _p.pos_y = lerp(_p.pos_y, _p.target_y, 0.1);
        }
        if (timer >= 120) { fase = 3; timer = 0; }
        break;
    case 3: // COUNTDOWN (3,2,1) Y POSE
        if (timer == 1) {
            // SFX y POSE (ya lo tienes)
            if (!sfx_reproducido) {
                sfx_reproducido = true;
                for (var i = 0; i < cantidad; i++) {
                    var _datos = jugadores[i].datos;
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
        
        // Mantener pose y congelar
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
        
        if (timer >= 180) { fase = 4; timer = 0; }
        break;
        
    case 4: // FIGHT! (Dura 30 frames extra para dibujar)
        // Mantener la pose congelada durante el FIGHT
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
        
        if (timer >= 30) { // <--- Esperamos 30 frames para que se vea el FIGHT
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