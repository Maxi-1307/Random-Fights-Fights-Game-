sistema_pirotecnia = part_system_create();
part_system_depth(sistema_pirotecnia, 100);

// --- PARTÍCULA PARA EL RASTRO (Humo o chispa que cae) ---
part_rastro = part_type_create();
part_type_shape(part_rastro, pt_shape_square);
part_type_size(part_rastro, 0.1, 0.2, 0, 0);
part_type_alpha2(part_rastro, 1.0, 0.0);
part_type_life(part_rastro, 20, 40); // Vida corta para el rastro
part_type_gravity(part_rastro, 0.3, 270); // Caen por la gravedad
part_type_color1(part_rastro, c_white);

// --- PARTÍCULA PARA LA EXPLOSIÓN (La que forma la cara) ---
part_explosion = part_type_create();
part_type_shape(part_explosion, pt_shape_square);
part_type_size(part_explosion, 0.5, 0.8, 0, 0); // Píxeles más grandes para la cara
part_type_alpha2(part_explosion, 1.0, 0.0);
part_type_life(part_explosion, 60, 90); // Duran un poco más para ver la cara
part_type_gravity(part_explosion, 0.0, 270); // Flotan
part_type_speed(part_explosion, 0, 0, 0, 0); // Quietas al inicio

alarm[0] = 60;