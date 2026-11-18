// ==========================================
// oHojaFlotante - STEP
// ==========================================
// --- MOVIMIENTO CON BALANCEO ---
balanceo_timer += 0.05;
var _balanceo = sin(balanceo_timer) * balanceo_amplitud;

// Movimiento en X
x += h_speed;

// Movimiento en Y (con balanceo suave)
y += v_speed + _balanceo;

// --- REBOTE EN BORDES DE LA ROOM ---
// Borde izquierdo
if (x <= 0) {
    x = 0;
    h_speed = abs(h_speed); // Rebota hacia la derecha
    image_xscale = abs(image_xscale); // Mira a la derecha
}
// Borde derecho
if (x >= room_width) {
    x = room_width;
    h_speed = -abs(h_speed); // Rebota hacia la izquierda
    image_xscale = -abs(image_xscale); // Mira a la izquierda
}
// Borde superior
if (y <= 0) {
    y = 0;
    v_speed = abs(v_speed); // Rebota hacia abajo
}
// Borde inferior
if (y >= room_height) {
    y = room_height;
    v_speed = -abs(v_speed); // Rebota hacia arriba
}