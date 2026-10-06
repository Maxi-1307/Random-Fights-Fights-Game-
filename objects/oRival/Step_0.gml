// =========================================================================
// oRival - Step
// =========================================================================

if (estado_muerte) {
    if (respawn_timer > 0) {
        respawn_timer--;
    } else {
        if (instance_exists(oNetwork) && oNetwork.server_socket >= 0) {
            oNetwork.respawnar_jugador(player_index, character_id);
        }
    }
    if (invuln_timer > 0) invuln_timer--;
    exit;
}

if (invuln_timer > 0) invuln_timer--;

if (paralizado_timer > 0) {
    paralizado_timer--;

    if (sprite_exists(datos_personaje.sprite_idle)) {
        sprite_index = datos_personaje.sprite_idle;
    }

    if (flash_timer > 0) flash_timer--;

    if (invuln_timer > 0) {
        visible = ((invuln_timer div 4) mod 2 == 0);
    } else {
        visible = true;
    }

    x_prev = x;
    y_prev = y;
    exit;
}

switch (state) {
    case ESTADO_RIVAL.NORMAL:
        var esta_moviendose = (x != x_prev || y != y_prev);

        if (esta_moviendose) {
            if (sprite_exists(datos_personaje.sprite_walk)) {
                sprite_index = datos_personaje.sprite_walk;
            }
        } else {
            if (sprite_exists(datos_personaje.sprite_idle)) {
                sprite_index = datos_personaje.sprite_idle;
            }
        }
        break;

    case ESTADO_RIVAL.ATACANDO:
        if (image_index >= image_number - 1) {
            state = ESTADO_RIVAL.NORMAL;
            hitbox_creada = false;
            ataque_por_red = false;
        }
        break;

    case ESTADO_RIVAL.REGENERANDO:
        state = ESTADO_RIVAL.NORMAL;
        break;

    case ESTADO_RIVAL.HABILIDAD:
        if (!hab_en_fase_cast) {
            if (image_index >= sprite_get_number(sprite_index) - 1) {
                hab_en_fase_cast = true;
                image_index = 0;

                if (sprite_exists(hab_sprite_cast)) {
                    sprite_index = hab_sprite_cast;
                }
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
}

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

x_prev = x;
y_prev = y;

if (invuln_timer > 0) {
    visible = ((invuln_timer div 4) mod 2 == 0);
} else {
    visible = true;
}