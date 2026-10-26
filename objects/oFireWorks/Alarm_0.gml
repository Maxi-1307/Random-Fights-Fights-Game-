var _fuga_x_global = 640; 
var _piso_global_y = 960;

var _spawn_x = _fuga_x_global + random_range(-120, 120);
var _misil = instance_create_depth(_spawn_x, _piso_global_y, 90, obj_misil_fuego);

var _lista = ["kris", "susie", "ralsei"];
_misil.personaje = _lista[irandom(2)];
_misil.altura_explosion = random_range(280, 420);
_misil.sistema_ref = sistema_pirotecnia;
_misil.part_rastro_ref = part_rastro;
_misil.part_explosion_ref = part_explosion;

alarm[0] = 60 * random_range(2, 4);