// =========================================================================
// oHealNumber - Draw
// =========================================================================
draw_set_halign(fa_left);
draw_set_valign(fa_middle);
draw_set_font(NumericFont);

// Sombra negra para legibilidad
draw_set_color(c_black);
draw_text_transformed(x + 1, y + 1, "+" + string(valor), 0.4, 0.4, 0);

// Texto verde encima
draw_set_color(c_lime);
draw_text_transformed(x, y, "+" + string(valor), 0.4, 0.4, 0);

draw_set_halign(fa_left);
draw_set_valign(fa_top);
draw_set_color(c_white);