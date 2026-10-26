var _cam_x = camera_get_view_x(view_camera[0]);
var _cam_y = camera_get_view_y(view_camera[0]);
var _ancho  = 320; 
var _alto   = 240; 

// 1. FONDO OSCURO BASE
draw_set_color(make_color_rgb(11, 4, 23)); 
draw_rectangle(_cam_x, _cam_y, _cam_x + _ancho, _cam_y + _alto, false);

// --- CONFIGURACIÓN ---
var _color_neon = make_color_rgb(0, 255, 150); 
draw_set_color(_color_neon);
draw_set_alpha(1.0);

// Coordenadas de la Room
var _fuga_x_global = 640; 
var _piso_global_y = 960; 
var _techo_global_y = -400; 

// =========================================================================
// 2. LÍNEAS HORIZONTALES (Dibujadas desde el arreglo)
// =========================================================================
for (var i = 0; i < array_length(lineas_h); i++) {
    var _ly = lineas_h[i];
    
    // Solo dibujar si está en pantalla
    if (_ly >= _cam_y - 10 && _ly <= _cam_y + _alto + 10) {
        draw_line_width_color(_cam_x, _ly, _cam_x + _ancho, _ly, 1, _color_neon, _color_neon);
    }
}

// =========================================================================
// 3. LÍNEAS DIAGONALES EN ABANICO (Punto de fuga / Ojo de pez)
// =========================================================================
var _total_lineas = 48; 
var _separacion_base = 36; 

for (var i = -_total_lineas/2; i <= _total_lineas/2; i++) {
    
    var _base_x = _fuga_x_global + (i * _separacion_base);
    var _pasos_curva = 20; 
    var _segmento_alto = (_piso_global_y - _techo_global_y) / _pasos_curva;
    
    var _prev_x = _base_x;
    var _prev_y = _piso_global_y;
    
    draw_primitive_begin(pr_linestrip);
    draw_vertex(_prev_x, _prev_y);
    
    for (var k = 1; k <= _pasos_curva; k++) {
        var _curr_y = _piso_global_y - (k * _segmento_alto);
        var _proporcion_y = (_piso_global_y - _curr_y) / (_piso_global_y - _techo_global_y);
        
        // Curva extrema
        var _factor_curva = power(_proporcion_y, 4.0); 
        
        var _distancia_al_centro = _base_x - _fuga_x_global;
        var _cur_x = _fuga_x_global + _distancia_al_centro + (_distancia_al_centro * _factor_curva * 5.0);
        
        draw_vertex(_cur_x, _curr_y);
        
        _prev_x = _cur_x;
        _prev_y = _curr_y;
    }
    draw_primitive_end();
}

draw_set_alpha(1.0);