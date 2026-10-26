x += dir * spd;

var _hit = instance_place(x, y, oRival); // o el objeto que corresponda
if (instance_exists(_hit)) {
    var _efecto = instance_create_layer(_hit.x, _hit.y, "Instances", oFireShockEffect);
    if (instance_exists(_efecto)) {
        _efecto.target       = _hit;
        _efecto.owner_slot   = owner_slot;
        _efecto.dano_inicial = damage;

        // Pasar datos de quemadura al efecto
        _efecto.fire_dano_quemadura     = fire_dano_quemadura;
        _efecto.fire_duracion_quemadura = fire_duracion_quemadura;
        _efecto.fire_frecuencia_tick    = fire_frecuencia_tick;
        _efecto.fire_spr_texto          = fire_spr_texto;
        _efecto.fire_spr_explosion      = fire_spr_explosion;
        _efecto.fire_spr_flama          = fire_spr_flama;
        _efecto.fire_spr_flama_shock    = fire_spr_flama_shock;
    }
    instance_destroy();
}