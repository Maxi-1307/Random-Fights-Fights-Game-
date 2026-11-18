// ==========================================
// oAttackEffect - STEP
// ==========================================
if (sigue_rival && instance_exists(target)) {
    x = target.x;
    y = target.y - 20;
}

// Desvanecimiento
alpha = max(0, alpha - fade_speed);

// Si el alpha llega a 0 o la animación termina, destruir
if (alpha <= 0 || image_index >= sprite_get_number(sprite_index) - 1) {
    instance_destroy();
    exit;
}

timer--;
if (timer <= 0) {
    instance_destroy();
    exit;
}