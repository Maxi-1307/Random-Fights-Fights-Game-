if (sprite_exists(sprTvLightShoot)) {
    draw_set_alpha(0.4);
    
    var _offset_x_local = 0;
    var _offset_y_local = 70;

    var _luz_x = x + lengthdir_x(point_distance(0, 0, _offset_x_local, _offset_y_local), 
                                 point_direction(0, 0, _offset_x_local, _offset_y_local) + swing_angle);
                                 
    var _luz_y = y + lengthdir_y(point_distance(0, 0, _offset_x_local, _offset_y_local), 
                                 point_direction(0, 0, _offset_x_local, _offset_y_local) + swing_angle);
    
    draw_sprite_ext(sprTvLightShoot, 1, _luz_x, _luz_y, image_xscale, image_yscale, swing_angle, c_white, 0.6);
	
	//depth = oPlayer.depth + 10;
    draw_sprite_ext(sprTvLightShoot, 0, _luz_x, _luz_y, image_xscale, image_yscale, swing_angle, c_white, 0.4);
	//depth = oPlayer.depth;
    draw_set_alpha(1);
}
draw_self();