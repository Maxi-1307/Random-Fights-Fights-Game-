// =========================================================================
// oTvPlatform - Create
// =========================================================================
// --- VARIABLES DE MOVIMIENTO ---
posicion_inicial_y = y;
amplitud           = 500; // Si es positivo sube, si es negativo baja
velocidad          = 1;   // Píxeles por frame (qué tan rápido se mueve)

// Variables de estado
estado_plataforma = 0; // 0 = Yendo al objetivo, 1 = Volviendo al inicio
posicion_actual_y = y;

// --- ID LÓGICO PARA SINCRONIZACIÓN ---
platform_index = 0;   // cámbialo si tienes varias plataformas
y_anterior = y;