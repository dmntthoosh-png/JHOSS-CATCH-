shader_type canvas_item;

// Fondo Cute Sci-Fi / Laboratorio Marino de LabMenu:
// degradado azul verdoso, cuadrícula de laboratorio y burbujas que suben.
uniform vec4 color_arriba : source_color = vec4(0.015, 0.16, 0.22, 1.0);
uniform vec4 color_abajo : source_color = vec4(0.01, 0.05, 0.12, 1.0);
uniform vec4 color_cuadricula : source_color = vec4(0.15, 0.95, 0.85, 1.0);
uniform vec4 color_burbuja : source_color = vec4(0.65, 0.98, 1.0, 1.0);
uniform float densidad_cuadricula : hint_range(4.0, 64.0) = 28.0;
uniform float velocidad_burbujas : hint_range(0.0, 0.3) = 0.045;

float hash12(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

float burbuja(vec2 uv, vec2 centro, float radio) {
	float d = length(uv - centro);
	float borde = smoothstep(radio, radio * 0.82, d) - smoothstep(radio * 0.78, radio * 0.55, d);
	float brillo = smoothstep(radio * 0.35, 0.0, length(uv - centro - vec2(-radio * 0.35, -radio * 0.35)));
	return clamp(borde + brillo * 0.7, 0.0, 1.0);
}

void fragment() {
	vec2 uv = UV;
	vec3 color = mix(color_arriba.rgb, color_abajo.rgb, uv.y);

	// Cuadrícula fina de laboratorio.
	vec2 celda = fract(uv * vec2(densidad_cuadricula, densidad_cuadricula * 0.5625));
	vec2 linea = smoothstep(0.0, 0.045, celda) * smoothstep(1.0, 0.955, celda);
	float cuadricula = 1.0 - linea.x * linea.y;
	color = mix(color, color_cuadricula.rgb, cuadricula * 0.16);

	// Puntos luminosos en las intersecciones.
	vec2 nodo = abs(celda - 0.5);
	float punto = smoothstep(0.08, 0.0, max(nodo.x, nodo.y));
	color += color_cuadricula.rgb * punto * 0.10;

	// Burbujas deterministas que suben y se balancean.
	float burbujas = 0.0;
	for (int i = 0; i < 26; i++) {
		float fi = float(i);
		float semilla = hash12(vec2(fi, 7.31));
		float semilla2 = hash12(vec2(fi, 19.73));
		float radio = mix(0.008, 0.030, semilla2);
		float x = fract(semilla + sin(TIME * 0.35 + fi) * 0.012);
		float y = 1.08 - fract(semilla2 + TIME * velocidad_burbujas * mix(0.6, 1.5, semilla));
		burbujas += burbuja(uv, vec2(x, y), radio) * 0.55;
	}
	color = mix(color, color_burbuja.rgb, clamp(burbujas, 0.0, 1.0) * 0.45);

	// Viñeta suave para que las tarjetas respiren.
	float vineta = smoothstep(1.15, 0.35, length(uv - vec2(0.5, 0.45)));
	color *= mix(0.72, 1.05, vineta);

	COLOR = vec4(color, 1.0);
}
