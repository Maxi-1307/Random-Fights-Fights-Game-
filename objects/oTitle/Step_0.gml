// ==========================================
// VOLUMEN
// ==========================================
audio_group_set_gain(VolumenGeneral, global.Master_Volume / 100, 0);
audio_group_set_gain(VolumenSFX, global.SFX_Volume / 100, 0);
global.Fullscreen = window_get_fullscreen();

// ==========================================
// SISTEMA DE INPUTS (Teclado + Mando)
// ==========================================
var _gp = -1;
for (var i = 0; i < 12; i++) { if (gamepad_is_connected(i)) { _gp = i; global.gp_index = i; break; } }
var _gp_ok = (_gp != -1);

var _gp_left  = _gp_ok && gamepad_button_check_pressed(_gp, gp_padl);
var _gp_right = _gp_ok && gamepad_button_check_pressed(_gp, gp_padr);
var _gp_up    = _gp_ok && gamepad_button_check_pressed(_gp, gp_padu);
var _gp_down  = _gp_ok && gamepad_button_check_pressed(_gp, gp_padd);

var _nav_up    = keyboard_check_pressed(vk_up) || _gp_up;
var _nav_down  = keyboard_check_pressed(vk_down) || _gp_down;
var _nav_left  = keyboard_check_pressed(vk_left) || _gp_left;
var _nav_right = keyboard_check_pressed(vk_right) || _gp_right;

var _do_action_z = keyboard_check_pressed(global.key_jump) || (_gp_ok && gamepad_button_check_pressed(_gp, gp_face1));
var _pressed_x = keyboard_check_pressed(global.key_attack) || (_gp_ok && gamepad_button_check_pressed(_gp, gp_face2));
var _pressed_escape = keyboard_check_pressed(vk_escape);

// ==========================================
// MENÚ PRINCIPAL
// ==========================================
if (menu_state == "menu") {
    if (_nav_down) { menu_index = 1; audio_play_sound(sfx_MenuMove, 1, false); }
    if (_nav_up) { menu_index = 0; audio_play_sound(sfx_MenuMove, 1, false); }

    if (_do_action_z) {
        audio_play_sound(sfxSelect, 1, false);
        if (menu_index == 0) { menu_state = "lan_menu"; lan_index = 0; show_save_notification = false; } 
        else { menu_state = "settings"; settings_index = 0; settings_focus = 0; volume_index = 0; control_index = 0; control_tab = 0; block_input = true; }
        exit;
    }
}

// ==========================================
// MENÚ LAN (Host / Join)
// ==========================================
if (menu_state == "lan_menu") {
    
    // --- LÓGICA DE LA NOTIFICACIÓN ---
    if (show_save_notification) {
        if (_do_action_z) { // SI (Autollenar)
            audio_play_sound(sfxSelect, 1, false);
            show_save_notification = false;
            menu_state = "lan_ip";
            
            var _use_ip = (is_creating_host) ? global.Saved_Host_IP : global.Saved_Join_IP;
            var _use_port = (is_creating_host) ? global.Saved_Host_Port : global.Saved_Join_Port;
            
            // Autollenar IP
            ip_blocks = [10,10,10,10,10,10,10,10,10,10,10,10,10,10,10];
            var _idx = 0;
            for (var i = 1; i <= string_length(_use_ip); i++) {
                var _char = string_char_at(_use_ip, i);
                if (_char == ".") ip_blocks[_idx] = 11;
                else ip_blocks[_idx] = real(_char);
                _idx++;
                if (_idx >= 15) break;
            }
            
            // Autollenar Puerto
            port_blocks = [10,10,10,10,10];
            for (var i = 1; i <= string_length(_use_port); i++) {
                port_blocks[i-1] = real(string_char_at(_use_port, i));
                if (i >= 5) break;
            }
            
            ip_cursor = 0; port_cursor = 0; editing_port = false;
        }
        if (_pressed_x) { // NO (Vaciar)
            audio_play_sound(sfxSelect, 1, false);
            show_save_notification = false;
            menu_state = "lan_ip";
            
            ip_blocks = [10,10,10,10,10,10,10,10,10,10,10,10,10,10,10];
            port_blocks = [10,10,10,10,10];
            ip_cursor = 0; port_cursor = 0; editing_port = false;
        }
        exit;
    }

    // --- MENÚ NORMAL DE CAJITAS ---
    if (_nav_left) { lan_index = 0; audio_play_sound(sfx_MenuMove, 1, false); }
    if (_nav_right) { lan_index = 1; audio_play_sound(sfx_MenuMove, 1, false); }

    if (_do_action_z) {
        audio_play_sound(sfxSelect, 1, false);
        
        if (lan_index == 0) { // CREATE PARTY
            is_creating_host = true;
            if (global.Saved_Host_IP != "") {
                show_save_notification = true;
            } else {
                menu_state = "lan_ip";
                ip_blocks = [10,10,10,10,10,10,10,10,10,10,10,10,10,10,10];
                port_blocks = [10,10,10,10,10];
                ip_cursor = 0; port_cursor = 0; editing_port = false;
            }
        } else { // JOIN PARTY
            is_creating_host = false;
            if (global.Saved_Join_IP != "") {
                show_save_notification = true;
            } else {
                menu_state = "lan_ip";
                ip_blocks = [10,10,10,10,10,10,10,10,10,10,10,10,10,10,10];
                port_blocks = [10,10,10,10,10];
                ip_cursor = 0; port_cursor = 0; editing_port = false;
            }
        }
        exit;
    }
    
    if (_pressed_x) { audio_play_sound(sfxSelect, 1, false); menu_state = "menu"; exit; }
}

