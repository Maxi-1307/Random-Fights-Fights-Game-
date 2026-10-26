if (instance_exists(target)) {
    x = target.x + 20;
    y = target.y - 30 - (60 - vida);
}
vida--;
if (vida <= 0) instance_destroy();