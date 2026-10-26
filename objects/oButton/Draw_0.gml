var index = 0;
if(place_meeting(x,y,oPlayer) || place_meeting(x,y,oRival)){
	index = 1;
	if(image_index == 0 && !sounded){
		audio_play_sound(sfx_Keyboard_A,1,false);
	}else if(image_index == 1 && !sounded){
		audio_play_sound(sfx_Keyboard_B,1,false);
	}
	sounded = true;
}else{
	sounded = false;
}
draw_sprite(sprButton,index,x,y);
draw_self();