/*// ==========================================
// oFloweryBloomHitbox - DRAW
// ==========================================
var _face = direction_dir;
var _x1 = x;
var _y1 = y;
var _x2 = x + (_face * longitud);
var _y2 = y - altura;
var _y3 = y + altura;

// Dibujo de depuración (opcional, puedes quitarlo en release)
draw_set_alpha(0.25);
draw_set_color(c_lime);
draw_triangle(_x1, _y1, _x2, _y2, _x2, _y3, false);
draw_set_alpha(1);
draw_set_color(c_lime);
draw_line(_x1, _y1, _x2, _y2);
draw_line(_x1, _y1, _x2, _y3);
draw_line(_x2, _y2, _x2, _y3);