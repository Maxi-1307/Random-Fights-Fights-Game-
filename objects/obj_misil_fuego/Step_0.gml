// Rastro del misil
if (sistema_ref != noone && part_rastro_ref != noone) {
    // Generamos 1 partícula por frame. Como la partícula tiene gravedad,
    // se quedará cayendo mientras el misil sube, creando el rastro.
    part_particles_create(sistema_ref, x, y, part_rastro_ref, 1);
}

// Detonación
if (y <= altura_explosion) {
    var _exp = instance_create_depth(x, y, depth, obj_explosion_rostro);
	audio_play_sound(sfxFireworkExplode,1,false);
    _exp.personaje = personaje;
    _exp.sistema_ref = sistema_ref;
    _exp.part_explosion_ref = part_explosion_ref;
    instance_destroy();
}