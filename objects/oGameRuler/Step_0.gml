// ==========================================
// oGameRuler - STEP (CORREGIDO)
// ==========================================
if (global.combate_terminado) {
    if (!combate_terminado) {
        combate_terminado = true;
        ganador_slot = global.ganador_slot;
        fin_timer = 0;
        fade_active = true;

        if (sfx_victory != -1) {
            audio_play_sound(sfx_victory, 10, false);
        }
    }

    // Actualizar confetti
    for (var i = 0; i < array_length(confetti); i++) {
        var c = confetti[i];
        c.vy += 0.3;
        c.x += c.vx;
        c.y += c.vy;
        c.life--;

        if (c.life <= 0) {
            c.x = random_range(0, room_width);
            c.y = random_range(-room_height, 0);
            c.vx = random_range(-2, 2);
            c.vy = random_range(2, 6);
            c.color = make_colour_hsv(random(255), 255, 255);
            c.life = 180;
        }
    }

    fin_timer++;

    if (fin_timer >= tiempo_victoria) {
        fade_radius += 4;

        if (fade_radius >= room_width) {
            // [FIX] Enviar paquete 51 a todos los clientes (solo Host)
            if (instance_exists(oNetwork) && oNetwork.is_host) {
                // Guardar sockets en globales antes de salir
                global.game_server = oNetwork.server_socket;
                global.game_client_sockets = oNetwork.client_sockets;
                global.game_player_chars = oNetwork.player_chars;
                global.game_is_host = true;

                // Enviar paquete 51
                var buff = buffer_create(1, buffer_fixed, 1);
                buffer_seek(buff, buffer_seek_start, 0);
                buffer_write(buff, buffer_u8, 51);
                for (var i = 0; i < ds_list_size(oNetwork.client_sockets); i++) {
                    network_send_packet(ds_list_find_value(oNetwork.client_sockets, i), buff, buffer_tell(buff));
                }
                buffer_delete(buff);

                // Host vuelve al lobby
                room_goto(rm_lobby);
				audio_stop_all();
            }
        }
    }
}