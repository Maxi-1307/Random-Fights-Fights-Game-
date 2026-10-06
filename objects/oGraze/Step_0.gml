// =========================================================================
// oGraze - Step
// =========================================================================
// 1. Seguir al dueño
if (instance_exists(owner_instance)) {
    x = owner_instance.x + 3;
    y = owner_instance.y - 15;
    image_xscale = owner_instance.image_xscale * 1.4;
    image_yscale = owner_instance.image_yscale * 1.4;
} else {
    instance_destroy();
    exit;
}

// 2. Si el dueño está muerto, no cuenta graze
if (owner_instance.estado_muerte) {
    flash_timer  = 0;
    ya_grazeando = false;
    exit;
}

// 3. Timers
if (flash_timer > 0)    flash_timer--;
if (graze_cooldown > 0) graze_cooldown--;

// 4. Si el dueño acaba de recibir daño, no contamos graze (fue golpe, no graze)
if (owner_instance.flash_timer > 0) {
    ya_grazeando = false;
    exit;
}

// 5. Calcular el rectángulo del sprite del graze (variables de INSTANCIA, no locales)
var _spr_w = sprite_get_width(sprGraze);
var _spr_h = sprite_get_height(sprGraze);
var _half_w = (_spr_w * abs(image_xscale)) / 2;
var _half_h = (_spr_h * abs(image_yscale)) / 2;

graze_gx1 = x - _half_w;
graze_gx2 = x + _half_w;
graze_gy1 = y - _half_h;
graze_gy2 = y + _half_h;

// 6. Detectar contacto con ataques enemigos
var _tocando_ataque = false;

// --- 6a. Proyectiles enemigos ---
with (oProjectile) {
    if (owner_slot != other.owner_slot) {
        var _p_spr_w = sprite_get_width(sprite_index) * abs(image_xscale);
        var _p_spr_h = sprite_get_height(sprite_index) * abs(image_yscale);
        var _p_x1 = x - _p_spr_w / 2;
        var _p_x2 = x + _p_spr_w / 2;
        var _p_y1 = y - _p_spr_h / 2;
        var _p_y2 = y + _p_spr_h / 2;

        if (_p_x1 < other.graze_gx2 && _p_x2 > other.graze_gx1
            && _p_y1 < other.graze_gy2 && _p_y2 > other.graze_gy1) {
            _tocando_ataque = true;
            break;
        }
    }
}

// --- 6b. Hitbox melee enemiga (oPlayer) ---
if (!_tocando_ataque) {
    with (oPlayer) {
        if (id != other.owner_instance
            && state == ESTADO.ATACANDO) {

            // Usar la bounding box del sprite actual del atacante
            var _bbox_left   = bbox_left;
            var _bbox_right  = bbox_right;
            var _bbox_top    = bbox_top;
            var _bbox_bottom = bbox_bottom;

            // Comprobar solapamiento con el rect del graze
            if (_bbox_left < other.graze_gx2 && _bbox_right > other.graze_gx1
                && _bbox_top < other.graze_gy2 && _bbox_bottom > other.graze_gy1) {
                _tocando_ataque = true;
                break;
            }
        }
    }
}

// --- 6c. Hitbox melee enemiga (oRival) ---
if (!_tocando_ataque) {
    with (oRival) {
        if (id != other.owner_instance
            && state == ESTADO_RIVAL.ATACANDO) {

            // Usar la bounding box del sprite actual del atacante
            var _bbox_left   = bbox_left;
            var _bbox_right  = bbox_right;
            var _bbox_top    = bbox_top;
            var _bbox_bottom = bbox_bottom;

            if (_bbox_left < other.graze_gx2 && _bbox_right > other.graze_gx1
                && _bbox_top < other.graze_gy2 && _bbox_bottom > other.graze_gy1) {
                _tocando_ataque = true;
                break;
            }
        }
    }
}

// Detectar QUIÉN está atacando
var _atacante_id = noone;

with (oPlayer) {
    if (id != other.owner_instance
        && state == ESTADO.ATACANDO
        && bbox_left < other.graze_gx2 && bbox_right > other.graze_gx1
        && bbox_top < other.graze_gy2 && bbox_bottom > other.graze_gy1) {
        _atacante_id = id;
        break;
    }
}

if (_atacante_id == noone) {
    with (oRival) {
        if (id != other.owner_instance
            && state == ESTADO_RIVAL.ATACANDO
            && bbox_left < other.graze_gx2 && bbox_right > other.graze_gx1
            && bbox_top < other.graze_gy2 && bbox_bottom > other.graze_gy1) {
            _atacante_id = id;
            break;
        }
    }
}

// ¿Es un atacante distinto al último grazeado?
if (_atacante_id != noone
    && _atacante_id != ultimo_atacante_id
    && graze_cooldown <= 0) {

    ultimo_atacante_id = _atacante_id;
    flash_timer = flash_max;
    graze_cooldown = cooldown_max;

    if (instance_exists(owner_instance)) {
        owner_instance.mp = min(owner_instance.max_mp,
                                owner_instance.mp + graze_mp_reward);
    }

    if (audio_exists(sfxGraze)) {
        audio_play_sound(sfxGraze, 5, false);
    }

    if (instance_exists(oNetwork)) {
        oNetwork.enviar_graze(owner_slot, x, y);
    }
}

// Reset cuando NO hay atacante cerca
if (_atacante_id == noone) {
    ultimo_atacante_id = noone;
}

// 8. Reset del flag al salir del contacto
if (!_tocando_ataque) {
    ya_grazeando = false;
}