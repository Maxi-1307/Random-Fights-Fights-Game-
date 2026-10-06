// =========================================================================
// oVSlashHit - Step
// =========================================================================

// Desvanecer solo en la segunda mitad
if (vida > 30) {
    vida--;
} else {
    vida--;
    alpha -= 1 / 30;
}

if (vida <= 0 || alpha <= 0) {
    instance_destroy();
}