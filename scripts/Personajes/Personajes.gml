enum ESTADO {
    NORMAL,
    ATACANDO,
    HABILIDAD
}

enum PERSONAJE {
    KRIS,
    SUSIE,
    RALSEI,
    NOELLE,
    FLOWERY
}

enum HABILIDAD {
    NINGUNA,
    ESCUDO
}

enum HABILIDAD_MAGICA {
    NINGUNA,
    HEAL_PRAYER,
    X_SLASH,
    PIRUETTE
}

enum EFECTO_PIRUETTE {
    ATK_UP,
    DEF_UP,
    ATK_DOWN,
    DEF_DOWN,
    HP_HEAL,
    HP_DRAIN,
    HP_SWAP,
    NOTHING,
    BIG_HEAL
}

function obtener_datos_personaje(_id) {
    switch (_id) {
        case PERSONAJE.KRIS:
            return {
                nombre: "Kris",
                sprite_idle: sprKrisIdle,
                sprite_walk: sprKrisWalk,
                sprites_attack: [sprKrisAttack1, sprKrisAttack2, sprKrisAttack3],
                es_distancia: false,
                dano_proyectil: 0,
                color_prueba: c_orange,
                spd: 4,
                max_hp: 100,
                offset_flecha_x: 0,
                offset_flecha_y: -49,
                sfx_ataque: [sfxSwing],
                habilidad_tipo:     HABILIDAD.NINGUNA,
                habilidad_cooldown: 0,
                habilidad_sprite:   -1,
                habilidad_hp:       0,
                habilidad_duracion: 0,
                habilidad_anim:     -1,
                habilidades: [
                    { tipo: HABILIDAD_MAGICA.X_SLASH,
                      costo_mp: 40,
                      curacion_hp: 0,
                      dano: 40,
                      duracion_paralisis: 60,
                      sprite_pray: sprKrisXSlash,
                      sprite_cast: -1,
                      frame_efecto: 6,
                      sfx: [sfxSlash, sfxSlash] },
                    { tipo: HABILIDAD_MAGICA.PIRUETTE,
                      costo_mp: 35,
                      curacion_hp: 0,
                      dano: 0,
                      duracion_paralisis: 0,
                      sprite_pray: sprKrisPiruette,
                      sprite_cast: -1,
                      frame_efecto: 5,
                      sfx: [sfxPiruette] },
                    { tipo: HABILIDAD_MAGICA.NINGUNA, costo_mp: 0, curacion_hp: 0, dano: 0, duracion_paralisis: 0, sprite_pray: -1, sprite_cast: -1, frame_efecto: 0, sfx: [] },
                    { tipo: HABILIDAD_MAGICA.NINGUNA, costo_mp: 0, curacion_hp: 0, dano: 0, duracion_paralisis: 0, sprite_pray: -1, sprite_cast: -1, frame_efecto: 0, sfx: [] }
                ]
            };
        case PERSONAJE.SUSIE:
            return {
                nombre: "Susie",
                sprite_idle: sprSusieIdle,
                sprite_walk: sprSusieWalk,
                sprites_attack: [sprSusieAttack],
                es_distancia: false,
                dano_proyectil: 0,
                color_prueba: c_yellow,
                spd: 3,
                max_hp: 140,
                offset_flecha_x: 0,
                offset_flecha_y: -58,
                sfx_ataque: [sfxHit],
                habilidad_tipo:     HABILIDAD.NINGUNA,
                habilidad_cooldown: 0,
                habilidad_sprite:   -1,
                habilidad_hp:       0,
                habilidad_duracion: 0,
                habilidad_anim:     -1,
                habilidades: [
                    { tipo: HABILIDAD_MAGICA.NINGUNA, costo_mp: 0, curacion_hp: 0, dano: 0, duracion_paralisis: 0, sprite_pray: -1, sprite_cast: -1, frame_efecto: 0, sfx: [] },
                    { tipo: HABILIDAD_MAGICA.NINGUNA, costo_mp: 0, curacion_hp: 0, dano: 0, duracion_paralisis: 0, sprite_pray: -1, sprite_cast: -1, frame_efecto: 0, sfx: [] },
                    { tipo: HABILIDAD_MAGICA.NINGUNA, costo_mp: 0, curacion_hp: 0, dano: 0, duracion_paralisis: 0, sprite_pray: -1, sprite_cast: -1, frame_efecto: 0, sfx: [] },
                    { tipo: HABILIDAD_MAGICA.NINGUNA, costo_mp: 0, curacion_hp: 0, dano: 0, duracion_paralisis: 0, sprite_pray: -1, sprite_cast: -1, frame_efecto: 0, sfx: [] }
                ]
            };
        case PERSONAJE.RALSEI:
            return {
                nombre: "Ralsei",
                sprite_idle: sprRalseiIdle,
                sprite_walk: sprRalseiWalk,
                sprites_attack: [sprRalseiAttack],
                es_distancia: true,
                sprite_proyectil: sprRalseiBullet,
                dano_proyectil: 15,
                color_prueba: c_aqua,
                spd: 3.8,
                max_hp: 90,
                offset_flecha_x: 0,
                offset_flecha_y: -42,
                sfx_ataque: [sfxSpell],
                habilidad_tipo:     HABILIDAD.NINGUNA,
                habilidad_cooldown: 0,
                habilidad_sprite:   -1,
                habilidad_hp:       0,
                habilidad_duracion: 0,
                habilidad_anim:     -1,
                habilidades: [
                    { tipo: HABILIDAD_MAGICA.HEAL_PRAYER,
                      costo_mp: 32, curacion_hp: 25,
                      dano: 0, duracion_paralisis: 0,
                      sprite_pray: sprRalseiPray, sprite_cast: sprRalseiCast,
                      frame_efecto: 8, sfx: [] },
                    { tipo: HABILIDAD_MAGICA.NINGUNA, costo_mp: 0, curacion_hp: 0, dano: 0, duracion_paralisis: 0, sprite_pray: -1, sprite_cast: -1, frame_efecto: 0, sfx: [] },
                    { tipo: HABILIDAD_MAGICA.NINGUNA, costo_mp: 0, curacion_hp: 0, dano: 0, duracion_paralisis: 0, sprite_pray: -1, sprite_cast: -1, frame_efecto: 0, sfx: [] },
                    { tipo: HABILIDAD_MAGICA.NINGUNA, costo_mp: 0, curacion_hp: 0, dano: 0, duracion_paralisis: 0, sprite_pray: -1, sprite_cast: -1, frame_efecto: 0, sfx: [] }
                ]
            };
        case PERSONAJE.NOELLE:
            return {
                nombre: "Noelle",
                sprite_idle: sprNoelleIdle,
                sprite_walk: sprNoelleWalk,
                sprites_attack: [sprNoelleAttack],
                es_distancia: true,
                sprite_proyectil: sprNoelleBullet,
                dano_proyectil: 25,
                color_prueba: c_white,
                spd: 4.0,
                max_hp: 80,
                offset_flecha_x: 0,
                offset_flecha_y: -46,
                sfx_ataque: [sfxSpell],
                habilidad_tipo:     HABILIDAD.ESCUDO,
                habilidad_cooldown: 300,
                habilidad_sprite:   sprNoelle_Shield,
                habilidad_hp:       50,
                habilidad_duracion: 300,
                habilidad_anim:     sprNoelle_Defending,
                habilidades: [
                    { tipo: HABILIDAD_MAGICA.HEAL_PRAYER,
                      costo_mp: 32, curacion_hp: 25,
                      dano: 0, duracion_paralisis: 0,
                      sprite_pray: sprNoellePray, sprite_cast: sprNoelleCast,
                      frame_efecto: 8, sfx: [] },
                    { tipo: HABILIDAD_MAGICA.NINGUNA, costo_mp: 0, curacion_hp: 0, dano: 0, duracion_paralisis: 0, sprite_pray: -1, sprite_cast: -1, frame_efecto: 0, sfx: [] },
                    { tipo: HABILIDAD_MAGICA.NINGUNA, costo_mp: 0, curacion_hp: 0, dano: 0, duracion_paralisis: 0, sprite_pray: -1, sprite_cast: -1, frame_efecto: 0, sfx: [] },
                    { tipo: HABILIDAD_MAGICA.NINGUNA, costo_mp: 0, curacion_hp: 0, dano: 0, duracion_paralisis: 0, sprite_pray: -1, sprite_cast: -1, frame_efecto: 0, sfx: [] }
                ]
            };
        case PERSONAJE.FLOWERY:
            return {
                nombre: "Flowery",
                sprite_idle: sprFloweryIdle,
                sprite_walk: sprFloweryWalk,
                sprites_attack: [sprFloweryAttack],
                es_distancia: false,
                dano_proyectil: 0,
                color_prueba: c_yellow,
                spd: 5.0,
                max_hp: 90,
                offset_flecha_x: 0,
                offset_flecha_y: -35,
                sfx_ataque: [sfxFlowerySorryToKeepYouWaiting,
                             sfxFloweryHuh,
                             sfxFlowery_GreatStyle,
                             sfxFlowery_HereIComeSanFrachisco],
                habilidad_tipo:     HABILIDAD.NINGUNA,
                habilidad_cooldown: 0,
                habilidad_sprite:   -1,
                habilidad_hp:       0,
                habilidad_duracion: 0,
                habilidad_anim:     -1,
                habilidades: [
                    { tipo: HABILIDAD_MAGICA.NINGUNA, costo_mp: 0, curacion_hp: 0, dano: 0, duracion_paralisis: 0, sprite_pray: -1, sprite_cast: -1, frame_efecto: 0, sfx: [] },
                    { tipo: HABILIDAD_MAGICA.NINGUNA, costo_mp: 0, curacion_hp: 0, dano: 0, duracion_paralisis: 0, sprite_pray: -1, sprite_cast: -1, frame_efecto: 0, sfx: [] },
                    { tipo: HABILIDAD_MAGICA.NINGUNA, costo_mp: 0, curacion_hp: 0, dano: 0, duracion_paralisis: 0, sprite_pray: -1, sprite_cast: -1, frame_efecto: 0, sfx: [] },
                    { tipo: HABILIDAD_MAGICA.NINGUNA, costo_mp: 0, curacion_hp: 0, dano: 0, duracion_paralisis: 0, sprite_pray: -1, sprite_cast: -1, frame_efecto: 0, sfx: [] }
                ]
            };
    }
}