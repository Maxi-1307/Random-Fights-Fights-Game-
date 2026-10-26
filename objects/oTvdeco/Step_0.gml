if (instance_exists(oPlayer)) {
    
    // CONFIGURACIÓN DE RANGO: Distancia máxima en píxeles (horizontal) para que la TV te haga caso
    var _rango_maximo = 160; 
    
    // Calcular la distancia real entre la TV y el Jugador
    var _distancia_al_jugador = abs(oPlayer.x - x);

    // --- NUEVO FIX: SI EL JUGADOR SALE DEL RANGO, REGRESA A IDLE ---
    if (_distancia_al_jugador > _rango_maximo) {
        mirando_hacia = "centro";
        en_transicion = false;
        image_index = 0; // Se queda congelado en el frame 0 (estado normal)
    }
    // --- SI ESTÁ DENTRO DEL RANGO, ACTÚA NORMALMENTE ---
    else {
        
        // DETERMINAR LA DIRECCIÓN DEL JUGADOR REAL
        var _dir_jugador = "centro";
        if (oPlayer.x > x + 16)  _dir_jugador = "derecha";
        if (oPlayer.x < x - 16)  _dir_jugador = "izquierda";

        // --- CASO 1: SI LA TELE ESTÁ TOTALMENTE QUIETA ---
        if (!en_transicion) {
            
            // Si el jugador se mueve a la DERECHA
            if (_dir_jugador == "derecha" && mirando_hacia == "centro") {
                mirando_hacia = "derecha";
                en_transicion = true;
                image_index = 4; 
            }
            
            // Si el jugador se mueve a la IZQUIERDA
            else if (_dir_jugador == "izquierda" && mirando_hacia == "centro") {
                mirando_hacia = "izquierda";
                en_transicion = true;
                image_index = 1; 
            }
            
            // CAMBIO DIRECTO DE IZQUIERDA A DERECHA
            else if (_dir_jugador == "derecha" && mirando_hacia == "izquierda") {
                mirando_hacia = "derecha";
                en_transicion = true;
                image_index = 3; 
            }
            
            // CAMBIO DIRECTO DE DERECHA A IZQUIERDA
            else if (_dir_jugador == "izquierda" && mirando_hacia == "derecha") {
                mirando_hacia = "izquierda";
                en_transicion = true;
                image_index = 3; 
            }
            
            // Si el jugador regresa al centro exacto
            else if (_dir_jugador == "centro" && mirando_hacia != "centro") {
                mirando_hacia = "centro";
                image_index = 0; 
            }
        }
        
        // --- CASO 2: CONTROLAR EL FLUJO DE LAS ANIMACIONES ---
        else {
            image_index += 0.15; 
            
            if (mirando_hacia == "derecha") {
                if (image_index >= 5.9) {
                    image_index = 5; 
                    en_transicion = false; 
                }
            }
            else if (mirando_hacia == "izquierda") {
                if (image_index >= 3.0 && image_index < 4.0) {
                    image_index = 1; 
                }
                if (image_index >= 2.9 && image_index < 3.0) {
                    image_index = 2; 
                    en_transicion = false; 
                }
            }
        }
    }
}
