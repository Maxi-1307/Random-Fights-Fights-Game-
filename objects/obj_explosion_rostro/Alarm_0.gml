if (sistema_ref == noone || part_explosion_ref == noone) { instance_destroy(); exit; }

var _color = c_white;
var _mapa = [];
var _tamano_pixel = 3; // Píxeles más grandes para que la cara se note

switch(personaje) {
    case "kris":
        _color = make_color_rgb(0, 255, 255);
        _mapa = [
            "    ####    ",
            "  ########  ",
            " ########## ",
            "############",
            "############",
            " ####  #### ",
            "  ##    ##  ",
            "   ######   "
        ];
        break;
    case "susie":
        _color = make_color_rgb(255, 0, 150);
        _mapa = [
            "      ####      ",
            "    ########    ",
            "  ####    ####  ",
            " ###        ### ",
            " ##          ## ",
            "###          ###",
            "###          ###",
            "###          ###",
            "###          ###",
            " ##          ## ",
            "  ##        ##  ",
            "   ##########   "
        ];
        break;
    case "ralsei":
        _color = make_color_rgb(0, 255, 100);
        _mapa = [
            "      ##      ",
            "     ####     ",
            "    ######    ",
            "   ########   ",
            "  ##########  ",
            " ############ ",
            "##############",
            " ###  ##  ### ",
            " ##   ##   ## ",
            " #    ##    # ",
            "      ##      ",
            "   ########   ",
            "    ######    "
        ];
        break;
}

part_type_color1(part_explosion_ref, _color);

// =========================================================================
// CREAR LAS PARTÍCULAS EN FORMA DE CARA
// =========================================================================
var _filas = array_length(_mapa);
if (_filas > 0) {
    var _columnas = string_length(_mapa[0]);
    
    // Centrar el dibujo
    var _offset_x = (_columnas * _tamano_pixel) / 2;
    var _offset_y = (_filas * _tamano_pixel) / 2;

    for (var f = 0; f < _filas; f++) {
        var _linea = _mapa[f];
        for (var c = 0; c < _columnas; c++) {
            if (string_char_at(_linea, c + 1) == "#") {
                var _px = x - _offset_x + (c * _tamano_pixel);
                var _py = y - _offset_y + (f * _tamano_pixel);
                
                // Partículas estáticas formando la cara
                part_particles_create(sistema_ref, _px, _py, part_explosion_ref, 1);
                
                // Chispas adicionales en los bordes
                if (f == 0 || f == _filas - 1 || c == 0 || c == _columnas - 1) {
                    var _dir = point_direction(x, y, _px, _py);
                    part_type_speed(part_explosion_ref, 1, 3, 0, 0);
                    part_type_direction(part_explosion_ref, _dir - 15, _dir + 15, 0, 0);
                    part_particles_create(sistema_ref, _px, _py, part_explosion_ref, 1);
                }
            }
        }
    }
}

part_type_speed(part_explosion_ref, 0, 0, 0, 0);
part_type_direction(part_explosion_ref, 0, 0, 0, 0);

instance_destroy();