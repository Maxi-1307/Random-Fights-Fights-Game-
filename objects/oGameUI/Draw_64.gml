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
    var _max_hp = variable_instance_exists(_ent, "max_hp") ? _ent.max_hp : _ent.max_hp;
    var _mp     = variable_instance_exists(_ent, "mp")     ? _ent.mp     : 0;
    var _max_mp = variable_instance_exists(_ent, "max_mp") ? _ent.max_mp : 100;

    var _hp_pct = clamp(_hp / _max_hp, 0, 1);
    var _mp_pct = clamp(_mp / _max_mp, 0, 1);

    var _hud_color = obtener_datos_personaje(_ent.character_id).color_prueba;

    // Fondo (sprHealthBar frame 1)
    draw_sprite_ext(sprHealthBar, 1, _frame_x, _frame_y, _frame_sc, _frame_sc, 0, c_white, 1);

    // Relleno HP
    if (_hp_pct > 0) {
        // Calculamos la escala
        var _hp_xscale = _hp_pct * _frame_sc;
        
        // Calculamos la diferencia de ancho para anclar el sprite al borde izquierdo.
        // Si el sprite se encoge, debemos moverlo hacia la derecha para que la izquierda no se mueva.
        // 148 es el offset original que tenías + (_hp_base_w * _frame_sc - _hp_base_w * _hp_xscale) para compensar el centro.
        // PERO como usas Nine Slice, GameMaker maneja los bordes automáticamente. 
        // La mejor forma de anclar en 9-slice es escalar y empujar la X.
        
        var _hp_offset_x = (148 + _hp_base_w - (_hp_base_w * _hp_pct)) / 2; 
        // Nota: 148 era tu offset original, ajusta si es necesario.
        
        draw_sprite_ext(sprHealthBarFullHP, 0,
            _fill_x + _hp_offset_x, _fill_y + 51,
            _hp_xscale, _frame_sc,
            0, _hud_color, 1);
    }

    // Relleno MP
    if (_mp_pct > 0) {
        var _mp_xscale = (_mp_pct * _frame_sc) - 0.5; // Restamos 0.5 por tu ajuste
        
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