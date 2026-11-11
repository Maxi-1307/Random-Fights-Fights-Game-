// =========================================================================
// oSwordBusterHit - Step
// =========================================================================
alpha -= 0.001;

if (alpha <= 0 || image_index >= sprite_get_number(sprite_index) - 1) {
    instance_destroy();
}