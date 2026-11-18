// =========================================================================
// oShield - Draw
// =========================================================================

if (flash_timer > 0 && (flash_timer div 3) mod 2 == 0) {
    gpu_set_fog(true, c_white, 0, 1);
    draw_self();
    gpu_set_fog(false, c_white, 0, 1);
} else {
    draw_self();
}
