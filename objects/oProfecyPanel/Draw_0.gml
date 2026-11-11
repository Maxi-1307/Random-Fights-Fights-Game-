// 1. TAMAÑO DEL PANEL
var _w = sprite_get_width(spr_mask);
var _h = sprite_get_height(spr_mask);

// 2. CREAMOS LA SURFACE
if (!surface_exists(surf_profecy)) {
    surf_profecy = surface_create(_w, _h);
}

// 3. EMPEZAMOS A DIBUJAR EN LA SURFACE
surface_set_target(surf_profecy);
draw_clear_alpha(c_black, 0); 

gpu_set_scissor(0, 0, _w, _h);

// 4. DIBUJAMOS LAS OLAS (De arriba-derecha a abajo-izquierda)
// Usamos el operador módulo (%) para hacer un bucle infinito
var _wx = wave_offset_x mod _w;
var _wy = wave_offset_y mod _h;
var _wave_col = make_colour_rgb(0, 100, 255);

// Fondo base del panel
draw_set_color(make_colour_rgb(10, 20, 60));
draw_rectangle(0, 0, _w, _h, false);

// Dibujamos las olas en diagonal. 
// Para hacer el bucle, dibujamos la ola principal y luego las que "entran" por los bordes.
draw_sprite_ext(spr_waves, 0, _wx, _wy, 1, 1, 0, _wave_col, 0.8);
draw_sprite_ext(spr_waves, 0, _wx - _w, _wy, 1, 1, 0, _wave_col, 0.8);
draw_sprite_ext(spr_waves, 0, _wx, _wy - _h, 1, 1, 0, _wave_col, 0.8);
draw_sprite_ext(spr_waves, 0, _wx - _w, _wy - _h, 1, 1, 0, _wave_col, 0.8);

// 5. APLICAMOS LA MÁSCARA NEGRA (Centrada)
// Calculamos la posición para que el sprite quede centrado en la surface
var _mask_x = (_w / 2) - (sprite_get_width(spr_overlay) / 2);
var _mask_y = (_h / 2) - (sprite_get_height(spr_overlay) / 2);

gpu_set_blendmode(bm_dest_alpha); 
draw_sprite(spr_overlay, indice_panel, _mask_x, _mask_y); 
gpu_set_blendmode(bm_normal);

// 6. BRILLO (También centrado)
if (radio_glow > 0) {
    gpu_set_blendmode(bm_add);
    for (var _i = 0; _i < 3; _i++) {
        var _offset = sin(tiempo_onda * 2 + _i * 1.5) * 2; 
        var _color_brillo = make_colour_rgb(0, 150, 255); 
        draw_sprite_ext(spr_overlay, indice_panel, _mask_x + _offset, _mask_y + _offset, 1, 1, 0, _color_brillo, radio_glow * 0.4);
    }
    gpu_set_blendmode(bm_normal);
}

gpu_set_scissor(0, 0, display_get_gui_width(), display_get_gui_height());

surface_reset_target();

// 7. DIBUJAMOS EN PANTALLA EXACTAMENTE EN X, Y
draw_surface(surf_profecy, x, y);