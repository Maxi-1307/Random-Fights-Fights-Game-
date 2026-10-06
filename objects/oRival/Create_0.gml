// =========================================================================
// oRival - Create
// =========================================================================
character_id = PERSONAJE.SUSIE;
player_slot  = 2;
net_id       = -1;

datos_personaje = obtener_datos_personaje(character_id);

x_prev = x;
y_prev = y;
player_index = 2;

enum ESTADO_RIVAL {
    NORMAL,
    ATACANDO,
    REGENERANDO,
    HABILIDAD
}

state = ESTADO_RIVAL.NORMAL;
hitbox_creada = false;
combo_step = 0;
ataque_por_red = false;

// --- ATK y DEF ---
atk = 0;
def = 0;

max_hp = datos_personaje.max_hp;
hp = max_hp;
max_mp = 100;
mp = 0;

flash_timer  = 0;
h_speed_push = 0;

vidas = 3;
estado_muerte = false;
respawn_timer = 0;
invuln_timer  = 0;

paralizado_timer = 0;

recibir_dano = function(_dano, _direccion, _fuerza_empuje) {
    if (state == ESTADO_RIVAL.REGENERANDO) exit;
    if (invuln_timer > 0 || estado_muerte) exit;

    hp = max(0, hp - _dano);
    flash_timer  = 12;
    h_speed_push = _direccion * _fuerza_empuje;

    if (audio_exists(sfxHurt)) {
        audio_play_sound(sfxHurt, 10, false);
    }
}

function ejecutar_ataque_red(_combo_step) {
    state = ESTADO_RIVAL.ATACANDO;
    combo_step = _combo_step;
    image_index = 0;
    hitbox_creada = false;
    ataque_por_red = true;

    var _lista = datos_personaje.sprites_attack;
    if (_combo_step < array_length(_lista)) {
        sprite_index = _lista[_combo_step];
    }

    if (variable_struct_exists(datos_personaje, "sfx_ataque")
        && is_array(datos_personaje.sfx_ataque)
        && array_length(datos_personaje.sfx_ataque) > 0) {

        var _sfx_list = datos_personaje.sfx_ataque;
        var _sfx_pick = _sfx_list[irandom(array_length(_sfx_list) - 1)];

        if (audio_exists(_sfx_pick)) {
            audio_play_sound(_sfx_pick, 10, false);
        }
    }
}

function ejecutar_habilidad_red() {
    state = ESTADO_RIVAL.ATACANDO;
    image_index = 0;
    hitbox_creada = false;
    ataque_por_red = true;

    if (variable_struct_exists(datos_personaje, "habilidad_anim")
        && sprite_exists(datos_personaje.habilidad_anim)) {
        sprite_index = datos_personaje.habilidad_anim;
    }
}

// --- Habilidad mágica remota ---
hab_en_fase_cast = false;
hab_sprite_cast  = -1;

// --- Graze ---
inst_graze = instance_create_layer(x, y, "Instances", oGraze);
inst_graze.owner_slot      = player_index;
inst_graze.owner_instance  = id;
inst_graze.owner_is_player = false;