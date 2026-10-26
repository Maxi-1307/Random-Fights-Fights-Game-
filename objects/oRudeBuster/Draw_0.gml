// =========================================================================
// oRudeBuster - Draw
// =========================================================================

// 1. Trail
for (var i = trail_count - 1; i >= 0; i--) {
    var _alpha = 0.5 * (1 - (i / trail_count));
    if (_alpha > 0.02) {
        draw_sprite_ext(
            sprite_index,
            trail_frame[i],
            trail_pos_x[i],
            trail_pos_y[i],
            image_xscale, image_yscale, image_angle,
            c_white,
            _alpha
        );
    }
}

// 2. Proyectil principal
draw_sprite_ext(sprite_index, image_index, x, y, image_xscale, image_yscale, image_angle, c_white, 1);