draw_set_font(NumericFont);
draw_set_color(c_white);
draw_set_alpha(1);

// ==========================================
// MENÚ PRINCIPAL
// ==========================================
if (menu_state == "menu") {
    draw_text_transformed(200, 40, "RANDOM\nFIGHTS", 2, 2, 0);
    draw_set_color(menu_index == 0 ? c_yellow : c_white);
    draw_text_transformed(240, 240, "GAME LAN", 1, 1, 0);
    draw_set_color(menu_index == 1 ? c_yellow : c_white);
    draw_text_transformed(240, 340, "SETTINGS", 1, 1, 0);
}

// ==========================================
// SETTINGS
// ==========================================
if (menu_state == "settings") {
    draw_set_color(c_white);
    draw_text_transformed(40, 40, "SETTINGS", 1, 1, 0);

    draw_set_color(settings_index == 0 ? c_yellow : c_white);
    draw_text_transformed(40, 140, "CONTROLS", 1, 1, 0);

    draw_set_color(settings_index == 1 ? c_yellow : c_white);
    draw_text_transformed(40, 200, "VOLUME", 1, 1, 0);

    draw_set_color(settings_index == 2 ? c_yellow : c_white);
    draw_text_transformed(40, 260, "LANGUAGE", 1, 1, 0);

    draw_set_color(settings_index == 3 ? c_yellow : c_white);
    draw_text_transformed(40, 320, "FULLSCREEN", 1, 1, 0);

    draw_set_color(c_white);
    draw_rectangle_color(320, 20, 323, 460, c_white, c_white, c_white, c_white, false);

    var _panel_x = 340;

    if (settings_index == 0) {
        draw_set_color(control_tab == 0 ? c_yellow : c_white);
        draw_text_transformed(_panel_x, 70, "MANDO", 0.7, 0.7, 0);
        draw_set_color(control_tab == 1 ? c_yellow : c_white);
        draw_text_transformed(_panel_x + 110, 70, "TECLADO", 0.7, 0.7, 0);

        if (control_tab == 0 && !gamepad_is_connected(pad_id)) {
            draw_set_color(c_red);
            draw_text_transformed(_panel_x, 95, "SIN MANDO", 0.6, 0.6, 0);
        }

        var _start_y = 140;
        var _y_offset = 35;

        for (var i = 0; i < array_length(control_acciones); i++) {
            var _y = _start_y + i * _y_offset;
            var _selected = (settings_focus == 1 && control_index == i);

            draw_set_color(_selected ? c_yellow : c_white);
            draw_text_transformed(_panel_x, _y, control_acciones[i], 0.7, 0.7, 0);

            if (listening_key && control_rebinding_index == i) {
                draw_set_color(c_red);
                draw_text_transformed(_panel_x + 150, _y, "...", 0.7, 0.7, 0);
            } else {
                if (control_tab == 1) {
                    draw_set_color(_selected ? c_yellow : c_white);
                    draw_text_transformed(_panel_x + 150, _y, get_key_label(get_key_action(i)), 0.7, 0.7, 0);
                } else {
                    draw_set_color(c_white);
                    var _const = get_pad_action(i);
                    var _spr_idx = get_pad_sprite_index(_const);
                    if (_spr_idx != -1) {
                        draw_sprite_ext(sprMandoButtons, _spr_idx, _panel_x + 195, _y + 7, 2, 2, 0, c_white, 1);
                    }
                }
            }
        }

        var _y_reset = _start_y + array_length(control_acciones) * _y_offset;
        var _y_back = _y_reset + _y_offset;

        draw_set_color((settings_focus == 1 && control_index == array_length(control_acciones)) ? c_yellow : c_white);
        draw_text_transformed(_panel_x, _y_reset, "RESETEAR", 0.7, 0.7, 0);

        draw_set_color((settings_focus == 1 && control_index == array_length(control_acciones) + 1) ? c_yellow : c_white);
        draw_text_transformed(_panel_x, _y_back, "VOLVER", 0.7, 0.7, 0);
    }
    else if (settings_index == 1) {
        var _master_col = (settings_focus == 2 && volume_index == 0) ? c_yellow : c_white;
        draw_set_color(_master_col);
        draw_text_transformed(_panel_x, 100, "MASTER: " + string(global.Master_Volume) + "%", 1, 1, 0);
        draw_set_color(c_dkgray); draw_rectangle(_panel_x, 130, _panel_x + 150, 150, false);
        draw_set_color(c_aqua); draw_rectangle(_panel_x, 130, _panel_x + (global.Master_Volume * 1.5), 150, false);

        var _sfx_col = (settings_focus == 2 && volume_index == 1) ? c_yellow : c_white;
        draw_set_color(_sfx_col);
        draw_text_transformed(_panel_x, 190, "SFX: " + string(global.SFX_Volume) + "%", 1, 1, 0);
        draw_set_color(c_dkgray); draw_rectangle(_panel_x, 220, _panel_x + 150, 240, false);
        draw_set_color(c_aqua); draw_rectangle(_panel_x, 220, _panel_x + (global.SFX_Volume * 1.5), 240, false);
    }
    else if (settings_index == 2) {
        draw_set_color(settings_focus == 3 ? c_yellow : c_white);
        var _lang_txt = (global.Language == 0) ? "SPANISH" : "ENGLISH";
        draw_text_transformed(_panel_x, 100, _lang_txt, 1, 1, 0);
    }
    else if (settings_index == 3) {
        draw_set_color(settings_focus == 4 ? c_yellow : c_white);
        draw_text_transformed(_panel_x, 100, (global.Fullscreen ? "ON" : "OFF"), 2, 2, 0);
    }
}

