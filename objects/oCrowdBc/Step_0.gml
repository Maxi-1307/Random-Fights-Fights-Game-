var _en_rango = false;
var _rango_vertical = 200;

if (instance_exists(oPlayer)) {
    var _centro_x = x;
    var _mitad_ancho = sprite_get_width(sprite_index) / 2;
    
    if (oPlayer.x >= _centro_x - _mitad_ancho && oPlayer.x <= _centro_x) {
        if (oPlayer.y >= y - _rango_vertical && oPlayer.y <= y + _rango_vertical) {
            _en_rango = true;
        }
    }
}

if (_en_rango) {
    mostrar = true;
    image_speed = 0; 

    offset_y_visual -= velocidad;
    if (offset_y_visual <= 0) {
        offset_y_visual = 0;
        image_speed = 1; 
    }
    
    if (!alarma_activa) {
        alarma_activa = true;
        alarm[2] = 60 * 2; // Iniciar el ciclo de 2 segundos
    }
} else {
    image_speed = 0; 

    offset_y_visual += velocidad;
    if (offset_y_visual >= 60) {
        offset_y_visual = 60;
        mostrar = false; 
    }
    
    alarma_activa = false;
    dibujar_flash = false;
    flash_frame = 0;
    alarm[2] = -1; 
}

// --- Lógica de animación del flash ---
if (dibujar_flash) {
    flash_frame += flash_speed;
    
    // Si la animación del flash termina, se detiene
    if (flash_frame >= sprite_get_number(sprTvFlash) - 1) {
        flash_frame = sprite_get_number(sprTvFlash) - 1;
        dibujar_flash = false; // Se desactiva hasta el próximo ciclo
    }
}