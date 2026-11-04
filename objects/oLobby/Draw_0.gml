// ==========================================
// oLobby - DRAW
// ==========================================
draw_set_font(NumericFont);
draw_set_color(c_white);

draw_text_transformed(40, 20, "LOBBY", 1.5, 1.5, 0);

var _net_exists = instance_exists(oLobbyNetwork);
var _net = _net_exists ? oLobbyNetwork : noone; // <--- ESTA LÍNEA FALTABA

var _max_p = (_net_exists) ? _net.max_players : 4;
var _current_count = (_net_exists) ? _net.start_count : 0;

// --- LADO IZQUIERDO (SLOTS E ICONOS) ---
for (var i = 0; i < 4; i++) {
    var _y = 80 + (i * 50);
    var _is_me = (_net_exists && i == _net.my_slot);
    
    draw_set_color(_is_me ? c_yellow : c_white);
    draw_rectangle(40, _y, 300, _y + 40, true);
    
    var _name = "VACÍO";
    var _char_id = -1;
    var _is_player_ready = false;
    
    if (_net_exists) {
        if (i == 0 && _net.is_host) _name = "KRIS (HOST)";
        else if (i == _net.my_slot && !_net.is_host) _name = "TÚ (P" + string(i+1) + ")";
        else if (i <= ds_list_size(_net.client_slots)) _name = "PLAYER " + string(i+1);
        
        _char_id = _net.player_chars[i];
        if (i < 4) _is_player_ready = _net.player_ready[i];
    }
    
    draw_text_transformed(50, _y + 10, _name, 0.8, 0.8, 0);
    
    // SI EL JUGADOR ESTÁ LISTO, PONEMOS UN CHECK VERDE
    if (_is_player_ready) {
        draw_set_color(c_lime);
        draw_text_transformed(200, _y + 10, "READY!", 0.8, 0.8, 0);
    }
    
    // ICONO DEL PERSONAJE
    if (_char_id >= 0) {
        draw_sprite_ext(sprFireworkFaces, _char_id, 270, _y + 20, 0.5, 0.5, 0, c_white, 1);
    }
}

// --- LADO DERECHO (CONFIG) ---
draw_set_color(c_white);
draw_rectangle(320, 80, 627, 150, true);
draw_text_transformed(330, 90, "IP: " + global.Net_IP + "\nPORT: " + global.Net_Port, 0.6, 0.6, 0);

draw_set_color(lobby_index == 0 ? c_yellow : (_net_exists && _net.is_host ? c_white : c_dkgray));
draw_rectangle(340, 140, 600, 180, true);
var _mode_txt = (_net_exists) ? ((_net.lobby_mode == 0) ? "FFA" : "2v2") : "FFA";
draw_text_transformed(350, 150, "SETTINGS: " + _mode_txt, 0.8, 0.8, 0);

draw_set_color(lobby_index == 1 ? c_yellow : c_white);
draw_rectangle(340, 200, 600, 240, true);
draw_text_transformed(350, 210, "CHARACTERS", 0.8, 0.8, 0);

// START con el techo dinámico
draw_set_color(lobby_index == 2 ? c_yellow : c_white);
draw_rectangle(340, 280, 600, 340, true);
draw_text_transformed(350, 295, "START! (" + string(_current_count) + "/" + string(_max_p) + ")", 0.8, 0.8, 0);

// --- MODO CHARACTERS (Selector) ---
if (menu_state == "characters" && _net_exists) {
    draw_set_alpha(0.9); draw_set_color(c_black);
    draw_rectangle(150, 100, 500, 400, false);
    draw_set_alpha(1);

    for (var i = 0; i < 5; i++) {
        var _cx = 180 + (i * 60);
        var _cy = 150;

        if (_net.taken_chars[i]) draw_set_color(c_dkgray);
        else draw_set_color(char_index == i ? c_yellow : c_white);

        draw_rectangle(_cx, _cy, _cx + 50, _cy + 50, true);
        
        draw_sprite_ext(sprFireworkFaces, i, _cx + 25, _cy + 25, 1.5, 1.5, 0, c_white, 1);
    }

    draw_set_color(c_white);
    draw_rectangle(180, 220, 480, 380, true);
    draw_text_transformed(190, 230, "Personaje: " + string(char_index + 1), 0.8, 0.8, 0);
    if (_net.taken_chars[char_index]) {
        draw_set_color(c_red);
        draw_text_transformed(190, 260, "TAKEN!", 1, 1, 0);
    }
}