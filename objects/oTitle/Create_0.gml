// ==========================================
// RANDOM FIGHTS! - CREATE (oTitle)
// ==========================================
global.Master_Volume = 100;
global.SFX_Volume = 70;
global.Language = 0;
global.Fullscreen = false;
audio_group_load(VolumenSFX);
audio_group_load(VolumenGeneral);

// Variables por defecto de red
global.Net_IP = "000.000.000.000";
global.Net_Port = "06510";
global.Saved_Host_IP = "";
global.Saved_Host_Port = "";
global.Saved_Join_IP = "";
global.Saved_Join_Port = "";

// ==========================================
// CARGA DE CONFIGURACIÓN (.ini)
// ==========================================
if (file_exists("config.ini")) {
    ini_open("config.ini");
    global.Master_Volume = ini_read_real("Settings", "MasterVolume", 100);
    global.SFX_Volume = ini_read_real("Settings", "SFXVolume", 70);
    global.Language = ini_read_real("Settings", "Language", 0);
    global.Fullscreen = ini_read_real("Settings", "Fullscreen", 0);
    
    global.key_left = ini_read_real("Keyboard", "KeyLeft", vk_left);
    global.key_right = ini_read_real("Keyboard", "KeyRight", vk_right);
    global.key_jump = ini_read_real("Keyboard", "KeyJump", ord("Z"));
    global.key_attack = ini_read_real("Keyboard", "KeyAttack", ord("X"));
    global.key_magic = ini_read_real("Keyboard", "KeyMagic", ord("C"));
    global.key_ability = ini_read_real("Keyboard", "KeyAbility", ord("V"));
    global.key_dash = ini_read_real("Keyboard", "KeyDash", vk_shift);
    
    global.pad_left = ini_read_real("Gamepad", "PadLeft", gp_padl);
    global.pad_right = ini_read_real("Gamepad", "PadRight", gp_padr);
    global.pad_jump = ini_read_real("Gamepad", "PadJump", gp_face1);
    global.pad_attack = ini_read_real("Gamepad", "PadAttack", gp_face3);
    global.pad_magic = ini_read_real("Gamepad", "PadMagic", gp_face2);
    global.pad_ability = ini_read_real("Gamepad", "PadAbility", gp_face4);
    global.pad_dash = ini_read_real("Gamepad", "PadDash", gp_shoulderrb);
    
    global.Net_IP = ini_read_string("Network", "IP", "000.000.000.000");
    global.Net_Port = ini_read_string("Network", "Port", "06510");
    
    global.Saved_Host_IP = ini_read_string("Network", "SavedHostIP", "");
    global.Saved_Host_Port = ini_read_string("Network", "SavedHostPort", "");
    global.Saved_Join_IP = ini_read_string("Network", "SavedJoinIP", "");
    global.Saved_Join_Port = ini_read_string("Network", "SavedJoinPort", "");
    ini_close();
} else {
    if (!variable_global_exists("key_left")) global.key_left = vk_left;
    if (!variable_global_exists("key_right")) global.key_right = vk_right;
    if (!variable_global_exists("key_jump")) global.key_jump = ord("Z");
    if (!variable_global_exists("key_attack")) global.key_attack = ord("X");
    if (!variable_global_exists("key_magic")) global.key_magic = ord("C");
    if (!variable_global_exists("key_ability")) global.key_ability = ord("V");
    if (!variable_global_exists("key_dash")) global.key_dash = vk_shift;
    
    if (!variable_global_exists("pad_left")) global.pad_left = gp_padl;
    if (!variable_global_exists("pad_right")) global.pad_right = gp_padr;
    if (!variable_global_exists("pad_jump")) global.pad_jump = gp_face1;
    if (!variable_global_exists("pad_attack")) global.pad_attack = gp_face3;
    if (!variable_global_exists("pad_magic")) global.pad_magic = gp_face2;
    if (!variable_global_exists("pad_ability")) global.pad_ability = gp_face4;
    if (!variable_global_exists("pad_dash")) global.pad_dash = gp_shoulderrb;
}

