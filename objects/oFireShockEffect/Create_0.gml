target = noone;
owner_slot = 0;
dano_inicial = 0;
timer = 0;
fase = 0;
depth = -1000; // El efecto va por delante de todo

// Datos de quemadura (los pasas desde el proyectil)
fire_dano_quemadura     = 5;
fire_duracion_quemadura = 180;
fire_frecuencia_tick    = 60;
fire_spr_texto          = sprTextBurnt;
fire_spr_explosion      = sprExplosion;
fire_spr_flama          = sprFire;
fire_spr_flama_shock    = sprFireShock;

// Aplicar daño inicial inmediato (el proyectil)
if (instance_exists(target)) {
    var _dir = sign(target.x - x);
    if (_dir == 0) _dir = 1;
    target.recibir_dano(dano_inicial, _dir, 8);
}