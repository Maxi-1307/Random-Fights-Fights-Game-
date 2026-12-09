// ==========================================
// oGameRuler - CREATE
// ==========================================
combate_terminado = false;
ganador_slot = -1;
ganador_nombre = "";
ganador_es_host = false;

// Temporizador para la transición
fin_timer = 0;
tiempo_victoria = 300; // 5 segundos a 60 FPS (puedes cambiarlo)

// Confetti (partículas)
confetti = [];
for (var i = 0; i < 60; i++) {
    array_push(confetti, {
        x: random_range(0, room_width),
        y: random_range(-room_height, 0),
        vx: random_range(-2, 2),
        vy: random_range(2, 6),
        color: make_colour_hsv(random(255), 255, 255),
        size: random_range(3, 8),
        life: 180
    });
}

// SFX (si existe)
sfx_victory = audio_exists(sfxVictory) ? sfxVictory : -1;

// Fade circular
fade_radius = 0;
fade_active = false;