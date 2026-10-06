function aplicar_piruette(_lanzador_slot, _efecto) {
	
show_debug_message("aplicar_piruette llamada | lanzador=" + string(_lanzador_slot) + " | efecto=" + string(_efecto));	
    // Recoger todos los jugadores vivos
    var _jugadores = [];
    var _num = instance_number(oPlayer);
    for (var i = 0; i < _num; i++) {
        var _p = instance_find(oPlayer, i);
        if (instance_exists(_p) && !_p.estado_muerte) array_push(_jugadores, _p);
    }
    _num = instance_number(oRival);
    for (var i = 0; i < _num; i++) {
        var _r = instance_find(oRival, i);
        if (instance_exists(_r) && !_r.estado_muerte) array_push(_jugadores, _r);
    }

    if (array_length(_jugadores) < 2) return;

    var _texto = "";

    switch (_efecto) {
        case EFECTO_PIRUETTE.ATK_UP:
            _texto = "ATK UP!";
            for (var i = 0; i < array_length(_jugadores); i++) {
                _jugadores[i].atk += 1;
            }
            break;

        case EFECTO_PIRUETTE.DEF_UP:
            _texto = "DEF UP!";
            for (var i = 0; i < array_length(_jugadores); i++) {
                _jugadores[i].def += 1;
                _jugadores[i].max_hp += 20;
                _jugadores[i].hp += 20;
            }
            break;

        case EFECTO_PIRUETTE.ATK_DOWN:
            _texto = "ATK DOWN!";
            for (var i = 0; i < array_length(_jugadores); i++) {
                _jugadores[i].atk -= 1;
            }
            break;

        case EFECTO_PIRUETTE.DEF_DOWN:
            _texto = "DEF DOWN!";
            for (var i = 0; i < array_length(_jugadores); i++) {
                _jugadores[i].def -= 1;
                _jugadores[i].max_hp = max(20, _jugadores[i].max_hp - 20);
                _jugadores[i].hp = min(_jugadores[i].hp, _jugadores[i].max_hp);
            }
            break;

        case EFECTO_PIRUETTE.HP_HEAL:
            _texto = "HP HEAL!";
            for (var i = 0; i < array_length(_jugadores); i++) {
                _jugadores[i].hp = min(_jugadores[i].max_hp, _jugadores[i].hp + 20);
            }
            break;

        case EFECTO_PIRUETTE.HP_DRAIN:
            _texto = "HP DRAIN!";
            for (var i = 0; i < array_length(_jugadores); i++) {
                _jugadores[i].hp = max(0, _jugadores[i].hp - 15);
                // Comprobar muerte
                if (_jugadores[i].hp <= 0 && !_jugadores[i].estado_muerte) {
                    if (instance_exists(oNetwork) && oNetwork.server_socket >= 0) {
                        oNetwork.iniciar_muerte(_jugadores[i].player_index);
                    }
                }
            }
            break;

        case EFECTO_PIRUETTE.HP_SWAP:
            _texto = "HP SWAP!";
            // Recoger todos los HP actuales
            var _hps = [];
            for (var i = 0; i < array_length(_jugadores); i++) {
                array_push(_hps, _jugadores[i].hp);
            }
            // Mezclar
            for (var i = array_length(_hps) - 1; i > 0; i--) {
                var j = irandom(i);
                var temp = _hps[i];
                _hps[i] = _hps[j];
                _hps[j] = temp;
            }
            // Reasignar
            for (var i = 0; i < array_length(_jugadores); i++) {
                _jugadores[i].hp = _hps[i];
                if (_jugadores[i].hp <= 0 && !_jugadores[i].estado_muerte) {
                    if (instance_exists(oNetwork) && oNetwork.server_socket >= 0) {
                        oNetwork.iniciar_muerte(_jugadores[i].player_index);
                    }
                }
            }
            break;

		case EFECTO_PIRUETTE.NOTHING:
		    _texto = "NOTHING...";

		    // Buscar al lanzador (Kris) para spawnear el pájaro desde ahí
		    var _lanzador = noone;
		    for (var i = 0; i < array_length(_jugadores); i++) {
		        if (_jugadores[i].player_index == _lanzador_slot) {
		            _lanzador = _jugadores[i];
		            break;
		        }
		    }

		    if (instance_exists(_lanzador)) {
		        var _pj = instance_create_depth(
		            _lanzador.x,
		            _lanzador.y - 30,
		            -10000,
		            oPiruetteBird
		        );
		        if (instance_exists(_pj)) {
		            // El pájaro va en la dirección en la que mira Kris
		            _pj.dir = (_lanzador.image_xscale >= 0) ? 1 : -1;
		            _pj.image_xscale = _pj.dir;
		        }
		    }
		    break;

        case EFECTO_PIRUETTE.BIG_HEAL:
            _texto = "BIG HEAL!";
            // Encontrar al lanzador
            for (var i = 0; i < array_length(_jugadores); i++) {
                if (_jugadores[i].player_index == _lanzador_slot) {
                    _jugadores[i].hp = min(_jugadores[i].max_hp, _jugadores[i].hp + 30);
                    break;
                }
            }
            break;
    }

    // Mostrar el texto en pantalla
    if (instance_exists(oEffectText)) {
        with (oEffectText) instance_destroy();
    }
    var _txt = instance_create_layer(0, 0, "Instances", oEffectText);
    if (instance_exists(_txt)) {
        _txt.texto = _texto;
    }
}