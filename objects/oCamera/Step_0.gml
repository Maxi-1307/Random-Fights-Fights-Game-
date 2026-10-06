// =========================================================================
// oCamera - Step
// =========================================================================

var num_players = instance_number(oPlayer);
var num_rivals  = instance_number(oRival);
var total_entities = num_players + num_rivals;

if (total_entities > 0) {
    var min_x = room_width;
    var max_x = 0;
    var min_y = room_height;
    var max_y = 0;

    var _algun_vivo = false;

    for (var i = 0; i < num_players; i++) {
        var inst = instance_find(oPlayer, i);
        if (inst.estado_muerte) continue;
        min_x = min(min_x, inst.x);
        max_x = max(max_x, inst.x);
        min_y = min(min_y, inst.y);
        max_y = max(max_y, inst.y);
        _algun_vivo = true;
    }

    for (var i = 0; i < num_rivals; i++) {
        var inst = instance_find(oRival, i);
        if (inst.estado_muerte) continue;
        min_x = min(min_x, inst.x);
        max_x = max(max_x, inst.x);
        min_y = min(min_y, inst.y);
        max_y = max(max_y, inst.y);
        _algun_vivo = true;
    }

    if (_algun_vivo) {
        var dist_x = max_x - min_x;
        var dist_y = max_y - min_y;

        var target_w = clamp(dist_x + 80, cam_min_w, cam_max_w);
        var target_h = clamp(target_w * (240 / 320), cam_min_h, cam_max_h);

        cam_w = lerp(cam_w, target_w, smooth);
        cam_h = lerp(cam_h, target_h, smooth);

        var center_x = (min_x + max_x) / 2;
        var center_y = ((min_y + max_y) / 2) + y_offset;

        var target_x = clamp(center_x - (cam_w / 2), 0, room_width  - cam_w);
        var target_y = clamp(center_y - (cam_h / 2), 0, room_height - cam_h);

        var current_x = camera_get_view_x(view_camera[0]);
        var current_y = camera_get_view_y(view_camera[0]);

        var new_x = lerp(current_x, target_x, smooth);
        var new_y = lerp(current_y, target_y, smooth);

        camera_set_view_pos(view_camera[0], new_x, new_y);
        camera_set_view_size(view_camera[0], cam_w, cam_h);
    }
}