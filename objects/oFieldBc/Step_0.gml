/// Movemos cada línea individualmente
for (var i = 0; i < array_length(lineas_h); i++) {
    lineas_h[i] += 0.3; // Velocidad de caída
    
    // Si la línea llega al fondo de la room (960), la reiniciamos al techo
    if (lineas_h[i] > 960) {
        lineas_h[i] = -400; 
    }
}