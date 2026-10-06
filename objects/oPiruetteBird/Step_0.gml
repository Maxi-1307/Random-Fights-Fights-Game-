// =========================================================================
// oPiruetteBird - Step
// =========================================================================
x += dir * spd;

if (place_meeting(x, y, oFloor)) {
    instance_destroy();
    exit;
}

if (x < -50 || x > room_width + 50) {
    instance_destroy();
}