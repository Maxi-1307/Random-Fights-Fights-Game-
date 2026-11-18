// ==========================================
// oHojaFlotante - CREATE
// ==========================================
// Velocidad de flotación (lenta)
h_speed = random_range(0.5, 1.5) * choose(-1, 1);
v_speed = random_range(-0.5, 0.5);

// Animación de balanceo (para que suba y baje suavemente)
balanceo_timer = random(100);
balanceo_amplitud = 0.5;

// Dirección actual (1 = derecha, -1 = izquierda)
direccion = sign(h_speed);
if (direccion == 0) direccion = 1;

// Escala (opcional, para variedad)
image_xscale = random_range(0.9, 1.2) * direccion;
image_yscale = random_range(0.9, 1.2);

// Color (opcional)
image_blend = make_colour_hsv(random(360), 100, 255);

// Depth (detrás de los jugadores)
depth = -200;