// ==========================================
// PANTALLA DE IP
// ==========================================
if (menu_state == "lan_ip") {
    if (!editing_port) {
        if (_nav_up) { ip_blocks[ip_cursor] = (ip_blocks[ip_cursor] - 1 + 12) mod 12; audio_play_sound(sfx_MenuMove, 1, false); }
        if (_nav_down) { ip_blocks[ip_cursor] = (ip_blocks[ip_cursor] + 1) mod 12; audio_play_sound(sfx_MenuMove, 1, false); }
        if (_nav_left) { if (ip_cursor > 0) ip_cursor--; audio_play_sound(sfx_MenuMove, 1, false); }
        if (_nav_right) { if (ip_cursor < 14) ip_cursor++; audio_play_sound(sfx_MenuMove, 1, false); }
        
        if (_do_action_z) {
            if (ip_cursor < 14) { ip_cursor++; audio_play_sound(sfxSelect, 1, false); }
            else { editing_port = true; port_cursor = 0; audio_play_sound(sfxSelect, 1, false); }
            exit;
        }
    } else {
        if (port_cursor < 5) {
            if (_nav_up) { port_blocks[port_cursor] = (port_blocks[port_cursor] - 1 + 11) mod 11; audio_play_sound(sfx_MenuMove, 1, false); }
            if (_nav_down) { port_blocks[port_cursor] = (port_blocks[port_cursor] + 1) mod 11; audio_play_sound(sfx_MenuMove, 1, false); }
        }
        
        if (_nav_left) { if (port_cursor > 0) port_cursor--; audio_play_sound(sfx_MenuMove, 1, false); }
        if (_nav_right) { if (port_cursor < 5) port_cursor++; audio_play_sound(sfx_MenuMove, 1, false); }
        
        if (_do_action_z) {
            if (port_cursor < 4) { port_cursor++; audio_play_sound(sfxSelect, 1, false); }
            else if (port_cursor == 4) { port_cursor = 5; audio_play_sound(sfxSelect, 1, false); }
            else if (port_cursor == 5) {
                var _ip_str = "";
                for (var i = 0; i < 15; i++) {
                    if (ip_blocks[i] == 10) break;
                    if (ip_blocks[i] == 11) _ip_str += ".";
                    else _ip_str += string(ip_blocks[i]);
                }
                global.Net_IP = _ip_str;
                
                var _port_str = "";
                for (var i = 0; i < 5; i++) {
                    if (port_blocks[i] == 10) break;
                    _port_str += string(port_blocks[i]);
                }
                global.Net_Port = _port_str;
                
                if (is_creating_host) {
                    global.Saved_Host_IP = global.Net_IP;
                    global.Saved_Host_Port = global.Net_Port;
                } else {
                    global.Saved_Join_IP = global.Net_IP;
                    global.Saved_Join_Port = global.Net_Port;
                }
                
                // [GUARDADO 1] CONTINUE en CreateParty / JoinParty
                guardar_config();
                
                audio_play_sound(sfxSelect, 1, false);
                global.is_host = is_creating_host;
                room_goto(rm_lobby);
            }
            exit;
        }
    }
    
    if (_pressed_x) {
        if (editing_port) {
            if (port_cursor == 5) port_cursor = 4;
            else if (port_cursor == 0) { editing_port = false; ip_cursor = 14; }
            else port_cursor--;
        } else { 
            // [GUARDADO 2] BACK (X) desde lan_ip — guarda lo que haya escrito
            var _ip_str = "";
            for (var i = 0; i < 15; i++) {
                if (ip_blocks[i] == 10) break;
                if (ip_blocks[i] == 11) _ip_str += ".";
                else _ip_str += string(ip_blocks[i]);
            }
            global.Net_IP = _ip_str;
            
            var _port_str = "";
            for (var i = 0; i < 5; i++) {
                if (port_blocks[i] == 10) break;
                _port_str += string(port_blocks[i]);
            }
            global.Net_Port = _port_str;
            
            if (is_creating_host) {
                global.Saved_Host_IP = global.Net_IP;
                global.Saved_Host_Port = global.Net_Port;
            } else {
                global.Saved_Join_IP = global.Net_IP;
                global.Saved_Join_Port = global.Net_Port;
            }
            
            guardar_config();
            menu_state = "lan_menu"; 
        }
        audio_play_sound(sfxSelect, 1, false);
        exit;
    }
}

