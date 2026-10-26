/*// @function gp_id()
/// @description Devuelve el índice del gamepad activo, o -1.
function gp_id() {
    if (variable_global_exists("gp_index") && global.gp_index >= 0) {
        if (gamepad_is_connected(global.gp_index)) return global.gp_index;
    }
    
    for (var _g = 0; _g < 12; _g++) {
        if (gamepad_is_connected(_g)) return _g;
    }
    
    return -1;
}