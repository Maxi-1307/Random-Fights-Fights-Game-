// ==========================================
// oFloweryBloomHitbox - CREATE
// ==========================================
owner_slot = -1;          // Slot del jugador que lo lanzó
owner_inst = noone;       // Instancia del jugador que lo lanzó
owner_es_player = true;   // true = el dueño es oPlayer, false = el dueño es oRival
damage = 0;
duracion = 100;
timer = 0;
frecuencia_tick = 20;
tick_timer = 0;
paralisis_duracion = 0;

direction_dir = 1;
longitud = 150;
altura = 80;

objetivos_golpeados = ds_list_create();
depth = -9000;

oleada_actual = 0;
oleadas_totales = 5;

petalos_por_tick = 4;