// Solo se dibuja si 'mostrar' es true (es decir, si está subiendo, arriba, o bajando)
if (mostrar) {
    // Dibujamos el sprite desplazado en Y
    draw_sprite_ext(sprite_index, image_index, x, y + offset_y_visual, image_xscale, image_yscale, image_angle, c_white, 1);
}