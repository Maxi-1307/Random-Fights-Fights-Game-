// Lógica del péndulo
swing_vel -= swing_angle * swing_gravedad;
swing_vel *= swing_friccion;
swing_angle += swing_vel;

// Asignamos el ángulo al sprite de la lámpara
image_angle = swing_angle;