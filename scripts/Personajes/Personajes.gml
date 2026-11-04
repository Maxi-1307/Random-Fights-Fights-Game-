enum ESTADO {
    NORMAL, ATACANDO, HABILIDAD, LEDGE, HIDE, OMEGA_POWERUP, OMEGA_JARONA, OMEGA_DEFLECT, HURT
}

enum PERSONAJE { KRIS, SUSIE, RALSEI, NOELLE, FLOWERY }

enum HABILIDAD { NINGUNA, ESCUDO, HIDE, PUSHBACK, DEFENDER, FLOWERY_RUSH }

enum HABILIDAD_MAGICA {
    NINGUNA, HEAL_PRAYER, X_SLASH, PIRUETTE, RUDE_BUSTER, OMEGA_FLOWERY, CHARGE_BUSTER, OK_HEAL, ICE_SHOCK, FIRE_SHOCK, FLOWER_BLOOM
}

enum EFECTO_PIRUETTE {
    ATK_UP, DEF_UP, ATK_DOWN, DEF_DOWN, HP_HEAL, HP_DRAIN, HP_SWAP, NOTHING, BIG_HEAL
}

function obtener_datos_personaje(_id) {
    switch (_id) {
        case PERSONAJE.KRIS:
            return {
                nombre: "Kris",
                sprite_idle: sprKrisIdle, sprite_walk: sprKrisWalk, sprite_jump: sprKrisJump, sprite_fall: sprKrisFalling, sprite_damage: sprKrisHurt, sprite_dash: -1,
                sprites_attack: [sprKrisAttack1, sprKrisAttack2, sprKrisAttack3],
                es_distancia: false, dano_proyectil: 0,
                dano_melee: 5, empuje_melee: 10,
                dash_velocidad: 2, dash_duracion: 8, dash_cooldown_max: 20,
                color_prueba: make_colour_rgb(1,255,255),
                spd: 4, max_hp: 100, offset_flecha_x: 8, offset_flecha_y: -49,
                sfx_ataque: [sfxSwing],
                habilidad_tipo:     HABILIDAD.DEFENDER,
                habilidad_cooldown: 300,
                habilidad_sprite:   sprKrisDefend,
                habilidad_hp:       0,
                habilidad_duracion: 0,
                habilidad_anim:     sprKrisDefend,
                habilidad_sfx_inicio: sfxJump,
                habilidad_sfx_romper: sfxHurt,
                escudo_frame: 5,
                escudo_ancho_extra: 16,
                escudo_alto_extra: 16,

                sprite_card: -1,
                sprite_pose: sprKrisAct,
                color_ui: make_colour_rgb(0, 150, 255),
                icono_index: 0,
                sfx_intro: sfxJump,

                omega_trail_count: 0, omega_trail_x: [], omega_trail_y: [], omega_trail_interval: 1, omega_trail_alpha_max: 0, omega_hue_velocidad: 1,
                omega_spr_powerup: -1, omega_spr_jarona: -1, omega_spr_deflect: -1, omega_ovl_powerup: -1, omega_ovl_jarona: -1, omega_ovl_deflect: -1,
                omega_sfx_inicio: -1, omega_sfx_jarona: -1, omega_duracion: 0, omega_windup_parpadeo: 0, omega_parry_frames: 0,
                omega_spd_h: 0, omega_spd_v: 0, omega_dano_contacto: 0, omega_empuje_contacto: 0, omega_empuje_parry: 0, omega_costo_mp: 0,

                habilidades: [
                    { tipo: HABILIDAD_MAGICA.X_SLASH, costo_mp: 25, curacion_hp: 0, dano: 30, duracion_paralisis: 60, sprite_pray: sprKrisXSlash, sprite_cast: -1, frame_efecto: 6, sfx: [sfxSlash, sfxSlash] },
                    { tipo: HABILIDAD_MAGICA.PIRUETTE, costo_mp: 35, curacion_hp: 0, dano: 0, duracion_paralisis: 0, sprite_pray: sprKrisPiruette, sprite_cast: -1, frame_efecto: 5, sfx: [sfxPiruette] },
                    { tipo: HABILIDAD_MAGICA.NINGUNA, costo_mp: 0, curacion_hp: 0, dano: 0, duracion_paralisis: 0, sprite_pray: -1, sprite_cast: -1, frame_efecto: 0, sfx: [] },
                    { tipo: HABILIDAD_MAGICA.NINGUNA, costo_mp: 0, curacion_hp: 0, dano: 0, duracion_paralisis: 0, sprite_pray: -1, sprite_cast: -1, frame_efecto: 0, sfx: [] }
                ]
            };

        case PERSONAJE.SUSIE:
            return {
                nombre: "Susie",
                sprite_idle: sprSusieIdle, sprite_walk: sprSusieWalk, sprite_jump: sprSusieJumping, sprite_fall: sprSusieFalling, sprite_damage: sprSusieHurt, sprite_dash: -1,
                sprites_attack: [sprSusieAttack],
                es_distancia: false, dano_proyectil: 0, sprite_proyectil: sprRudeBuster_Wave,
                dano_melee: 6, empuje_melee: 15,
                dash_velocidad: 2, dash_duracion: 8, dash_cooldown_max: 20,
                color_prueba: make_colour_rgb(255,0,255),
                spd: 3.4, max_hp: 140, offset_flecha_x: 0, offset_flecha_y: -58,
                sfx_ataque: [sfxHit],
                habilidad_tipo:     HABILIDAD.PUSHBACK,
                habilidad_cooldown: 300,
                habilidad_sprite:   sprSusiePushback,
                habilidad_hp:       0,
                habilidad_duracion: 0,
                habilidad_anim:     sprSusiePushback,
                habilidad_sprite_throw: sprSusieThrow,
                habilidad_sfx_inicio: sfxHit,
                habilidad_sfx_romper: -1,
                escudo_frame: 0, escudo_ancho_extra: 0, escudo_alto_extra: 0,

                sprite_card: -1,
                sprite_pose: sprSusie_Laugh,
                color_ui: make_colour_rgb(255, 0, 150),
                icono_index: 1,
                sfx_intro: sfxSusieLaugh,

                omega_trail_count: 0, omega_trail_x: [], omega_trail_y: [], omega_trail_interval: 1, omega_trail_alpha_max: 0, omega_hue_velocidad: 1,
                omega_spr_powerup: -1, omega_spr_jarona: -1, omega_spr_deflect: -1, omega_ovl_powerup: -1, omega_ovl_jarona: -1, omega_ovl_deflect: -1,
                omega_sfx_inicio: -1, omega_sfx_jarona: -1, omega_duracion: 0, omega_windup_parpadeo: 0, omega_parry_frames: 0,
                omega_spd_h: 0, omega_spd_v: 0, omega_dano_contacto: 0, omega_empuje_contacto: 0, omega_empuje_parry: 0, omega_costo_mp: 0,

                habilidades: [
                    { tipo: HABILIDAD_MAGICA.RUDE_BUSTER, costo_mp: 40, curacion_hp: 0, dano: 40, duracion_paralisis: 120, sprite_pray: sprSusieRudeBuster_Cast, sprite_cast: -1, frame_efecto: 3, sfx: [sfxRudeBuster] },
                    { tipo: HABILIDAD_MAGICA.CHARGE_BUSTER, costo_mp: 35, curacion_hp: 0, dano: 25, duracion_paralisis: 60, sprite_pray: sprSusie_Charge, sprite_cast: -1, frame_efecto: 1, sfx: [sfxHit] },
                    { tipo: HABILIDAD_MAGICA.OK_HEAL, costo_mp: 40, curacion_hp: 50, dano: 0, duracion_paralisis: 0, sprite_pray: sprSusieHeal, sprite_cast: -1, frame_efecto: 18, sfx: [sfxHeal] },
                    { tipo: HABILIDAD_MAGICA.NINGUNA, costo_mp: 0, curacion_hp: 0, dano: 0, duracion_paralisis: 0, sprite_pray: -1, sprite_cast: -1, frame_efecto: 0, sfx: [] }
                ]
            };

        case PERSONAJE.RALSEI:
            return {
                nombre: "Ralsei",
                sprite_idle: sprRalseiIdle, sprite_walk: sprRalseiWalk, sprite_jump: sprRalseiJumping, sprite_fall: sprRalseiFalling, sprite_damage: sprRalseiHurt, sprite_dash: -1,
                sprites_attack: [sprRalseiAttack],
                es_distancia: true, sprite_proyectil: sprRalseiBullet, dano_proyectil: 7,
                dano_melee: 0, empuje_melee: 8,
                dash_velocidad: 2, dash_duracion: 8, dash_cooldown_max: 20,
                color_prueba: make_colour_rgb(1,255,0),
                spd: 3.8, max_hp: 90, offset_flecha_x: 0, offset_flecha_y: -52,
                sfx_ataque: [sfxSpell],
                habilidad_tipo:     HABILIDAD.HIDE,
                habilidad_cooldown: 300,
                habilidad_sprite:   sprRalseiHide,
                habilidad_hp:       0,
                habilidad_duracion: 180,
                habilidad_anim:     sprRalseiHide,
                habilidad_sfx_inicio: sfxSpell,
                habilidad_sfx_romper: -1,
                escudo_frame: 0, escudo_ancho_extra: 0, escudo_alto_extra: 0,

                sprite_card: -1,
                sprite_pose: sprRalseiEnter,
                color_ui: make_colour_rgb(0, 255, 100),
                icono_index: 2,
                sfx_intro: sfxJump,

                omega_trail_count: 0, omega_trail_x: [], omega_trail_y: [], omega_trail_interval: 1, omega_trail_alpha_max: 0, omega_hue_velocidad: 1,
                omega_spr_powerup: -1, omega_spr_jarona: -1, omega_spr_deflect: -1, omega_ovl_powerup: -1, omega_ovl_jarona: -1, omega_ovl_deflect: -1,
                omega_sfx_inicio: -1, omega_sfx_jarona: -1, omega_duracion: 0, omega_windup_parpadeo: 0, omega_parry_frames: 0,
                omega_spd_h: 0, omega_spd_v: 0, omega_dano_contacto: 0, omega_empuje_contacto: 0, omega_empuje_parry: 0, omega_costo_mp: 0,

                habilidades: [
                    { tipo: HABILIDAD_MAGICA.HEAL_PRAYER, costo_mp: 32, curacion_hp: 40, dano: 0, duracion_paralisis: 0, sprite_pray: sprRalseiPray, sprite_cast: sprRalseiCast, frame_efecto: 8, sfx: [sfxHeal] },
                    { tipo: HABILIDAD_MAGICA.FIRE_SHOCK, costo_mp: 48, curacion_hp: 0, dano: 20, duracion_paralisis: 300, sprite_pray: sprRalseiAttack, sprite_cast: -1, frame_efecto: 5, sfx: [sfxSpell], fire_dano_quemadura: 8, fire_duracion_quemadura: 180, fire_frecuencia_tick: 60, fire_spr_texto: sprTextBurnt, fire_spr_explosion: sprExplosion, fire_spr_flama: sprFire, fire_spr_flama_shock: sprFireShock },
                    { tipo: HABILIDAD_MAGICA.NINGUNA, costo_mp: 0, curacion_hp: 0, dano: 0, duracion_paralisis: 0, sprite_pray: -1, sprite_cast: -1, frame_efecto: 0, sfx: [] },
                    { tipo: HABILIDAD_MAGICA.NINGUNA, costo_mp: 0, curacion_hp: 0, dano: 0, duracion_paralisis: 0, sprite_pray: -1, sprite_cast: -1, frame_efecto: 0, sfx: [] }
                ]
            };

        case PERSONAJE.NOELLE:
            return {
                nombre: "Noelle",
                sprite_idle: sprNoelleIdle, sprite_walk: sprNoelleWalk, sprite_jump: sprNoelleJumping, sprite_fall: sprNoelleFalling, sprite_damage: sprNoelleHurt, sprite_dash: -1,
                sprites_attack: [sprNoelleAttack],
                es_distancia: true, sprite_proyectil: sprNoelleBullet, dano_proyectil: 7,
                dano_melee: 0, empuje_melee: 6,
                dash_velocidad: 2, dash_duracion: 8, dash_cooldown_max: 20,
                color_prueba: make_colour_rgb(255,255,0),
                spd:3.8, max_hp: 80, offset_flecha_x: 0, offset_flecha_y: -56,
                sfx_ataque: [sfxSpell],
                habilidad_tipo:     HABILIDAD.ESCUDO,
                habilidad_cooldown: 300,
                habilidad_sprite:   sprNoelle_Shield,
                habilidad_hp:       50,
                habilidad_duracion: 300,
                habilidad_anim:     sprNoelle_Defending,
                habilidad_sfx_inicio: sfxSpell,
                habilidad_sfx_romper: -1,
                escudo_frame: 0, escudo_ancho_extra: 0, escudo_alto_extra: 0,

                sprite_card: -1,
                sprite_pose: sprNoelleIntro,
                color_ui: make_colour_rgb(255, 255, 100),
                icono_index: 3,
                sfx_intro: sfxSelect,

                omega_trail_count: 0, omega_trail_x: [], omega_trail_y: [], omega_trail_interval: 1, omega_trail_alpha_max: 0, omega_hue_velocidad: 1,
                omega_spr_powerup: -1, omega_spr_jarona: -1, omega_spr_deflect: -1, omega_ovl_powerup: -1, omega_ovl_jarona: -1, omega_ovl_deflect: -1,
                omega_sfx_inicio: -1, omega_sfx_jarona: -1, omega_duracion: 0, omega_windup_parpadeo: 0, omega_parry_frames: 0,
                omega_spd_h: 0, omega_spd_v: 0, omega_dano_contacto: 0, omega_empuje_contacto: 0, omega_empuje_parry: 0, omega_costo_mp: 0,

				habilidades: [
				    { tipo: HABILIDAD_MAGICA.HEAL_PRAYER, costo_mp: 32, curacion_hp: 25, dano: 0, duracion_paralisis: 0, sprite_pray: sprNoellePray, sprite_cast: sprNoelleCast, frame_efecto: 8, sfx: [sfxHeal] },
				    { tipo: HABILIDAD_MAGICA.ICE_SHOCK, costo_mp: 40, curacion_hp: 0, dano: 35, duracion_paralisis: 120, sprite_pray: sprNoellePray, sprite_cast: -1, frame_efecto: 8, sfx: [sfxSpell] },
				    { tipo: HABILIDAD_MAGICA.NINGUNA, costo_mp: 0, curacion_hp: 0, dano: 0, duracion_paralisis: 0, sprite_pray: -1, sprite_cast: -1, frame_efecto: 0, sfx: [] },
				    { tipo: HABILIDAD_MAGICA.NINGUNA, costo_mp: 0, curacion_hp: 0, dano: 0, duracion_paralisis: 0, sprite_pray: -1, sprite_cast: -1, frame_efecto: 0, sfx: [] }
				]
            };

        case PERSONAJE.FLOWERY:
            return {
                nombre: "Flowery",
                sprite_idle: sprFloweryIdle, sprite_walk: sprFloweryWalk, sprite_jump: sprFloweryJumping, sprite_fall: sprFloweryFalling, sprite_damage: sprFloweryHurt, sprite_dash: sprFloweryDash,
                sprites_attack: [sprFloweryAttack],
                es_distancia: false, dano_proyectil: 0,
                dano_melee: 5, empuje_melee: 12,
                dash_velocidad: 2, dash_duracion: 8, dash_cooldown_max: 20,
                color_prueba: c_yellow,
                spd: 5.0, max_hp: 90, offset_flecha_x: 0, offset_flecha_y: -70,
                sfx_ataque: [sfxFlowerySorryToKeepYouWaiting, sfxFloweryHuh, sfxFlowery_GreatStyle, sfxFlowery_HereIComeSanFrachisco],
                
                habilidad_tipo:     HABILIDAD.FLOWERY_RUSH,
                habilidad_cooldown: 300,
                habilidad_sprite:   sprFloweryPrepare,
                habilidad_hp:       0,
                habilidad_duracion: 0,
                habilidad_anim:     sprFloweryWalk,
                habilidad_sfx_inicio: sfxFloweryPower,
                habilidad_sfx_romper: sfxFlowerySorry,
                escudo_frame: 0, escudo_ancho_extra: 0, escudo_alto_extra: 0,

                sprite_card: -1,
                sprite_pose: sprFloweryPosing,
                color_ui: make_colour_rgb(255, 200, 0),
                icono_index: 4,
                sfx_intro: sfxFloweryLendMeYourPower,

                // NUEVAS VARIABLES PARA FLOWER BLOOM
                fb_sprite_cast:   sprFloweryBlow,
                fb_sprite_petal:  sprFLoweryBlom,
                fb_paralisis_extra: 60,
                fb_dano_tick:     5,
                fb_frecuencia_tick: 20,
                fb_cantidad_oleadas: 5,
                fb_sfx_flowery:   -1,
                fb_sfx_habilidad: -1,

                omega_costo_mp:           60,
                omega_sfx_inicio:         sfxFlowery_OmegaFlowery,
                omega_sfx_jarona:         sfxFlowery_LastJarona,
                omega_sfx_jarona_loop:    sfxFlowery_Jarona,
                omega_spr_powerup:        sprFlowery_OmegaFlowery_PowerUp,
                omega_spr_jarona:         sprFlowery_OmegaFlowery_Jarona,
                omega_spr_deflect:        sprFlowery_OmegaFlowery_Deflect,
                omega_ovl_powerup:        sprFlowery_OmegaFlowery_PowerUp_Overlay,
                omega_ovl_jarona:         sprFlowery_OmegaFlowery_Jarona_Overlay,
                omega_ovl_deflect:        sprFlowery_OmegaFlowery_Deflect_Overlay,
                omega_duracion:           600,
                omega_windup_parpadeo:    180,
                omega_parry_frames:       60,
                omega_spd_h:              8,
                omega_spd_v:              8,
                omega_dano_contacto:      12,
                omega_empuje_contacto:    4,
                omega_empuje_parry:       12,
                omega_trail_count:        10,
                omega_trail_interval:     2,
                omega_trail_alpha_max:    0.5,
                omega_hue_velocidad:      6,

                habilidades: [
                    { tipo: HABILIDAD_MAGICA.OMEGA_FLOWERY, costo_mp: 60, curacion_hp: 0, dano: 12, duracion_paralisis: 0, sprite_pray: sprFlowery_OmegaFlowery_PowerUp, sprite_cast: -1, frame_efecto: 0, sfx: [sfxFlowery_OmegaFlowery, sfxFlowery_LastJarona] },
                    
                    // FLOWER BLOOM (C + ARRIBA)
                    { 
                        tipo: HABILIDAD_MAGICA.FLOWER_BLOOM, 
                        costo_mp: 30, 
                        curacion_hp: 0, 
                        dano: 0, 
                        duracion_paralisis: 0, 
                        sprite_pray: sprFloweryBlow, 
                        sprite_cast: -1, 
                        frame_efecto: 10, 
                        sfx: [sfxPrismBlow] ,
						                        
                        // Datos específicos del Flower Bloom
                        dano_tick:         10,      // Daño por oleada
                        frecuencia_tick:   60,     // Cada 20 frames
                        duracion_oleadas:  5       // 5 oleadas (5*20 = 100 frames)
                    },
                    
                    { tipo: HABILIDAD_MAGICA.NINGUNA, costo_mp: 0, curacion_hp: 0, dano: 0, duracion_paralisis: 0, sprite_pray: -1, sprite_cast: -1, frame_efecto: 0, sfx: [] },
                    { tipo: HABILIDAD_MAGICA.NINGUNA, costo_mp: 0, curacion_hp: 0, dano: 0, duracion_paralisis: 0, sprite_pray: -1, sprite_cast: -1, frame_efecto: 0, sfx: [] }
                ]
            };
    }
}