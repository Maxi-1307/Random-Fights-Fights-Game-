// Step
x += spd_x;
y += spd_y;
spd_y *= 0.9;
alpha -= 1 / vida;
if (alpha <= 0) instance_destroy();
