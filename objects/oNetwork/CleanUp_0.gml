// ==========================================
// oNetwork - CLEAN UP
// ==========================================
if (server_socket >= 0) network_destroy(server_socket);
if (socket >= 0) network_destroy(socket);

if (ds_exists(client_sockets, ds_type_list)) {
    ds_list_destroy(client_sockets);
}
if (ds_exists(socket_to_slot, ds_type_map)) {
    ds_map_destroy(socket_to_slot);
}
if (ds_exists(clients_map, ds_type_map)) {
    ds_map_destroy(clients_map);
}

// Limpiamos las globales para que no queden colgadas
global.game_server = -1;
global.game_socket = -1;