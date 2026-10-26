if (mostrar) {
    draw_sprite_ext(sprite_index, image_index, x, y + offset_y_visual, image_xscale, image_yscale, image_angle, c_white, 1);
    
    if (dibujar_flash) {
        // Usamos flash_frame en lugar de image_index
        draw_sprite_ext(sprTvFlash, floor(flash_frame), x - 80, y - 20 + offset_y_visual, image_xscale, image_yscale, image_angle, c_white, 1);
    }
}