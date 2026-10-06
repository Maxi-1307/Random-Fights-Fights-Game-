// =========================================================================
// oNetwork - Press H
// =========================================================================

if (server_socket >= 0 || socket >= 0) {
    show_debug_message("Ya estás en una sesión activa.");
    exit;
}

server_socket = network_create_server(network_socket_tcp, port, 4);

if (server_socket >= 0) {
    window_set_caption("JUEGO - SERVIDOR (HOST)");
    show_debug_message("Servidor creado con éxito");

    if (instance_exists(oPlayer)) {
        oPlayer.player_index    = 1;
        oPlayer.character_id    = PERSONAJE.KRIS;
        oPlayer.datos_personaje = obtener_datos_personaje(PERSONAJE.KRIS);
        oPlayer.max_hp          = oPlayer.datos_personaje.max_hp;
        oPlayer.hp              = oPlayer.max_hp;
        oPlayer.vidas           = 3;
    }
}