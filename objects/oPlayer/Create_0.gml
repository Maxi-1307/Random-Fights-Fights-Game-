player_index = 1;
character_id = PERSONAJE.KRIS;

datos_personaje = obtener_datos_personaje(character_id);

atk = 0;
def = 0;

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
mp_por_golpe = 6;

cooldown_habilidad     = 0;
habilidad_frame_spawn  = 0;
habilidad_ya_spawneada = false;
hide_timer             = 0;
hide_timer_max         = 180;

pushback_target = noone;
pushback_fase   = 0;
pushback_timer  = 0;
pushback_dir    = 1;

damage_sprite_frames = 60;
damage_sprite_timer  = 0;
sprite_idle_guardado = -1;
doble_salto_usado    = false;

charge_dir   = 1;
charge_timer = 0;
charge_hit   = false;

// Variables para la habilidad V de Flowery
flowery_fase = 0;
flowery_prep_timer = 0;
flowery_velocidad_carrera = 10;
flowery_rush_dir = 1;
flowery_rush_pos_inicial = 0;
flowery_rush_pos_final = 0;
flowery_trail_x = [];
flowery_trail_y = [];
flowery_trail_timer = 0;

// Variables para Quemadura (Fire Shock)
quemadura_timer = 0;
quemadura_tick_timer = 0;
quemadura_dano = 0;
quemadura_owner = 0;

recibir_dano = function(_dano, _direccion, _fuerza_empuje) {
    if (state == ESTADO.HABILIDAD && escudo_activo) {
        var _face_escudo = sign(image_xscale);
        var _viene_de_frente = (sign(_direccion) != _face_escudo); 
        
        if (_viene_de_frente && _dano < 40) {
            exit;
        } else {
            escudo_roto = true;
            if (audio_exists(datos_personaje.habilidad_sfx_romper)) audio_play_sound(datos_personaje.habilidad_sfx_romper, 10, false);
        }
    }
    
    if (state == ESTADO.HABILIDAD && datos_personaje.habilidad_tipo == HABILIDAD.FLOWERY_RUSH) {
        exit;
    }

    if (state == ESTADO.OMEGA_JARONA) {
        state               = ESTADO.OMEGA_DEFLECT;
        omega_parry_timer   = datos_personaje.omega_parry_frames;
        h_speed_push        = _direccion * datos_personaje.omega_empuje_parry;
        flash_timer         = 12;
        sprite_index = datos_personaje.omega_spr_deflect;
        mask_index   = datos_personaje.omega_spr_deflect;
        image_index  = 0;
        if (instance_exists(oNetwork)) oNetwork.enviar_omega_deflect(player_index);
        exit;
    }

    if (invuln_timer > 0 || estado_muerte) exit;
    if (state == ESTADO.HIDE && hide_timer > 0) exit;
    if (state == ESTADO.OMEGA_POWERUP) exit;

    hp = max(0, hp - _dano);
    flash_timer  = 12;
    h_speed_push = _direccion * _fuerza_empuje;
    damage_sprite_timer = damage_sprite_frames;

    if (audio_exists(sfxHurt)) audio_play_sound(sfxHurt, 10, false);

    if (hp <= 0 && !estado_muerte) {
        hp = 0;
        if (instance_exists(oNetwork)) {
            if (oNetwork.server_socket >= 0) oNetwork.iniciar_muerte(player_index);
            else if (oNetwork.socket >= 0) oNetwork.avisar_muerte(player_index);
        }
    }
};

inst_graze = instance_create_layer(x, y, "Instances", oGraze);
inst_graze.owner_slot      = player_index;
inst_graze.owner_instance  = id;
inst_graze.owner_is_player = true;

habilidad_actual       = -1;
cooldown_hab           = [0, 0, 0, 0];
hab_efecto_ya_aplicado = false;
hab_frame_efecto       = 0;
hab_sprite_pray        = -1;
hab_sprite_cast        = -1;
hab_en_fase_cast       = false;
habilidad_es_magica    = false;

paralizado_timer = 0;
xslash_ciclos = 0;
dash_timer    = 0;
dash_cooldown = 0;
dash_spd      = 2;
aereo_estado_anterior = 0;

omega_timer              = 0;
omega_parpadeo_timer     = 0;
omega_parry_timer        = 0;
omega_hit_cd             = 0;
omega_trail_count        = 0;
omega_trail_x            = [];
omega_trail_y            = [];
omega_trail_timer        = 0;
omega_sfx_playing        = -1;
omega_sfx_jarona_playing = -1;
omega_sfx_fase           = 0;

if (!variable_global_exists("gp_index"))     global.gp_index     = -1;
if (!variable_global_exists("gp_deadzone"))  global.gp_deadzone  = 0.25;

if (!variable_global_exists("gp_dpad_left"))  global.gp_dpad_left  = gp_padl;
if (!variable_global_exists("gp_dpad_right")) global.gp_dpad_right = gp_padr;
if (!variable_global_exists("gp_dpad_up"))    global.gp_dpad_up    = gp_padu;
if (!variable_global_exists("gp_dpad_down"))  global.gp_dpad_down  = gp_padd;
if (!variable_global_exists("gp_axis_h"))     global.gp_axis_h     = gp_axislh;
if (!variable_global_exists("gp_axis_v"))     global.gp_axis_v     = gp_axislv;

if (!variable_global_exists("gp_jump"))    global.gp_jump    = gp_face1;
if (!variable_global_exists("gp_attack"))  global.gp_attack  = gp_face3;
if (!variable_global_exists("gp_magic"))   global.gp_magic   = gp_face2;
if (!variable_global_exists("gp_ability")) global.gp_ability = gp_face4;
if (!variable_global_exists("gp_dash"))    global.gp_dash    = gp_shoulderlb;

mask_index = datos_personaje.sprite_idle;

magia_activa_timer = 0;
escudo_activo = false;
escudo_roto = false;
habilidad_v_activa = false;
depth = -50;
depth_normal = depth;