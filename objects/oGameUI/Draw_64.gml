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

// Márgenes del nine slice (left + right) para calcular el ancho mínimo
var _hp_min_w = 21 + 18;
var _mp_min_w = 21 + 15;

for (var i = 0; i < _n; i++) {
    if (i >= 4) break;

    var _ent = ds_list_find_value(_jugadores, i);
    if (!instance_exists(_ent)) continue;

    var _frame_x = _frames[i].x;
    var _frame_y = _frames[i].y;
    var _fill_x  = _frame_x + _off_hx;
    var _fill_y  = _frame_y + _off_hy;

    var _hp     = _ent.hp;
    var _max_hp = variable_instance_exists(_ent, "max_hp") ? _ent.max_hp : _ent.max_hp;
    var _mp     = variable_instance_exists(_ent, "mp")     ? _ent.mp     : 0;
    var _max_mp = variable_instance_exists(_ent, "max_mp") ? _ent.max_mp : 100;

    var _hp_pct = clamp(_hp / _max_hp, 0, 1);
    var _mp_pct = clamp(_mp / _max_mp, 0, 1);

    var _hud_color = obtener_datos_personaje(_ent.character_id).color_prueba;

    // Ancho actual en píxeles del sprite original
    var _hp_w = max(_hp_min_w, round(_hp_base_w * _hp_pct));
    var _mp_w = max(_mp_min_w, round(_mp_base_w * _mp_pct));

    // Escala X resultante (con la escala base ya aplicada)
    var _hp_xscale = (_hp_w / _hp_base_w) * _frame_sc;
    var _mp_xscale = (_mp_w / _mp_base_w) * _frame_sc;

    // 1. Fondo (sprHealthBar frame 1)
    draw_sprite_ext(sprHealthBar, 1, _frame_x, _frame_y, _frame_sc, _frame_sc, 0, c_white, 1);

    // 2. Relleno HP — solo se modifica la escala X
    if (_hp_pct > 0) {
        draw_sprite_ext(sprHealthBarFullHP, 0,
            _fill_x + 30, _fill_y + 50,
            _hp_xscale, _frame_sc,
            0, _hud_color, 1);
    }

    // 3. Relleno MP — solo se modifica la escala X
    if (_mp_pct > 0) {
        draw_sprite_ext(sprHealthBarFullMP, 0,
            _fill_x + 30, _fill_y + 50,
            _mp_xscale, _frame_sc,
            0, c_white, 1);
    }

    // 4. Marco (sprHealthBar frame 2)
    draw_sprite_ext(sprHealthBar, 2, _frame_x, _frame_y, _frame_sc, _frame_sc, 0, c_white, 1);
}

ds_list_destroy(_jugadores);