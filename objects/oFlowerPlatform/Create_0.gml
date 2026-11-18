// ==========================================
// oPlataformaPeso - CREATE
// ==========================================
// Posición original (para volver a ella)
y_original = y;

// Peso de la plataforma (qué tanto baja)
peso_max = 10;       // Píxeles que baja como máximo
peso_actual = 0;     // Peso acumulado (se va interpolando)
velocidad_bajada = 0.2;  // Qué tan rápido baja
velocidad_subida = 0.1;  // Qué tan rápido vuelve

// Variables de control
jugador_encima = false;
jugadores_encima = 0; // Contar cuántos jugadores hay encima