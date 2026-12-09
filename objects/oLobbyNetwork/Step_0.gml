// ==========================================
// oLobbyNetwork - STEP
// ==========================================
var _puerto_num = real(global.Net_Port);
if (_puerto_num <= 0 || _puerto_num > 65535) exit;

// HOST: Crear el servidor solo si no existe
if (is_host && server_socket == -1 && room == rm_lobby) {
    server_socket = network_create_server(network_socket_tcp, _puerto_num, 32);
    if (server_socket >= 0) {
        my_slot = 0;
        player_chars[0] = 0;
        taken_chars[0] = true;
    }
}

// CLIENTE: Conectar solo si no existe
if (!is_host && client_socket == -1 && room == rm_lobby) {
    client_socket = network_create_socket(network_socket_tcp);
    if (client_socket >= 0) {
        network_connect_async(client_socket, global.Net_IP, _puerto_num);
    }
}

// [FIX] Guardar sockets en globales al entrar al lobby
global.game_server = server_socket;
global.game_socket = client_socket;
global.game_my_slot = my_slot;
global.game_is_host = is_host;
global.game_client_sockets = client_sockets;
global.game_player_chars = player_chars;

if (is_host && server_socket >= 0) {
    max_players = ds_list_size(client_sockets) + 1;

    sync_timer++;
    if (sync_timer >= 15) {
        sync_timer = 0;
        if (ds_list_size(client_sockets) > 0) {
            var _buff = buffer_create(64, buffer_fixed, 1);
            buffer_write(_buff, buffer_u8, 2);
            buffer_write(_buff, buffer_u8, lobby_mode);
            buffer_write(_buff, buffer_u8, start_count);
            buffer_write(_buff, buffer_u8, max_players);
            buffer_write(_buff, buffer_u8, mapa_actual);

            for (var i = 0; i < 5; i++) buffer_write(_buff, buffer_u8, taken_chars[i]);
            for (var i = 0; i < 4; i++) buffer_write(_buff, buffer_u8, player_chars[i]);

            for (var i = 0; i < ds_list_size(client_sockets); i++) {
                var _sock = ds_list_find_value(client_sockets, i);
                network_send_packet(_sock, _buff, buffer_tell(_buff));
            }
            buffer_delete(_buff);
        }
    }
}

if (!is_host && client_socket >= 0) {
    if (send_char_request != -1) {
        var _buff = buffer_create(8, buffer_fixed, 1);
        buffer_write(_buff, buffer_u8, 3);
        buffer_write(_buff, buffer_u8, send_char_request);
        network_send_packet(client_socket, _buff, buffer_tell(_buff));
        buffer_delete(_buff);
        send_char_request = -1;
    }

    if (send_ready) {
        var _buff = buffer_create(8, buffer_fixed, 1);
        buffer_write(_buff, buffer_u8, 4);
        buffer_write(_buff, buffer_u8, is_ready ? 1 : 0);
        network_send_packet(client_socket, _buff, buffer_tell(_buff));
        buffer_delete(_buff);
        send_ready = false;
    }
}