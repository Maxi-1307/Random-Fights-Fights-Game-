// ==========================================
// oRival - CREATE
// ==========================================
character_id = PERSONAJE.SUSIE;
player_slot  = 2;
net_id       = -1;

datos_personaje = obtener_datos_personaje(character_id);

max_hp = datos_personaje.max_hp;
hp = max_hp;
mp = 0;
max_mp = 100;

x_prev = x;
y_prev = y;
player_index = 2;

if (variable_global_exists("my_slot")) {
    slot_lobby = global.my_slot;
} else {
    slot_lobby = player_index;
}
slot_visual = slot_lobby;

enum ESTADO_RIVAL {
    NORMAL, ATACANDO, REGENERANDO, HABILIDAD, HIDE, OMEGA_POWERUP, OMEGA_JARONA, OMEGA_DEFLECT
}

state = ESTADO_RIVAL.NORMAL;
hitbox_creada = false;
combo_step = 0;
ataque_por_red = false;

atk = 0;
def = 0;

flash_timer  = 0;
h_speed_push = 0;

vidas = 3;
estado_muerte = false;
respawn_timer = 0;
invuln_timer  = 0;

paralizado_timer = 0;
congelado_timer = 0;

dash_timer = 0;

aereo_estado = 0;
v_speed = 0;

pushback_dir = 1;

damage_sprite_frames = 10;
damage_sprite_timer  = 0;
sprite_idle_guardado = -1;

escudo_activo = false;
escudo_roto = false;
habilidad_v_activa = false;
flowery_fase = 0;
flowery_prep_timer = 0;
flowery_velocidad_carrera = 10;
flowery_rush_dir = 1;
flowery_rush_pos_final = 0;
flowery_trail_x = [];
flowery_trail_y = [];
flowery_trail_timer = 0;

recibir_dano = function(_dano, _direccion, _fuerza_empuje) {
    if (estado_muerte) exit;

    if (state == ESTADO_RIVAL.HABILIDAD && datos_personaje.habilidad_tipo == HABILIDAD.FLOWERY_RUSH) {
        exit;
    }

    if (state == ESTADO_RIVAL.HABILIDAD && escudo_activo) {
        if (_dano >= 40) {
            escudo_roto = true;
            state = ESTADO_RIVAL.NORMAL;
            escudo_activo = false;
            habilidad_v_activa = false;
            sprite_index = datos_personaje.sprite_idle;
            mask_index = datos_personaje.sprite_idle;
            image_index = 0;
            image_speed = 1;
            exit;
        } else { exit; }
    }

    if (state == ESTADO_RIVAL.REGENERANDO) exit;
    if (invuln_timer > 0) exit;

    hp = max(0, hp - _dano);
    flash_timer  = 12;
    h_speed_push = _direccion * _fuerza_empuje;

    damage_sprite_timer = damage_sprite_frames;

    if (audio_exists(sfxHurt)) audio_play_sound(sfxHurt, 10, false);

    if (hp <= 0 && !estado_muerte) {
        hp = 0;
        estado_muerte = true;
        vidas = max(0, vidas - 1);

        if (vidas > 0) {
            respawn_timer = 120;
        } else {
            respawn_timer = 0;
        }

        if (instance_exists(oNetwork)) {
            if (oNetwork.server_socket >= 0) oNetwork.iniciar_muerte(player_index);
            else if (oNetwork.socket >= 0) oNetwork.avisar_muerte(player_index);
        }
    }
};

function ejecutar_ataque_red(_combo_step) {
    state = ESTADO_RIVAL.ATACANDO;
    combo_step = _combo_step;
    image_index = 0;
    hitbox_creada = false;
    ataque_por_red = true;

    var _lista = datos_personaje.sprites_attack;
    if (_combo_step < array_length(_lista)) sprite_index = _lista[_combo_step];

    if (variable_struct_exists(datos_personaje, "sfx_ataque")
        && is_array(datos_personaje.sfx_ataque)
        && array_length(datos_personaje.sfx_ataque) > 0) {
        var _sfx_list = datos_personaje.sfx_ataque;
        var _sfx_pick = _sfx_list[irandom(array_length(_sfx_list) - 1)];
        if (audio_exists(_sfx_pick)) audio_play_sound(_sfx_pick, 10, false);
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

hab_en_fase_cast = false;
hab_sprite_cast  = -1;

inst_graze = instance_create_layer(x, y, "Instances", oGraze);
inst_graze.owner_slot      = player_index;
inst_graze.owner_instance  = id;
inst_graze.owner_is_player = false;

omega_trail_count = 0;
omega_trail_x     = [];
omega_trail_y     = [];
omega_trail_timer = 0;
omega_hue_timer   = 0;
magia_activa_timer = 0;

pushback_fase = 0;
pushback_dir = 1;
depth = 0;
depth_normal = depth;

quemadura_timer = 0;
quemadura_tick_timer = 0;
quemadura_dano = 0;
quemadura_owner = 0;
v_speed = 0;
grav = 0.4;

target_x = x;
target_y = y;
interp_speed = 0.3;
anim_local_timer = 0;

// Variables de extrapolación y suavizado de red
net_vx = 0;
net_vy = 0;
net_last_x = x;
net_last_y = y;
net_has_sample = false;
net_extrap_frames = 0;
net_max_extrap = 6;