// ==========================================
// MENÚ LAN
// ==========================================
if (menu_state == "lan_menu") {
    draw_text_transformed(120, 40, "GAME LAN", 2, 2, 0);
    var _box_w = 300, _box_h = 200;
    var _box1_x = 160 - _box_w/2, _box1_y = 240 - _box_h/2;
    var _box2_x = 480 - _box_w/2, _box2_y = 240 - _box_h/2;
    
    draw_set_color(lan_index == 0 ? c_yellow : c_white);
    draw_rectangle(_box1_x, _box1_y, _box1_x + _box_w, _box1_y + _box_h, false);
    draw_set_color(c_black); draw_rectangle(_box1_x+1, _box1_y+1, _box1_x+_box_w-1, _box1_y+_box_h-1, false);
    draw_set_color(lan_index == 0 ? c_yellow : c_white);
    draw_text_transformed(_box1_x + 25, _box1_y + 10, "CREATE PARTY", 0.8, 0.8, 0);
	draw_sprite_ext(sprFireworkFaces,0,_box1_x + 150, _box1_y + 100,3,3,0,c_white,1);
    
    draw_set_color(lan_index == 1 ? c_yellow : c_white);
    draw_rectangle(_box2_x, _box2_y, _box2_x + _box_w, _box2_y + _box_h, false);
    draw_set_color(c_black); draw_rectangle(_box2_x+1, _box2_y+1, _box2_x+_box_w-1, _box2_y+_box_h-1, false);
    draw_set_color(lan_index == 1 ? c_yellow : c_white);
    draw_text_transformed(_box2_x + 40, _box2_y + 10, "JOIN PARTY", 0.8, 0.8, 0);
	draw_sprite_ext(sprFireworkFaces,1,_box2_x + 55, _box1_y + 100,3,3,0,c_white,1);
	draw_sprite_ext(sprFireworkFaces,2,_box2_x + 155, _box1_y + 100,3,3,0,c_white,1);
	draw_sprite_ext(sprFireworkFaces,3,_box2_x + 255, _box1_y + 100,3,3,0,c_white,1);
    
    draw_set_color(c_white); draw_text_transformed(320, 400, "Z: SELECT | X: BACK", 0.7, 0.7, 0);
}