window_set_fullscreen(global.Fullscreen);

// ==========================================
// VARIABLES DEL MENÚ
// ==========================================
menu_index = 0;
menu_state = "menu";
settings_index = 0;
control_tab = 0;
control_index = 0;
volume_index = 0;
settings_focus = 0;
listening_key = false;
block_input = false;
keyboard_lastkey = 0;
control_rebinding_index = -1;
pad_id = 0;
control_acciones = ["LEFT","RIGHT","JUMP","ATTACK","MAGIC","HAB.","DASH"];
lang_list = ["ESPAÑOL", "ENGLISH"];

lan_index = 0;
show_save_notification = false;
is_creating_host = false;

ip_blocks = [10,10,10,10,10,10,10,10,10,10,10,10,10,10,10];
ip_cursor = 0;
port_blocks = [10,10,10,10,10];
port_cursor = 0;
editing_port = false;

// ==========================================
// FUNCIONES AUXILIARES
// ==========================================
get_key_action = function(_i) { switch (_i) { case 0: return global.key_left; case 1: return global.key_right; case 2: return global.key_jump; case 3: return global.key_attack; case 4: return global.key_magic; case 5: return global.key_ability; case 6: return global.key_dash; } return -1; };
set_key_action = function(_i, _value) { switch (_i) { case 0: global.key_left = _value; break; case 1: global.key_right = _value; break; case 2: global.key_jump = _value; break; case 3: global.key_attack = _value; break; case 4: global.key_magic = _value; break; case 5: global.key_ability = _value; break; case 6: global.key_dash = _value; break; } };
get_pad_action = function(_i) { switch (_i) { case 0: return global.pad_left; case 1: return global.pad_right; case 2: return global.pad_jump; case 3: return global.pad_attack; case 4: return global.pad_magic; case 5: return global.pad_ability; case 6: return global.pad_dash; } return -1; };
set_pad_action = function(_i, _value) { switch (_i) { case 0: global.pad_left = _value; break; case 1: global.pad_right = _value; break; case 2: global.pad_jump = _value; break; case 3: global.pad_attack = _value; break; case 4: global.pad_magic = _value; break; case 5: global.pad_ability = _value; break; case 6: global.pad_dash = _value; break; } };

global.pad_input_pressed = function(_pad) { 
    if (!gamepad_is_connected(_pad)) return -1;
    if (gamepad_button_check_pressed(_pad, gp_face1)) return gp_face1;
    if (gamepad_button_check_pressed(_pad, gp_face2)) return gp_face2;
    if (gamepad_button_check_pressed(_pad, gp_face3)) return gp_face3;
    if (gamepad_button_check_pressed(_pad, gp_face4)) return gp_face4;
    if (gamepad_button_check_pressed(_pad, gp_shoulderl)) return gp_shoulderl;
    if (gamepad_button_check_pressed(_pad, gp_shoulderr)) return gp_shoulderr;
    if (gamepad_button_value(_pad, gp_shoulderlb) > 0.5) return gp_shoulderlb;
    if (gamepad_button_value(_pad, gp_shoulderrb) > 0.5) return gp_shoulderrb;
    if (gamepad_button_check_pressed(_pad, gp_padu)) return gp_padu;
    if (gamepad_button_check_pressed(_pad, gp_padd)) return gp_padd;
    if (gamepad_button_check_pressed(_pad, gp_padl)) return gp_padl;
    if (gamepad_button_check_pressed(_pad, gp_padr)) return gp_padr;
    if (gamepad_axis_value(_pad, gp_axislh) < -0.7) return -2;
    if (gamepad_axis_value(_pad, gp_axislh) >  0.7) return -3;
    if (gamepad_axis_value(_pad, gp_axislv) < -0.7) return -4;
    if (gamepad_axis_value(_pad, gp_axislv) >  0.7) return -5;
    if (gamepad_axis_value(_pad, gp_axisrh) < -0.7) return -6;
    if (gamepad_axis_value(_pad, gp_axisrh) >  0.7) return -7;
    if (gamepad_axis_value(_pad, gp_axisrv) < -0.7) return -8;
    if (gamepad_axis_value(_pad, gp_axisrv) >  0.7) return -9;
    return -1;
};

