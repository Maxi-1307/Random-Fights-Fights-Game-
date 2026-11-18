// ==========================================
// oPlataformaPeso - STEP
// ==========================================
// --- DETECTAR JUGADORES/RIVALES ENCIMA ---
jugadores_encima = 0;

// Comprobar oPlayer
with (oPlayer) {
    // Si el jugador está justo encima de la plataforma
    if (place_meeting(x, y + 1, other.id) || 
        (x >= other.bbox_left && x <= other.bbox_right && 
         y + 1 >= other.bbox_top && y + 1 <= other.bbox_bottom)) {
        other.jugadores_encima++;
    }
}

// Comprobar oRival
with (oRival) {
    if (place_meeting(x, y + 1, other.id) || 
        (x >= other.bbox_left && x <= other.bbox_right && 
         y + 1 >= other.bbox_top && y + 1 <= other.bbox_bottom)) {
        other.jugadores_encima++;
    }
}

// --- CALCULAR PESO ---
if (jugadores_encima > 0) {
    // Si hay alguien encima, bajar
    peso_actual = lerp(peso_actual, peso_max, velocidad_bajada);
} else {
    // Si no hay nadie, subir de vuelta
    peso_actual = lerp(peso_actual, 0, velocidad_subida);
}

// --- MOVER LA PLATAFORMA ---
y = y_original + peso_actual;