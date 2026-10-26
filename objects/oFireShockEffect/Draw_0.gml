if (!instance_exists(target)) exit;

// --- CORRECCIÓN DE POSICIÓN ---
// Usamos target.x, pero elevamos un poco la Y para que no se dibuje en los pies.
var _cx = target.x;
var _cy = target.y - 30; // <-- Ajusta este "30" si necesitas subirlo o bajarlo más

// --- EXPLOSIÓN (Se dibuja primero para que quede DETRÁS) ---
if (fase == 3 || fase == 4) {
    var _alpha_exp = 1;
    if (fase == 3) {
        // Aparece de golpe y dura los 60 frames de la fase
        _alpha_exp = 1; 
    } else if (fase == 4) {
        // Se desvanece en los últimos 30 frames
        _alpha_exp = 1 - (timer / 30); 
    }
    
    // Dibujamos la explosión escalada x2 o x1.5 para que sea grande
    draw_sprite_ext(fire_spr_explosion, 0, _cx, _cy, 1.5, 1.5, 0, c_white, max(0, _alpha_exp));
}

// --- FUEGOS (Se dibujan después para que queden ENCIMA) ---

// FASE 1: 3 Sprite Fire cubriéndolo (forma de flor)
if (fase == 1) {
    var _cantidad = floor(timer / 13) + 1;
    if (_cantidad > 3) _cantidad = 3;
    
    // Posiciones relativas al centro (_cx, _cy)
    var _pos = [ [0, -20], [-25, 15], [25, 15] ];
    for (var i = 0; i < _cantidad; i++) {
        draw_sprite_ext(fire_spr_flama, 0, _cx + _pos[i][0], _cy + _pos[i][1], 1, 1, 0, c_white, 1);
    }
}

// FASE 2, 3 y 4: Los 12 Sprite FireShock
if (fase >= 2) {
    // Posiciones exactas de la "flor" (12 fuegos) alrededor del centro
    var _pos_fuego = [
        [0, -45], [25, -35], [45, 0], [35, 30], 
        [20, 50], [0, 55], [-20, 50], [-35, 30], 
        [-45, 0], [-25, -35], [0, -75], [0, -15] 
    ];
    
    var _dist_extra = 0;
    if (fase == 2) _dist_extra = (timer / 30) * 20; // Avanzan hacia afuera
    if (fase >= 3) _dist_extra = 20; // Se quedan afuera
    
    var _alpha = 1;
    if (fase == 3) _alpha = 1 - (timer / 60); // Se desvanecen
    if (fase == 4) _alpha = 0; 
    
    if (_alpha > 0) {
        for (var i = 0; i < array_length(_pos_fuego); i++) {
            var _px = _pos_fuego[i][0];
            var _py = _pos_fuego[i][1];
            
            // Dirección hacia afuera desde el centro
            var _dir_ang = point_direction(0, 0, _px, _py);
            var _fx = _cx + _px + lengthdir_x(_dist_extra, _dir_ang);
            var _fy = _cy + _py + lengthdir_y(_dist_extra, _dir_ang);
            
            // Rotación
            var _rot = 0;
            if (fase == 3) _rot = (timer / 60) * 90;
            
            draw_sprite_ext(fire_spr_flama_shock, 0, _fx, _fy, 1, 1, _rot, c_white, max(0, _alpha));
        }
    }
}