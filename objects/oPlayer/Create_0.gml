// =========================================================================
// oPlayer - Create
// =========================================================================
player_index = 1;
character_id = PERSONAJE.KRIS;

datos_personaje = obtener_datos_personaje(character_id);

// --- ATK y DEF ---
atk = 0;
def = 0;

// --- HP y MP ---
max_hp = datos_personaje.max_hp;
hp     = max_hp;
max_mp = 100;
mp     = 100;
spd    = datos_personaje.spd;

h_speed  = 0;
v_speed  = 0;
grav     = 0.4;
move_spd = spd;

state = ESTADO.NORMAL;
combo_step = 0;
puedo_atacar = true;
hitbox_creada = false;

cooldown_ataque = 0;

h_speed_push = 0;
flash_timer  = 0;

vidas = 3;
estado_muerte = false;
respawn_timer = 0;
invuln_timer  = 0;

// --- Habilidad ESPECIAL (V) ---
cooldown_habilidad     = 0;
habilidad_frame_spawn  = 0;
habilidad_ya_spawneada = false;

recibir_dano = function(_dano, _direccion, _fuerza_empuje) {
    if (invuln_timer > 0 || estado_muerte) exit;

    hp = max(0, hp - _dano);
    flash_timer  = 12;
    h_speed_push = _direccion * _fuerza_empuje;

    if (audio_exists(sfxHurt)) {
        audio_play_sound(sfxHurt, 10, false);
    }

    if (hp <= 0 && !estado_muerte) {
        hp = 0;
        if (instance_exists(oNetwork)) {
            if (oNetwork.server_socket >= 0) {
                oNetwork.iniciar_muerte(player_index);
            } else if (oNetwork.socket >= 0) {
                oNetwork.avisar_muerte(player_index);
            }
        }
    }
}

// --- Graze ---
inst_graze = instance_create_layer(x, y, "Instances", oGraze);
inst_graze.owner_slot      = player_index;
inst_graze.owner_instance  = id;
inst_graze.owner_is_player = true;

// --- Habilidades mágicas (C + flechas) ---
habilidad_actual       = -1;
cooldown_hab           = [0, 0, 0, 0];
hab_efecto_ya_aplicado = false;
hab_frame_efecto       = 0;
hab_sprite_pray        = -1;
hab_sprite_cast        = -1;
hab_en_fase_cast       = false;

// --- Distinguir entre habilidad ESPECIAL (V) y MÁGICA (C) ---
habilidad_es_magica = false;

// --- Parálisis ---
paralizado_timer = 0;

// --- X-Slash ---
xslash_ciclos = 0;