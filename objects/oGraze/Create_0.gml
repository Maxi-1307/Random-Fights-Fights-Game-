// =========================================================================
// oGraze - Create
// =========================================================================
owner_slot      = -1;      // slot del jugador dueño
owner_instance  = noone;   // referencia directa al oPlayer/oRival
owner_is_player = true;    // true = pegado a oPlayer, false = pegado a oRival

graze_mp_reward = 4;
graze_cooldown  = 0;
cooldown_max    = 30;

flash_timer     = 0;
flash_max       = 12;

ya_grazeando    = false;

depth = -9000;   // por debajo del proyectil (-10000) pero encima de jugadores
ultimo_atacante_id = noone;