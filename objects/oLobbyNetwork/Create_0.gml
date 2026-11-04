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

sync_timer = 0;
send_char_request = -1;
send_ready = false;
is_ready = false;

network_set_config(network_config_use_non_blocking_socket, true);
network_set_config(network_config_connect_timeout, 3000);