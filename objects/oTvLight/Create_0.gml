// ... tus variables del péndulo ...
swing_angle = 0;      
swing_vel   = 0;      
swing_gravedad = 0.05; 
swing_friccion = 0.95; 
swing_empuje = 5;     
if(instance_exists(oPlayer)){
	depth = oPlayer.depth + 1;
}
// NUEVA VARIABLE: La luz se moverá 1.2 veces más que el foco
swing_luz_mult = 1.2; 