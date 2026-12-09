// ==========================================
// oLobbyNetwork - ASYNC NETWORKING
// ==========================================
var _type = async_load[? "type"];

if (_type == network_type_non_blocking_connect) {
    if (async_load[? "succeeded"]) client_socket = async_load[? "socket"];
    else client_socket = -1;
}

if (_type == network_type_connect) {
    var _sock = async_load[? "socket"];
    ds_list_add(client_sockets, _sock);
    var _assigned_slot = ds_list_size(client_sockets);
    ds_list_add(client_slots, _assigned_slot);

    var _auto_char = 0;
    for (var i = 0; i < 5; i++) {
        if (!taken_chars[i]) { _auto_char = i; taken_chars[i] = true; break; }
    }
    player_chars[_assigned_slot] = _auto_char;

    var _buff = buffer_create(8, buffer_fixed, 1);
    buffer_write(_buff, buffer_u8, 1);
    buffer_write(_buff, buffer_u8, _assigned_slot);
    buffer_write(_buff, buffer_u8, _auto_char);
    network_send_packet(_sock, _buff, buffer_tell(_buff));
    buffer_delete(_buff);

    // [FIX] Guardar en globales
    global.game_client_sockets = client_sockets;
    global.game_player_chars = player_chars;
}

if (_type == network_type_disconnect) {
    var _sock = async_load[? "socket"];
    var _index = ds_list_find_index(client_sockets, _sock);
    if (_index != -1) {
        var _slot = ds_list_find_value(client_slots, _index);
        ds_list_delete(client_sockets, _index);
        ds_list_delete(client_slots, _index);
        var _char = player_chars[_slot];
        if (_char >= 0) taken_chars[_char] = false;
        player_chars[_slot] = -1;
        if (player_ready[_slot]) start_count--;
        player_ready[_slot] = false;
    }
}

if (_type == network_type_data) {
    var _buff = async_load[? "buffer"];
    var _sock = async_load[? "id"];
    buffer_seek(_buff, buffer_seek_start, 0);
    var _packet_id = buffer_read(_buff, buffer_u8);

    if (_packet_id == 1) {
        my_slot = buffer_read(_buff, buffer_u8);
        var _char = buffer_read(_buff, buffer_u8);
        player_chars[my_slot] = _char;
        taken_chars[_char] = true;
        is_host = false;
    }

    if (_packet_id == 2) {
        lobby_mode = buffer_read(_buff, buffer_u8);
        start_count = buffer_read(_buff, buffer_u8);
        max_players = buffer_read(_buff, buffer_u8);
        mapa_actual = buffer_read(_buff, buffer_u8);

        for (var i = 0; i < 5; i++) taken_chars[i] = buffer_read(_buff, buffer_u8);
        for (var i = 0; i < 4; i++) player_chars[i] = buffer_read(_buff, buffer_u8);
    }

    if (_packet_id == 3 && is_host) {
        var _char_req = buffer_read(_buff, buffer_u8);
        var _slot_idx = ds_list_find_index(client_sockets, _sock);
        if (_slot_idx != -1) {
            var _slot = ds_list_find_value(client_slots, _slot_idx);
            var _old_char = player_chars[_slot];
            if (_old_char >= 0) taken_chars[_old_char] = false;
            player_chars[_slot] = _char_req;
            taken_chars[_char_req] = true;
        }
    }

    if (_packet_id == 4 && is_host) {
        var _is_ready = buffer_read(_buff, buffer_u8);
        var _slot_idx = ds_list_find_index(client_sockets, _sock);
        if (_slot_idx != -1) {
            var _slot = ds_list_find_value(client_slots, _slot_idx);
            if (_is_ready == 1 && !player_ready[_slot]) { player_ready[_slot] = true; start_count++; }
            else if (_is_ready == 0 && player_ready[_slot]) { player_ready[_slot] = false; start_count = max(0, start_count - 1); }
        }
    }

    if (_packet_id == 5) {
        global.my_character = player_chars[my_slot];
        global.game_socket = client_socket;
        global.game_server = server_socket;
        global.game_my_slot = my_slot;
        global.game_is_host = false;
        global.game_ip = global.Net_IP;
        global.game_port = global.Net_Port;
        global.game_player_chars = player_chars;

        // [FIX] Guardar sockets en globales antes de cambiar de room
        global.game_client_sockets = client_sockets;

        var _room_final = Dark_Sanctuary;
        if (variable_instance_exists(id, "mapas_disponibles") && array_length(mapas_disponibles) > mapa_actual) {
            _room_final = mapas_disponibles[mapa_actual].room_destino;
        }

        room_goto(_room_final);
    }
}