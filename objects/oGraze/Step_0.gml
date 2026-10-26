// =========================================================================
// oGraze - Step
// =========================================================================
if (instance_exists(owner_instance)) {
    x = owner_instance.x + 3;
    y = owner_instance.y - 15;
    image_xscale = owner_instance.image_xscale * 1.4;
    image_yscale = owner_instance.image_yscale * 1.4;
} else {
    instance_destroy();
    exit;
}

if (owner_instance.estado_muerte) {
    flash_timer = 0;
    ultimo_atacante_id = noone;
    exit;
}

if (flash_timer > 0)    flash_timer--;
if (graze_cooldown > 0) graze_cooldown--;

if (owner_instance.flash_timer > 0) {
    ultimo_atacante_id = noone;
    exit;
}

// Rectángulo del graze
var _spr_w = sprite_get_width(sprGraze);
var _spr_h = sprite_get_height(sprGraze);
var _half_w = (_spr_w * abs(image_xscale)) / 2;
var _half_h = (_spr_h * abs(image_yscale)) / 2;

graze_gx1 = x - _half_w;
graze_gx2 = x + _half_w;
graze_gy1 = y - _half_h;
graze_gy2 = y + _half_h;

// Detectar atacante
var _atacante_id = noone;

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
            _atacante_id = id;
            break;
        }
    }
}

if (_atacante_id == noone) {
    with (oPlayer) {
        if (id != other.owner_instance
            && state == ESTADO.ATACANDO
            && bbox_left < other.graze_gx2 && bbox_right > other.graze_gx1
            && bbox_top < other.graze_gy2 && bbox_bottom > other.graze_gy1) {
            _atacante_id = id;
            break;
        }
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

// Cooldown duro: si está activo, NO reseteamos ultimo_atacante_id
if (graze_cooldown > 0) {
    exit;
}

// ¿Es un atacante distinto al último grazeado?
if (_atacante_id != noone && _atacante_id != ultimo_atacante_id) {
    ultimo_atacante_id = _atacante_id;
    flash_timer = flash_max;
    graze_cooldown = 60;

    if (instance_exists(owner_instance)) {
        owner_instance.mp = min(owner_instance.max_mp,
                                owner_instance.mp + graze_mp_reward);
    }

    if (audio_exists(sfxGraze)) audio_play_sound(sfxGraze, 5, false);

    if (instance_exists(oNetwork)) oNetwork.enviar_graze(owner_slot, x, y);
}

// Solo resetear cuando el atacante NO esté atacando Y el cooldown haya pasado
if (_atacante_id == noone && graze_cooldown <= 0) {
    ultimo_atacante_id = noone;
}