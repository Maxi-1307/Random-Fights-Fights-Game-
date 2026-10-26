// Hacemos que se desvanezca suavemente al final
var _alpha = clamp(vida / 15, 0, 1);
draw_sprite_ext(sprite_index, image_index, x, y, 1, 1, 0, c_white, _alpha);