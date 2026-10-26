v_speed += 0.3; // Gravedad
x += h_speed;

// Comprobar si va a chocar con el piso (usando los objetos reales de tu juego)
if (place_meeting(x, y + v_speed, oFloor) || place_meeting(x, y + v_speed, oTvPlatform)) {
    // Si va a chocar, la bajamos frame por frame hasta que toque exactamente el piso
    while (!place_meeting(x, y + sign(v_speed), oFloor) && !place_meeting(x, y + sign(v_speed), oTvPlatform)) {
        y += sign(v_speed);
    }
    v_speed = 0;
    h_speed = 0;
    image_speed = 0; // Se apaga la animación, se queda quieta quemándose
} else {
    // Si no hay piso, sigue cayendo
    y += v_speed;
}

vida--;
if (vida <= 0) instance_destroy();