// ==========================================
// LÓGICA DEL CICLO DE FONDO
// ==========================================
switch (fase) {
    case 0: // Pantalla en Negro (espera)
        alpha_fade = 1;
        fade_color = c_black;
        timer++;
        if (timer > 30) { // 0.5 segundos en negro
            fase = 1;
            timer = 0;
            camara_x = 640; // Reiniciar cámara al inicio de la sala
        }
        break;
        
    case 1: // Fade In (de Negro a Transparente)
        alpha_fade -= 0.02;
        if (alpha_fade <= 0) {
            alpha_fade = 0;
            fase = 2; // Empezar recorrido
            timer = 0;
        }
        break;
        
    case 2: // Recorrido (Mover la cámara de derecha a izquierda)
        camara_x -= velocidad_camara;
        timer++;
        
        // Si la cámara se sale de la "sala" (X < 0) o termina el tiempo
        if (camara_x < 0 || timer >= tiempo_recorrido) {
            fase = 3; // Empezar fade out
            timer = 0;
        }
        break;
        
    case 3: // Fade Out (de Transparente a Negro)
        alpha_fade += 0.02;
        if (alpha_fade >= 1) {
            alpha_fade = 1;
            fase = 0; // Volver a negro
            timer = 0;
            
            // Al estar en negro, hacemos el "cambio de sala"
            sala_actual = (sala_actual + 1) mod total_salas;
            
            // Teletransportar los objetos de fondo a la derecha para simular un mapa nuevo
            // Asegúrate de que todos tus objetos de fondo compartan un padre (ej. oFondoObjeto)
            // o tengan una etiqueta común.
            with (oFondoObjeto) { // <-- CAMBIA ESTO por el nombre de tu objeto padre de fondo
                x += 640; // Mover a la derecha (ajusta según el ancho de tu sala)
            }
        }
        break;
}

// ==========================================
// APLICAR LA CÁMARA AL JUEGO
// ==========================================
if (view_camera[0] != -1) {
    camera_set_view_pos(view_camera[0], camara_x, camara_y);
}