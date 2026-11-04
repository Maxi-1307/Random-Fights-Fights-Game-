// ==========================================
// oCamera - CREATE
// ==========================================
cam_w = 320;
cam_h = 240;
y_offset = -32;
smooth = 0.1;

if (!view_camera[0]) {
    view_camera[0] = camera_create_view(0, 0, cam_w, cam_h, 0, noone, -1, -1, -1, -1);
}

view_enabled = true;
view_visible[0] = true;

en_intro = false;
intro_cam_x = 0;
intro_cam_y = 0;