varying vec2 v_vTexcoord;
varying vec4 v_vColour;

uniform float u_time;

void main() {
    // Tomamos el color original del sprite del emblema
    vec4 base_color = texture2D(gm_BaseTexture, v_vTexcoord);
    
    // Calculamos qué tan oscuro es el píxel (Luminancia)
    float brillo = (base_color.r + base_color.g + base_color.b) / 3.0;
    
    // Si el píxel NO es negro (es el fondo claro o transparente), no lo pintamos
    if (brillo > 0.1 || base_color.a < 0.1) {
        discard;
    }
    
    // Generar el patrón matemático de ondas de Deltarune
    float wave = sin(v_vTexcoord.x * 12.0 + u_time * 2.5) * cos(v_vTexcoord.y * 14.0 - u_time * 1.8);
    wave += sin(v_vTexcoord.y * 25.0 + u_time * 2.0) * 0.4;
    
    // Tonos azul y cian exactos de la profecía
    vec3 azul_profundo = vec3(0.0, 0.0, 0.4);
    vec3 cian_brillante = vec3(0.0, 0.6, 1.0);
    vec3 color_final = mix(azul_profundo, cian_brillante, (wave + 1.0) * 0.5);
    
    gl_FragColor = vec4(color_final, 1.0);
}
