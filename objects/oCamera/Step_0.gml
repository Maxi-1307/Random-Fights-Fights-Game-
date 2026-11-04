// ==========================================
// oCamera - STEP
// ==========================================
// Seguimos siempre al oPlayer, sin importar si hay intro o no.
if (instance_exists(oPlayer)) {
    var _target_x = oPlayer.x - (cam_w / 2);
    var _target_y = oPlayer.y - (cam_h / 2) + y_offset;
    
    // Evitar que la cámara se salga de la room
    _target_x = clamp(_target_x, 0, room_width - cam_w);
    _target_y = clamp(_target_y, 0, room_height - cam_h);
    
    var _curr_x = camera_get_view_x(view_camera[0]);
    var _curr_y = camera_get_view_y(view_camera[0]);
    
    camera_set_view_pos(view_camera[0], lerp(_curr_x, _target_x, smooth), lerp(_curr_y, _target_y, smooth));
    camera_set_view_size(view_camera[0], cam_w, cam_h);
}