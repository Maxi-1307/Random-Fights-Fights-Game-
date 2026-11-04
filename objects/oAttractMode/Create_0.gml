// ==========================================
// ATTRACT MODE - CREATE
// ==========================================

// Fases del ciclo:
// 0 = Negro, 1 = Fade In (blanco), 2 = Recorrido, 3 = Fade Out (negro)
fase = 0;
timer = 0;

// Control del fade (1 = negro total, 0 = transparente)
alpha_fade = 1;
fade_color = c_black;

// Control de la cámara
camara_x = 640; // Empezamos a la derecha (fuera de la vista)
camara_y = 240; // Centro vertical
velocidad_camara = 2; // Píxeles por frame
tiempo_recorrido = 300; // 5 segundos a 60fps

// Variable para saber si ya terminó el ciclo
sala_actual = 0;
total_salas = 3; // Ajusta a cuántos fondos tengas