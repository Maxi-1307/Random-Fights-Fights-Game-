// =========================================================================
// oNetwork - Step
// =========================================================================

if (host_desconectado) {
    game_end();
    exit;
}

if (!instance_exists(oPlayer)) exit;
if (oPlayer.player_index < 0) exit;

// --- PAQUETE 1: POSICIÓN ---
var buff = buffer_create(13, buffer_fixed, 1);
buffer_seek(buff, buffer_seek_start, 0);

buffer_write(buff, buffer_u8,  1);
buffer_write(buff, buffer_u8,  oPlayer.player_index);
buffer_write(buff, buffer_f32, oPlayer.x);
buffer_write(buff, buffer_f32, oPlayer.y);
buffer_write(buff, buffer_s8,  oPlayer.image_xscale);
buffer_write(buff, buffer_u8,  oPlayer.character_id);

if (server_socket >= 0 && ds_list_size(client_sockets) > 0) {
    for (var i = 0; i < ds_list_size(client_sockets); i++) {
        network_send_packet(ds_list_find_value(client_sockets, i), buff, buffer_tell(buff));
    }
}
else if (socket >= 0) {
    network_send_packet(socket, buff, buffer_tell(buff));
}

buffer_delete(buff);

// --- PAQUETE 6: SYNC HP + MP (solo host) ---
if (server_socket >= 0) {
    sync_timer++;

    if (sync_timer >= 30) {
        sync_timer = 0;

        var sync_buff = buffer_create(6, buffer_fixed, 1);
        buffer_seek(sync_buff, buffer_seek_start, 0);
        buffer_write(sync_buff, buffer_u8,  6);
        buffer_write(sync_buff, buffer_u8,  oPlayer.player_index);
        buffer_write(sync_buff, buffer_u16, oPlayer.hp);
        buffer_write(sync_buff, buffer_u16, oPlayer.mp);

        for (var i = 0; i < ds_list_size(client_sockets); i++) {
            network_send_packet(ds_list_find_value(client_sockets, i), sync_buff, buffer_tell(sync_buff));
        }
        buffer_delete(sync_buff);

        with (oRival) {
            var r_sync = buffer_create(6, buffer_fixed, 1);
            buffer_seek(r_sync, buffer_seek_start, 0);
            buffer_write(r_sync, buffer_u8,  6);
            buffer_write(r_sync, buffer_u8,  player_index);
            buffer_write(r_sync, buffer_u16, hp);
            buffer_write(r_sync, buffer_u16, mp);

            for (var j = 0; j < ds_list_size(other.client_sockets); j++) {
                network_send_packet(ds_list_find_value(other.client_sockets, j), r_sync, buffer_tell(r_sync));
            }
            buffer_delete(r_sync);
        }
    }
}

// --- PAQUETE 12: SYNC SHIELD HP (solo host) ---
if (server_socket >= 0) {
    shield_sync_timer++;

    if (shield_sync_timer >= 30) {
        shield_sync_timer = 0;

        with (oShield) {
            oNetwork.enviar_sync_shield(x, y, hp);
        }
    }
}