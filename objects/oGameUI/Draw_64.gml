// =========================================================================
// oGameUI - Draw GUI
// =========================================================================
var _frame_sc = 3;

var _off_hx = 7   - 155;
var _off_hy = 8.7 - 60;

var _frames = [
    { x: 155, y: 60  },
    { x: 480, y: 60  },
    { x: 155, y: 420 },
    { x: 480, y: 420 }
];

var _jugadores = ds_list_create();

if (instance_exists(oPlayer)) ds_list_add(_jugadores, oPlayer);

var _num_rivales = instance_number(oRival);
for (var i = 0; i < _num_rivales; i++) {
    var _inst = instance_find(oRival, i);
    if (instance_exists(_inst)) ds_list_add(_jugadores, _inst);
}

var _n = ds_list_size(_jugadores);
for (var i = 0; i < _n - 1; i++) {
    for (var j = 0; j < _n - 1 - i; j++) {
        var _a = ds_list_find_value(_jugadores, j);
        var _b = ds_list_find_value(_jugadores, j + 1);
        if (_a.player_index > _b.player_index) {
            ds_list_replace(_jugadores, j, _b);
            ds_list_replace(_jugadores, j + 1, _a);
        }
    }
}

// Ancho base de los sprites
var _hp_base_w = sprite_get_width(sprHealthBarFullHP);
var _mp_base_w = sprite_get_width(sprHealthBarFullMP);

for (var i = 0; i < _n; i++) {
    if (i >= 4) break;

    var _ent = ds_list_find_value(_jugadores, i);
    if (!instance_exists(_ent)) continue;

    var _frame_x = _frames[i].x;
    var _frame_y = _frames[i].y;
    var _fill_x  = _frame_x + _off_hx;
    var _fill_y  = _frame_y + _off_hy;

    var _hp     = _ent.hp;
    var _max_hp = variable_instance_exists(_ent, "max_hp") ? _ent.max_hp : 100;
    var _mp     = variable_instance_exists(_ent, "mp")     ? _ent.mp     : 0;
    var _max_mp = variable_instance_exists(_ent, "max_mp") ? _ent.max_mp : 100;

    var _hp_pct = clamp(_hp / _max_hp, 0, 1);
    var _mp_pct = clamp(_mp / _max_mp, 0, 1);

    // Comprobación de seguridad: Verificar que el character_id sea válido (0 a 4)
    var _char_id = _ent.character_id;
    var _hud_color = c_white; // Color por defecto si algo falla

    if (_char_id >= 0 && _char_id <= 4) {
        var _datos_char = obtener_datos_personaje(_char_id);
        if (_datos_char != noone && variable_struct_exists(_datos_char, "color_prueba")) {
            _hud_color = _datos_char.color_prueba;
        }
    }

    // Fondo (sprHealthBar frame 1)
    draw_sprite_ext(sprHealthBar, 1, _frame_x, _frame_y, _frame_sc, _frame_sc, 0, c_white, 1);

    // Relleno HP
    if (_hp_pct > 0) {
        var _hp_xscale = _hp_pct * _frame_sc;
        var _hp_offset_x = (148 + _hp_base_w - (_hp_base_w * _hp_pct)) / 2; 
        
        draw_sprite_ext(sprHealthBarFullHP, 0,
            _fill_x + _hp_offset_x, _fill_y + 51,
            _hp_xscale, _frame_sc,
            0, _hud_color, 1);
    }

    // Relleno MP
    if (_mp_pct > 0) {
        var _mp_xscale = (_mp_pct * _frame_sc) - 0.5;
        var _mp_offset_x = (170 + _mp_base_w - (_mp_base_w * _mp_pct)) / 2;
        
        draw_sprite_ext(sprHealthBarFullMP, 0,
            _fill_x + _mp_offset_x, _fill_y + 102,
            _mp_xscale, _frame_sc,
            0, c_white, 1);
    }

    // Marco (sprHealthBar frame 2)
    draw_sprite_ext(sprHealthBar, 2, _frame_x, _frame_y, _frame_sc, _frame_sc, 0, c_white, 1);
}

ds_list_destroy(_jugadores);