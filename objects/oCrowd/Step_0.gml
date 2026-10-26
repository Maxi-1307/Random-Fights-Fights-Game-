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
    // SORPRESA: Activar visualización y empezar a subir
    mostrar = true;
    image_speed = 0; // Animación detenida mientras sube

    // Subida fluida
    offset_y_visual -= velocidad;
    
    // Si llega o pasa de 0, se detiene exactamente en 0
    if (offset_y_visual <= 0) {
        offset_y_visual = 0;
        image_speed = 1; // <--- Animación se reanuda al terminar de subir
		if(!audio_is_playing(sfxCrowd)){
			audio_play_sound(sfxCrowd,1,false);
		}
    }
} else {
    // BAJADA: Bajar suavemente
    image_speed = 0; // Animación detenida mientras baja

    // Bajada fluida
    offset_y_visual += velocidad;
    
    // Cuando termine de bajar (llegue o pase de 60), DESAPARECER
    if (offset_y_visual >= 60) {
        offset_y_visual = 60;
        mostrar = false; // <--- Desaparece cuando termina de bajar
    }
}