draw_self();
// --- DIBUJAR PÉTALOS EN TORBELLINO ---
if (sprite_exists(sprPetals)) {
    for (var i = 0; i < petalos_count; i++) {
        // Convertir ángulo + radio + altura en posición de pantalla
        var _t = petalos_altura[i] / torbellino_altura_max;
        var _radio_actual = petalos_radio[i] * (0.3 + 0.7 * _t);

        var _px = x + lengthdir_x(_radio_actual, petalos_angulo[i]);
        var _py = y - petalos_altura[i]; // Sube en Y negativa (hacia arriba)

        // Rotación del pétalo según su ángulo
        var _rot = petalos_angulo[i];

        // Alpha: se desvanece suavemente al subir (opcional)
        var _alpha = petalos_alpha[i] * (1 - _t * 0.5);

        draw_sprite_ext(
            sprPetals,
            petalos_frame[i],
            _px, _py,
            1, 1,
            _rot,
            c_white,
            _alpha
        );
    }
}