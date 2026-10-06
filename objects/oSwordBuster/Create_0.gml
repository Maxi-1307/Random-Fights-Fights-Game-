// =========================================================================
// oSwordBuster - Create
// =========================================================================
dir        = 1;
spd        = 8;
damage     = 40;
paralisis  = 30;
owner_slot = -1;
owner_inst = noone;

depth      = -9000;
alarm[0]   = 120;

// --- TRAIL ---
trail_count    = 6;
trail_pos_x    = array_create(trail_count, x);
trail_pos_y    = array_create(trail_count, y);
trail_frame    = array_create(trail_count, 0);

trail_timer    = 0;
trail_interval = 3;

// --- Gracia de spawn (evita auto-colisión) ---
spawn_grace = 2;

// --- Flags ---
ya_impacto = false;