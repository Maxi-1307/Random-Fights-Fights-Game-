// ==========================================
// oCamera - DRAW GUI
// ==========================================

// ---------- DEBUG ----------
if (debug_camara) {
    var _txt = "";
    var _num = instance_number(oPlayer);
    var _local = noone;
    for (var _i = 0; _i < _num; _i++) {
        var _inst = instance_find(oPlayer, _i);
        if (instance_exists(_inst) && variable_instance_exists(_inst, "player_index") && _inst.player_index == 1) {
            _local = _inst; break;
        }
    }
    if (instance_exists(_local)) {
        var _muerto  = variable_instance_exists(_local, "estado_muerte") ? _local.estado_muerte : false;
        var _vidas   = variable_instance_exists(_local, "vidas") ? _local.vidas : -1;
        var _visible = variable_instance_exists(_local, "visible") ? _local.visible : false;
        _txt = "P1 -> Vidas: " + string(_vidas)
             + " | Muerto: " + string(_muerto)
             + " | Visible: " + string(_visible)
             + " | Espectador: " + string(espectador_modo)
             + " | Target: " + string(espectador_target_id);
    } else {
        _txt = "P1 -> (no existe) | Espectador: " + string(espectador_modo);
    }
    draw_set_color(c_white);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_font(-1);
    draw_text(10, 10, _txt);
}

// ---------- HUD ESPECTADOR ----------
if (!variable_instance_exists(id, "espectador_modo") || !espectador_modo) exit;

var _vivos_draw = [];
var _num = instance_number(oPlayer);
for (var _i = 0; _i < _num; _i++) {
    var _inst = instance_find(oPlayer, _i);
    if (instance_exists(_inst)) {
        var _muerto = variable_instance_exists(_inst, "estado_muerte") ? _inst.estado_muerte : false;
        if (!_muerto) array_push(_vivos_draw, _inst);
    }
}
_num = instance_number(oRival);
for (var _i = 0; _i < _num; _i++) {
    var _inst = instance_find(oRival, _i);
    if (instance_exists(_inst)) {
        var _muerto = variable_instance_exists(_inst, "estado_muerte") ? _inst.estado_muerte : false;
        if (!_muerto) array_push(_vivos_draw, _inst);
    }
}

draw_set_alpha(0.6);
draw_set_color(c_black);
draw_rectangle(0, 0, display_get_gui_width(), 64, false);
draw_set_alpha(1);

var _nombre_target = "???";
if (instance_exists(espectador_target_id)) {
    var _chars = ["Kris", "Susie", "Ralsei", "Noelle", "Flowery"];
    var _cid = variable_instance_exists(espectador_target_id, "character_id") ? espectador_target_id.character_id : -1;
    if (_cid >= 0 && _cid < array_length(_chars)) {
        _nombre_target = _chars[_cid];
    } else {
        _nombre_target = "Jugador " + string(espectador_target_id.player_index);
    }
}

draw_set_color(c_white);
draw_set_halign(fa_center);
draw_set_valign(fa_top);
draw_set_font(-1);

var _cx = display_get_gui_width() / 2;
draw_text(_cx, 6,  "MODO ESPECTADOR");
draw_text(_cx, 26, "Viendo: " + _nombre_target + "  (" + string(espectador_indice + 1) + "/" + string(array_length(_vivos_draw)) + ")");

if (array_length(_vivos_draw) > 1) {
    draw_set_color(c_yellow);
    draw_text(_cx - 180, 26, "<-");
    draw_text(_cx + 180, 26, "->");
    draw_set_color(c_white);
    draw_text(_cx, 46, "Izquierda / Derecha para cambiar de jugador");
}

draw_set_halign(fa_left);
draw_set_valign(fa_top);
// ==========================================
// PANTALLA DE VICTORIA
// ==========================================
if (variable_global_exists("combate_terminado") && global.combate_terminado) {
    var _nombre = "???";
    with (oPlayer) {
        if (player_index == global.ganador_slot) {
            _nombre = datos_personaje.nombre;
        }
    }
    with (oRival) {
        if (player_index == global.ganador_slot) {
            _nombre = datos_personaje.nombre;
        }
    }

    if (instance_exists(oGameRuler)) {
        for (var i = 0; i < array_length(oGameRuler.confetti); i++) {
            var c = oGameRuler.confetti[i];
            draw_set_color(c.color);
            draw_rectangle(c.x, c.y, c.x + c.size, c.y + c.size * 0.6, false);
        }
    }

    draw_set_alpha(0.5);
    draw_set_color(c_black);
    draw_rectangle(0, 0, display_get_gui_width(), display_get_gui_height(), false);
    draw_set_alpha(1);

    draw_set_color(c_white);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_set_font(NumericFont);

    var _cx = display_get_gui_width() / 2;
    var _cy = display_get_gui_height() / 2;

    draw_text_transformed(_cx, _cy - 40, string_upper(_nombre) + " " +  "WINS!", 1, 1, 0);

    if (instance_exists(oGameRuler) && oGameRuler.fade_radius > 0) {
        draw_set_alpha(0.8);
        draw_set_color(c_black);
        draw_circle(_cx, _cy, oGameRuler.fade_radius, false);
        draw_set_alpha(1);
    }

    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
}