// ==========================================
// NOTIFICACIÓN (Preguntar por IP)
// ==========================================
if (show_save_notification) {
    draw_set_alpha(0.7); draw_set_color(c_black); draw_rectangle(0, 0, 640, 480, false); draw_set_alpha(1);
    var _not_w = 400, _not_h = 150;
    var _not_x = 320 - _not_w/2, _not_y = 240 - _not_h/2;
    draw_set_color(c_black); draw_rectangle(_not_x, _not_y, _not_x + _not_w, _not_y + _not_h, false);
    draw_set_color(c_yellow); draw_rectangle(_not_x, _not_y, _not_x + _not_w, _not_y + _not_h, true);
    
    // Texto dinámico dependiendo del modo
    var _msg = (is_creating_host) ? "Tienes una IP de Host guardada." : "Tienes una IP de Join guardada.";
    var _ip_mostrar = (is_creating_host) ? global.Saved_Host_IP : global.Saved_Join_IP;
    var _port_mostrar = (is_creating_host) ? global.Saved_Host_Port : global.Saved_Join_Port;
    
    draw_set_color(c_white); draw_text_transformed(60, _not_y + 40, _msg, 0.7, 0.7, 0);
    draw_set_color(c_aqua); draw_text_transformed(60, _not_y + 80, "IP: " + _ip_mostrar + " | PORT: " + _port_mostrar, 0.7, 0.7, 0);
    draw_set_color(c_yellow); draw_text_transformed(60, _not_y + 120, "¿Usarla?", 0.8, 0.8, 0);
    draw_set_color(c_white); draw_text_transformed(_not_x + 80, _not_y + 140, "[Z] SI", 0.8, 0.8, 0);
    draw_text_transformed(_not_x + _not_w - 80, _not_y + 140, "[X] NO", 0.8, 0.8, 0);
}

// ==========================================
// PANTALLA IP (Candado + CONTINUE)
// ==========================================
if (menu_state == "lan_ip") {
    draw_set_color(c_white);
    if (is_creating_host) {
        draw_text_transformed(100, 40, "CREATE GAME", 2, 2, 0);
    } else {
        draw_text_transformed(100, 40, "JOIN GAME", 2, 2, 0);
    }
    
    var _ip_y = 220;
    var _port_y = 280;
    var _block_w = 30;
    var _block_h = 40;
    var _block_spacing = 4;
    var _dot_spacing = 12;
    
    draw_set_color(c_yellow);
    draw_text_transformed(30, _ip_y -15, "IP:", 1, 1, 0);
    
    var _current_x = 100;
    for (var i = 0; i < 15; i++) {
        draw_set_color((i == ip_cursor && !editing_port) ? c_yellow : c_white);
        draw_rectangle(_current_x, _ip_y - _block_h/2, _current_x + _block_w, _ip_y + _block_h/2, true);
        
        var _txt = "";
        if (ip_blocks[i] == 10) _txt = "N";
        else if (ip_blocks[i] == 11) _txt = ".";
        else _txt = string(ip_blocks[i]);
        
        draw_text_transformed(_current_x + _block_w/2 - 6, _ip_y - 6, _txt, 0.8, 0.8, 0);
        _current_x += _block_w + _block_spacing;
    }
    
    draw_set_color(c_yellow);
    draw_text_transformed(80, _port_y - 15, "PORT:", 1, 1, 0);
    
    _current_x = 220;
    for (var i = 0; i < 5; i++) {
        draw_set_color((i == port_cursor && editing_port) ? c_yellow : c_white);
        draw_rectangle(_current_x, _port_y - _block_h/2, _current_x + _block_w, _port_y + _block_h/2, true);
        
        var _txt = (port_blocks[i] == 10) ? "N" : string(port_blocks[i]);
        draw_text_transformed(_current_x + _block_w/2 - 6, _port_y - 6, _txt, 0.8, 0.8, 0);
        _current_x += _block_w + _block_spacing;
    }
    
    draw_set_color((port_cursor == 5 && editing_port) ? c_yellow : c_white);
    draw_text_transformed(400,440, "CONTINUE", 0.8, 0.8, 0);
}