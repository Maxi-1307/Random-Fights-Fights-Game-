// =========================================================================
// oShield - Create
// =========================================================================

owner_slot = -1;
owner_inst = noone;

hp_max = 50;
hp     = hp_max;

dir_x = 1;
image_xscale = dir_x;

es_host = false;

depth = -100;

flash_timer = 0;

// Animación: se reproduce 0 → último, luego se queda ahí
image_speed = 1;
image_index = 0;
animacion_terminada = false;

// Sonido al recibir daño
sfx_shield_hurt = sfxHurt;   // <-- crea este sfx o usa uno existente