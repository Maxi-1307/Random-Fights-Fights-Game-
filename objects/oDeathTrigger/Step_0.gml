// =========================================================================
// oDeathTrigger - Step
// =========================================================================

if (cooldown > 0) cooldown--;

if (cooldown <= 0) {
    var _player = instance_place(x, y, oPlayer);
    if (instance_exists(_player)) {
        if (!_player.estado_muerte && _player.invuln_timer <= 0) {
            _player.hp = 0;

            if (instance_exists(oNetwork)) {
                if (oNetwork.server_socket >= 0) {
                    oNetwork.iniciar_muerte(_player.player_index);
                } else if (oNetwork.socket >= 0) {
                    oNetwork.avisar_muerte(_player.player_index);
                }
            }

            cooldown = 60;
        }
    }
}