// ==========================================
// oLobbyNetwork - CREATE
// ==========================================
server_socket = -1;
client_socket = -1;
my_slot = -1;

if (variable_global_exists("is_host")) { is_host = global.is_host; } else { is_host = false; }

client_sockets = ds_list_create();
client_slots = ds_list_create();

lobby_mode = 0;
taken_chars = [false, false, false, false, false];
player_chars = [-1, -1, -1, -1, -1];
player_ready = [false, false, false, false];
start_count = 0;
max_players = 4;

mapa_actual = 0;
mapas_disponibles = [
    { nombre: "Field of Hopes\nand Dreams", sprite: sprFieldOfHopesAndDreamsPreview, room_destino: FieldHopesDreams },
    { nombre: "Cyber Field", sprite: sprCyberFieldPreview, room_destino: CyberField},
    { nombre: "Tv World",    sprite: sprTvWorldPreview, room_destino: TvWorld },
    { nombre: "Dark Sanctuary",    sprite: sprDarkSanctuaryPreview, room_destino: Dark_Sanctuary },
    { nombre: "The Cliffs",    sprite: sprFlowerPlatform, room_destino: Cliffs }
];

sync_timer = 0;
send_char_request = -1;
send_ready = false;
is_ready = false;

// [FIX] Recuperar sockets y datos de globales (vienen del combate)
if (variable_global_exists("game_server") && global.game_server >= 0) {
    server_socket = global.game_server;
    is_host = true;
    my_slot = 0;
}
if (variable_global_exists("game_socket") && global.game_socket >= 0) {
    client_socket = global.game_socket;
    is_host = false;
    my_slot = global.game_my_slot;
}
if (variable_global_exists("game_client_sockets") && is_host) {
    client_sockets = global.game_client_sockets;
}
if (variable_global_exists("game_player_chars")) {
    player_chars = global.game_player_chars;
}

network_set_config(network_config_use_non_blocking_socket, true);
network_set_config(network_config_connect_timeout, 3000);