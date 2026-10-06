// =========================================================================
// oHealParticle - Step
// =========================================================================
x += spd_x;
y += spd_y;

spd_y *= 0.96;

alpha -= 1 / vida;

// Cambiar frame aleatoriamente para dar sensación de brillo
if (irandom(6) == 0) {
    image_index = irandom(7);
}

if (alpha <= 0) {
    instance_destroy();
}