get_pad_sprite_index = function(_const) {
    switch(_const) {
        case gp_face3: return 0; case gp_face1: return 1; case gp_face2: return 2; case gp_face4: return 3;
        case -5: return 4; case -4: return 5; case -3: return 6; case -2: return 7;
        case gp_padu: return 8; case gp_padl: return 9; case gp_padd: return 10; case gp_padr: return 11;
        case gp_shoulderl: return 12; case gp_shoulderr: return 13; case gp_shoulderlb: return 14; case gp_shoulderrb: return 15;
        case -9: return 16; case -8: return 17; case -7: return 18; case -6: return 19;
    }
    return -1;
};

get_key_label = function(_k) { switch (_k) { case vk_left: return "LEFT"; case vk_right: return "RIGHT"; case vk_up: return "UP"; case vk_down: return "DOWN"; case vk_shift: return "SHIFT"; case vk_space: return "SPACE"; case vk_escape: return "ESC"; case vk_enter: return "ENTER"; case vk_backspace: return "BACKSPACE"; case vk_tab: return "TAB"; case vk_control: return "CTRL"; case vk_alt: return "ALT"; } if ((_k >= ord("A") && _k <= ord("Z")) || (_k >= ord("0") && _k <= ord("9"))) return chr(_k); return string(_k); };
draw_pad_button = function(_index, _x, _y) { if (_index >= 0 && _index < 20) draw_sprite_ext(sprMandoButtons, _index, _x + 30, _y, 2, 2, 0, c_white, 1); };

reset_controls = function() { 
    global.key_left = vk_left; global.key_right = vk_right; global.key_jump = ord("Z"); global.key_attack = ord("X"); global.key_magic = ord("C"); global.key_ability = ord("V"); global.key_dash = vk_shift; 
    global.pad_left = gp_padl; global.pad_right = gp_padr;
    global.pad_jump = gp_face1; global.pad_attack = gp_face3; 
    global.pad_magic = gp_face2; global.pad_ability = gp_face4; 
    global.pad_dash = gp_shoulderrb;
};

guardar_config = function() {
    ini_open("config.ini");
    ini_write_real("Settings", "MasterVolume", global.Master_Volume);
    ini_write_real("Settings", "SFXVolume", global.SFX_Volume);
    ini_write_real("Settings", "Language", global.Language);
    ini_write_real("Settings", "Fullscreen", global.Fullscreen);
    ini_write_real("Keyboard", "KeyLeft", global.key_left);
    ini_write_real("Keyboard", "KeyRight", global.key_right);
    ini_write_real("Keyboard", "KeyJump", global.key_jump);
    ini_write_real("Keyboard", "KeyAttack", global.key_attack);
    ini_write_real("Keyboard", "KeyMagic", global.key_magic);
    ini_write_real("Keyboard", "KeyAbility", global.key_ability);
    ini_write_real("Keyboard", "KeyDash", global.key_dash);
    ini_write_real("Gamepad", "PadLeft", global.pad_left);
    ini_write_real("Gamepad", "PadRight", global.pad_right);
    ini_write_real("Gamepad", "PadJump", global.pad_jump);
    ini_write_real("Gamepad", "PadAttack", global.pad_attack);
    ini_write_real("Gamepad", "PadMagic", global.pad_magic);
    ini_write_real("Gamepad", "PadAbility", global.pad_ability);
    ini_write_real("Gamepad", "PadDash", global.pad_dash);
    
    ini_write_string("Network", "IP", global.Net_IP);
    ini_write_string("Network", "Port", global.Net_Port);
    
    ini_write_string("Network", "SavedHostIP", global.Saved_Host_IP);
    ini_write_string("Network", "SavedHostPort", global.Saved_Host_Port);
    ini_write_string("Network", "SavedJoinIP", global.Saved_Join_IP);
    ini_write_string("Network", "SavedJoinPort", global.Saved_Join_Port);
    
    ini_close();
};