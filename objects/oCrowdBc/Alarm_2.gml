if (mostrar) {
    // Reiniciamos el frame del flash y lo activamos
    flash_frame = 0;
    dibujar_flash = true;
    
    // Volvemos a programar la alarma para el siguiente ciclo
    alarm[2] = 60 * 2; 
}