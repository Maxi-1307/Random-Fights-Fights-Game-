if (!instance_exists(target)) { instance_destroy(); exit; }

x = target.x;
y = target.y - 30;

timer++;
if (timer >= duracion) {
    instance_destroy();
    exit;
}