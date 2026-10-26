// =========================================================================
// oEffectText - Draw GUI
// =========================================================================
if (!instance_exists(oCamera)) exit;

draw_set_halign(fa_center);
draw_set_valign(fa_middle);
draw_set_font(NumericFont);

var _gui_w = display_get_gui_width();
var _gui_h = display_get_gui_height();

// Sombra
draw_set_color(c_black);
draw_set_alpha(alpha);
draw_text_transformed(_gui_w / 2 + 3, _gui_h / 3 + 3, texto, 1.5, 1.5, 0);

// Texto
draw_set_color(c_white);
draw_text_transformed(_gui_w / 2, _gui_h / 3, texto, 1.5, 1.5, 0);

draw_set_alpha(1);
draw_set_halign(fa_left);
draw_set_valign(fa_top);