// ==========================================
// SETTINGS
// ==========================================
if (menu_state == "settings") {
    if (block_input) {
        if (!keyboard_check(global.key_jump)) block_input = false;
        exit;
    }

    if (listening_key) {
        if (_pressed_escape) { listening_key = false; exit; }
        if (control_tab == 1) {
            if (keyboard_lastkey != 0) {
                var k = keyboard_lastkey;
                var keys = [global.key_left, global.key_right, global.key_jump, global.key_attack, global.key_magic, global.key_ability, global.key_dash];
                var swap_index = -1;
                for (var i = 0; i < 7; i++) { if (keys[i] == k) { swap_index = i; break; } }
                var old_val = keys[control_rebinding_index];
                keys[control_rebinding_index] = k;
                if (swap_index != -1) { keys[swap_index] = old_val; }
                global.key_left = keys[0]; global.key_right = keys[1]; global.key_jump = keys[2]; global.key_attack = keys[3]; global.key_magic = keys[4]; global.key_ability = keys[5]; global.key_dash = keys[6];
                listening_key = false; exit;
            }
        } else {
            var _gp_menu = -1;
            for (var i = 0; i < 12; i++) { if (gamepad_is_connected(i)) { _gp_menu = i; break; } }
            
            if (_gp_menu != -1) {
                var _new_pad = global.pad_input_pressed(_gp_menu);
                if (_new_pad != -1) {
                    var pads = [global.pad_left, global.pad_right, global.pad_jump, global.pad_attack, global.pad_magic, global.pad_ability, global.pad_dash];
                    var swap_index = -1;
                    for (var i = 0; i < 7; i++) { if (pads[i] == _new_pad) { swap_index = i; break; } }
                    var old_val = pads[control_rebinding_index];
                    pads[control_rebinding_index] = _new_pad;
                    if (swap_index != -1) { pads[swap_index] = old_val; }
                    global.pad_left = pads[0]; global.pad_right = pads[1]; global.pad_jump = pads[2]; global.pad_attack = pads[3]; global.pad_magic = pads[4]; global.pad_ability = pads[5]; global.pad_dash = pads[6];
                    listening_key = false; 
                    exit;
                }
            } else { listening_key = false; exit; }
        }
        exit;
    }

    if (settings_focus == 0) {
        if (_nav_down && settings_index < 3) { settings_index++; audio_play_sound(sfx_MenuMove, 1, false); }
        if (_nav_up && settings_index > 0) { settings_index--; audio_play_sound(sfx_MenuMove, 1, false); }

        if (_do_action_z) {
            if (settings_index == 0) { settings_focus = 1; control_index = 0; }
            if (settings_index == 1) { settings_focus = 2; volume_index = 0; }
            if (settings_index == 2) { settings_focus = 3; }
            if (settings_index == 3) { settings_focus = 4; }
            exit;
        }

        if (_pressed_x) { 
            // [GUARDADO 3] Salir de Settings con X
            guardar_config(); 
            menu_state = "menu"; 
            settings_index = 0; 
            settings_focus = 0; 
            exit; 
        }
    } else {
        if (settings_focus == 1) {
            var _last_control_index = array_length(control_acciones) + 1;
            if (_nav_down && control_index < _last_control_index) { control_index++; audio_play_sound(sfx_MenuMove, 1, false); }
            if (_nav_up && control_index > 0) { control_index--; audio_play_sound(sfx_MenuMove, 1, false); }
            if (_nav_left && control_tab > 0) { control_tab--; audio_play_sound(sfx_MenuMove, 1, false); }
            if (_nav_right && control_tab < 1) { control_tab++; audio_play_sound(sfx_MenuMove, 1, false); }

            if (_do_action_z) {
                if (control_index < array_length(control_acciones)) {
                    if (control_tab == 1 || gamepad_is_connected(pad_id)) { listening_key = true; control_rebinding_index = control_index; keyboard_lastkey = 0; exit; }
                } else if (control_index == array_length(control_acciones)) { reset_controls(); exit; }
                else { 
                    // [GUARDADO 4] VOLVER desde Controls (Z)
                    guardar_config();
                    settings_focus = 0; 
                    control_index = 0; 
                    exit; 
                }
            }
            if (_pressed_x) { 
                // [GUARDADO 5] Salir de Controls con X
                guardar_config();
                settings_focus = 0; 
                control_index = 0; 
                exit; 
            }
        }
        else if (settings_focus == 2) {
            if (_nav_down && volume_index < 1) { volume_index++; audio_play_sound(sfx_MenuMove, 1, false); }
            if (_nav_up && volume_index > 0) { volume_index--; audio_play_sound(sfx_MenuMove, 1, false); }
            if (_nav_left) {
                if (volume_index == 0) global.Master_Volume = max(global.Master_Volume - 5, 0);
                if (volume_index == 1) global.SFX_Volume = max(global.SFX_Volume - 5, 0);
            }
            if (_nav_right) {
                if (volume_index == 0) global.Master_Volume = min(global.Master_Volume + 5, 100);
                if (volume_index == 1) global.SFX_Volume = min(global.SFX_Volume + 5, 100);
            }
            if (_pressed_x || _do_action_z) { 
                // [GUARDADO 6] Salir de Volume
                guardar_config();
                settings_focus = 0; 
                exit; 
            }
        }
        else if (settings_focus == 3) {
            if (_nav_left) { global.Language = (global.Language - 1 + array_length(lang_list)) mod array_length(lang_list); audio_play_sound(sfx_MenuMove, 1, false); }
            if (_nav_right) { global.Language = (global.Language + 1) mod array_length(lang_list); audio_play_sound(sfx_MenuMove, 1, false); }
            if (_pressed_x || _do_action_z) { 
                // [GUARDADO 7] Salir de Language
                guardar_config();
                settings_focus = 0; 
                exit; 
            }
        }
        else if (settings_focus == 4) {
            if (_do_action_z) { global.Fullscreen = !global.Fullscreen; window_set_fullscreen(global.Fullscreen); }
            if (_pressed_x) { 
                // [GUARDADO 8] Salir de Fullscreen
                guardar_config();
                settings_focus = 0; 
                exit; 
            }
        }
    }
}