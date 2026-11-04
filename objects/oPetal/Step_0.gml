// ==========================================
// oPetal - STEP
// ==========================================
v_speed += grav;
x += h_speed;
y += v_speed;
image_angle += 3;

life--;
image_alpha = life / 60;

if (life <= 0) instance_destroy();