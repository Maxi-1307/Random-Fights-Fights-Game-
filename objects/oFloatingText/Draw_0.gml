draw_set_halign(fa_center);
draw_set_valign(fa_middle);
draw_set_font(NumericFont);

draw_set_color(c_black);
draw_set_alpha(alpha);
draw_text_transformed(x + 1, y + y_offset + 1, texto, 1.5, 1.5, 0);

draw_set_color(color);
draw_text_transformed(x, y + y_offset, texto, 1.5, 1.5, 0);

draw_set_alpha(1);
draw_set_halign(fa_left);
draw_set_valign(fa_top);