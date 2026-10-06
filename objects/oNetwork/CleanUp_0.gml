// =========================================================================
// oNetwork - Clean Up
// =========================================================================

if (server_socket >= 0) {
    for (var i = 0; i < ds_list_size(client_sockets); i++) {
        var target_sock = ds_list_find_value(client_sockets, i);
        if (target_sock >= 0) network_destroy(target_sock);
    }
}

if (server_socket >= 0) network_destroy(server_socket);
if (socket >= 0)        network_destroy(socket);

if (ds_exists(client_sockets, ds_type_list)) {
    ds_list_destroy(client_sockets);
}
if (ds_exists(socket_to_slot, ds_type_map)) {
    ds_map_destroy(socket_to_slot);
}
if (ds_exists(clients_map, ds_type_map)) {
    ds_map_destroy(clients_map);
}