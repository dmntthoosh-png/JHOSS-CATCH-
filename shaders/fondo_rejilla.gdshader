shader_type canvas_item;

uniform vec4 color_fondo : source_color = vec4(0.03, 0.04, 0.08, 1.0);
uniform vec4 color_rejilla : source_color = vec4(0.0, 0.85, 0.55, 0.24);
uniform float velocidad_scroll : hint_range(0.1, 3.0) = 0.55;
uniform float densidad_celdas : hint_range(6.0, 32.0) = 14.0;

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

void fragment() {
	vec2 uv = UV;
	uv.y -= TIME * velocidad_scroll * 0.15;
	vec2 grid = abs(fract(uv * densidad_celdas - 0.5) - 0.5) / fwidth(uv * densidad_celdas);
	float linea = min(grid.x, grid.y);
	float mascara_rejilla = 1.0 - min(linea, 1.0);
	vec2 id_estrella = floor(UV * 45.0);
	vec2 gv_estrella = fract(UV * 45.0) - 0.5;
	float rnd = hash21(id_estrella);
	float estrella = 0.0;
	if (rnd > 0.94) {
		float dist = length(gv_estrella);
		float parpadeo = 0.65 + 0.35 * sin(TIME * 4.0 + rnd * 20.0);
		estrella = smoothstep(0.18, 0.02, dist) * parpadeo;
	}
	vec3 color_final = color_fondo.rgb + color_rejilla.rgb * mascara_rejilla * color_rejilla.a + vec3(0.75, 0.95, 1.0) * estrella;
	COLOR = vec4(color_final, 1.0);
}
