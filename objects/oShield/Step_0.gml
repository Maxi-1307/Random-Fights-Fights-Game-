// =========================================================================
// oShield - Step
// =========================================================================

if (instance_exists(oNetwork)) {
    es_host = (oNetwork.server_socket >= 0);
}

if (flash_timer > 0) flash_timer--;

if (!animacion_terminada) {
    if (image_index >= image_number - 1) {
        image_index = image_number - 1;
        image_speed = 0;
        animacion_terminada = true;
    }
}

if (es_host) {
    var _proj = instance_place(x, y, oProjectile);
    if (instance_exists(_proj)) {
        if (_proj.owner_slot != owner_slot) {
            hp -= _proj.damage;
            flash_timer = 12;
            if (audio_exists(sfx_shield_hurt)) audio_play_sound(sfx_shield_hurt, 10, false);
            oNetwork.enviar_shield_flash(x, y);
        }
        instance_destroy(_proj);

        if (hp <= 0) {
            oNetwork.enviar_destruir_escudo(x, y);
            instance_destroy();
            exit;
        }
    }

    if (hp <= 0) {
        oNetwork.enviar_destruir_escudo(x, y);
        instance_destroy();
    }
}