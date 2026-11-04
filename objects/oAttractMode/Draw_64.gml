// ==========================================
// DIBUJAR FADE ENCIMA DE TODO (DRAW GUI)
// ==========================================
draw_set_alpha(alpha_fade);
draw_set_color(fade_color);
draw_rectangle(0, 0, window_get_width(), window_get_height(), false);
draw_set_alpha(1);