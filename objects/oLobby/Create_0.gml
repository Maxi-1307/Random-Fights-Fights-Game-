// ==========================================
// oLobby - CREATE
// ==========================================
menu_state = "lobby"; // "lobby", "characters"

// Navegación del Lobby
lobby_index = 0; // 0 = Settings, 1 = Characters, 2 = START!
is_ready = false; // Si el jugador local está listo

// Personajes
char_index = 0; // Para navegar en la cuadrícula
selected_char = -1; // Qué personaje eligió

// NO inicializar las variables de red aquí, eso lo hace oLobbyNetwork