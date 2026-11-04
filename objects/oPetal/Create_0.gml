// ==========================================
// oPetal - CREATE
// ==========================================
image_speed = random_range(0.2, 0.5);
image_xscale = random_range(0.6, 1.2);
image_yscale = random_range(0.6, 1.2);
image_angle = random_range(0, 360);
image_alpha = 1;

h_speed = random_range(-2, 2);
v_speed = random_range(-1, 1);
grav = 0.05;
life = 40;
life_max = 40;

// ==========================================
// oPetal - STEP
// ==========================================
v_speed += grav;
h_speed *= 0.98;  // Frenado suave
x += h_speed;
y += v_speed;
image_angle += 4;

life--;
image_alpha = life / life_max;

if (life <= 0) instance_destroy();