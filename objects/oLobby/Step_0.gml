// ==========================================
// oLobby - STEP (CORREGIDO)
// ==========================================
var _gp = -1;
for (var i = 0; i < 12; i++) { if (gamepad_is_connected(i)) { _gp = i; break; } }
var _gp_ok = (_gp != -1);

var _do_action_z = keyboard_check_pressed(global.key_jump) || (_gp_ok && gamepad_button_check_pressed(_gp, gp_face1));
var _pressed_x = keyboard_check_pressed(global.key_attack) || (_gp_ok && gamepad_button_check_pressed(_gp, gp_face2));
var _nav_up = keyboard_check_pressed(vk_up) || (_gp_ok && gamepad_button_check_pressed(_gp, gp_padu));
var _nav_down = keyboard_check_pressed(vk_down) || (_gp_ok && gamepad_button_check_pressed(_gp, gp_padd));

var _net = instance_exists(oLobbyNetwork) ? oLobbyNetwork : noone;

if (instance_exists(_net) && _net.is_host) {
    _net.max_players = ds_list_size(_net.client_sockets) + 1;
    
    if (_net.start_count >= _net.max_players && _net.start_count > 0) {
        var _buff = buffer_create(8, buffer_fixed, 1);
        buffer_write(_buff, buffer_u8, 5); 
        for (var i = 0; i < ds_list_size(_net.client_sockets); i++) {
            network_send_packet(ds_list_find_value(_net.client_sockets, i), _buff, buffer_tell(_buff));
        }
        buffer_delete(_buff);
        
        global.my_character = _net.player_chars[0]; 
        global.game_socket = _net.client_socket;
        global.game_server = _net.server_socket;
        global.game_my_slot = 0;
        global.game_is_host = true;
        global.game_ip = global.Net_IP;
        global.game_port = global.Net_Port;
        
        global.game_client_sockets = _net.client_sockets;
        global.game_player_chars = _net.player_chars; 
        
        var _room_final = Dark_Sanctuary; 
        if (array_length(_net.mapas_disponibles) > _net.mapa_actual) {
            _room_final = _net.mapas_disponibles[_net.mapa_actual].room_destino;
        }
        
        instance_destroy(_net); 
        
        room_goto(_room_final);
        exit;
    }
}

if (menu_state == "lobby") {
    if (!is_ready) {
        if (_nav_down && lobby_index < 3) { lobby_index++; audio_play_sound(sfx_MenuMove, 1, false); }
        if (_nav_up && lobby_index > 0) { lobby_index--; audio_play_sound(sfx_MenuMove, 1, false); }

        if (_do_action_z) {
            if (lobby_index == 0) { 
                if (instance_exists(_net) && _net.is_host) _net.lobby_mode = (_net.lobby_mode + 1) mod 2;
            } 
            else if (lobby_index == 1) {
                if (instance_exists(_net) && _net.is_host) {
                    _net.mapa_actual = (_net.mapa_actual + 1) mod array_length(_net.mapas_disponibles);
                    audio_play_sound(sfx_MenuMove, 1, false);
                }
            }
            else if (lobby_index == 2) { 
                menu_state = "characters"; char_index = 0;
            } 
            else if (lobby_index == 3) { 
                if (instance_exists(_net)) {
                    is_ready = true;
                    _net.is_ready = true;
                    _net.send_ready = true;
                    if (_net.is_host) {
                        _net.start_count++;
                        _net.player_ready[0] = true;
                    }
                }
            }
            exit;
        }
    } else {
        if (_pressed_x) {
            is_ready = false;
            if (instance_exists(_net)) {
                _net.is_ready = false;
                _net.send_ready = true;
                if (_net.is_host) {
                    _net.start_count = max(0, _net.start_count - 1);
                    _net.player_ready[0] = false;
                }
            }
        }
    }
} 
else if (menu_state == "characters") {
    // [FIX] Agrupar condiciones para que el límite aplique a teclado Y mando
    var _move_left  = (keyboard_check_pressed(vk_left)  || (_gp_ok && gamepad_button_check_pressed(_gp, gp_padl)));
    var _move_right = (keyboard_check_pressed(vk_right) || (_gp_ok && gamepad_button_check_pressed(_gp, gp_padr)));
    
    if (_move_left && char_index > 0) { 
        char_index--; 
        audio_play_sound(sfx_MenuMove, 1, false); 
    }
    if (_move_right && char_index < 4) { 
        char_index++; 
        audio_play_sound(sfx_MenuMove, 1, false); 
    }

    if (_pressed_x) { menu_state = "lobby"; exit; }

    if (_do_action_z) {
        if (instance_exists(_net) && !_net.taken_chars[char_index]) {
            if (_net.is_host) {
                var _old_char = _net.player_chars[0];
                if (_old_char >= 0) _net.taken_chars[_old_char] = false;
                _net.player_chars[0] = char_index;
                _net.taken_chars[char_index] = true;
            } else {
                _net.send_char_request = char_index;
            }
            menu_state = "lobby";
        }
        exit;
    }
}