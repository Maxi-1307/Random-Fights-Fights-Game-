// =========================================================================
// oVSlashHit - Create
// =========================================================================
image_speed = 0;
image_index = 0;
alpha = 1;
vida = 60;
depth = -9500;
if(!audio_is_playing(sfxXSlash)){
	audio_play_sound(sfxXSlash,1,false);
}