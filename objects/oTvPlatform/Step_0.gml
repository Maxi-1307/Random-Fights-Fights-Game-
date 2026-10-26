// =========================================================================
// oTvPlatform - Step
// =========================================================================
y_anterior = y; // Guardamos la posición anterior para el bucle de los jugadores

var _soy_host  = false;
var _hay_red   = false;
if (instance_exists(oNetwork)) {
    if (oNetwork.server_socket >= 0) _soy_host = true;
    if (oNetwork.server_socket >= 0 || oNetwork.socket >= 0) _hay_red = true;
}

if (!_hay_red || _soy_host) {
    var _posicion_objetivo_y = posicion_inicial_y;
    if (estado_plataforma == 0) _posicion_objetivo_y = posicion_inicial_y - amplitud;

    if (y < _posicion_objetivo_y) y = min(y + velocidad, _posicion_objetivo_y);
    else if (y > _posicion_objetivo_y) y = max(y - velocidad, _posicion_objetivo_y);

    if (y == _posicion_objetivo_y) estado_plataforma = 1 - estado_plataforma;

    if (_soy_host) oNetwork.enviar_plataforma_sync(platform_index, y);
}