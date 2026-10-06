// =========================================================================
// oEffectText - Step
// =========================================================================
vida--;
if (vida < 30) {
    alpha -= 1 / 30;
}

if (vida <= 0 || alpha <= 0) {
    instance_destroy();
}
show_debug_message("Existe el EffectText");