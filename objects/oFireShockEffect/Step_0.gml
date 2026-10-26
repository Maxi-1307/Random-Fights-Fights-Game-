if (!instance_exists(target)) { instance_destroy(); exit; }

// 1. Paralizar al enemigo durante toda la animación
target.paralizado_timer = max(target.paralizado_timer, 2);
target.h_speed = 0;
target.v_speed = 0;

timer++;

// FASE 0: Temblor inicial (0 a 20 frames)
if (fase == 0 && timer >= 20) {
    fase = 1; timer = 0;
}
// FASE 1: 3 sprFire cubriéndolo (20 a 60 frames)
else if (fase == 1 && timer >= 40) {
    fase = 2; timer = 0;
}
// FASE 2: Los sprFireShock avanzan al frente (60 a 90 frames)
else if (fase == 2 && timer >= 30) {
    fase = 3; timer = 0;
    
    // EXPLOSIÓN POR DETRÁS
    // Creamos la explosión con un depth mayor (más al fondo) para que los fuegos queden encima
    var _exp = instance_create_layer(x, y,"Instances", oFireExplosionVisual); 
    if (instance_exists(_exp)) {
        _exp.sprite_index = fire_spr_explosion;
        _exp.image_xscale = 2; 
        _exp.image_yscale = 2;
    }
}
// FASE 3: Giran y se desvanecen (90 a 150 frames)
else if (fase == 3 && timer >= 60) {
    fase = 4; timer = 0;
    
    // Aplicar Quemadura (BURNT) al terminar la explosión
    if (instance_exists(oNetwork) && oNetwork.server_socket >= 0) {
        oNetwork.enviar_quemadura(target.player_index, fire_dano_quemadura, fire_duracion_quemadura, fire_frecuencia_tick);
    } else {
        target.quemadura_timer      = fire_duracion_quemadura;
        target.quemadura_tick_timer = fire_frecuencia_tick;
        target.quemadura_dano       = fire_dano_quemadura;
        target.quemadura_owner      = owner_slot;
    }

    // Crear el texto BURNT
    var _txt = instance_create_layer(target.x + 30, target.y - 20, "Instances", oBurntText);
    if (instance_exists(_txt)) { _txt.target = target; _txt.sprite_index = fire_spr_texto; }
    
    // Llamitas iniciales
    for (var i = 0; i < 6; i++) {
        var _ember = instance_create_layer(target.x + random_range(-30, 30), target.y - 40, "Instances", oFireShockEmber);
        if (instance_exists(_ember)) {
            _ember.h_speed = random_range(-2, 2);
            _ember.v_speed = random_range(1, 3);
        }
    }
}
// FASE 4: Fin
else if (fase == 4 && timer >= 30) {
    instance_destroy();
}