// =========================================================================
// oNetwork - Press C
// =========================================================================

if (server_socket >= 0 || socket >= 0) {
    show_debug_message("Ya estás en una sesión activa.");
    exit;
}

socket = network_create_socket(network_socket_tcp);
var connect = network_connect(socket, ip, port);

if (connect >= 0) {
    window_set_caption("JUEGO - CLIENTE CONECTADO");
    show_debug_message("Conectado al servidor local");
} else {
    network_destroy(socket);
    socket = -1;
    show_debug_message("Error al conectar con el servidor.");
}