// Alternar pantalla completa al presionar F4
if (keyboard_check_pressed(vk_f4)) {
    var _full = window_get_fullscreen();
    window_set_fullscreen(!_full);
}