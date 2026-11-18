target = noone;
duracion = 120; // Dura lo mismo que la parálisis
timer = 0;
depth = -9999;


if (instance_exists(target)) {
    x = target.x;
    y = target.y - 30;
}