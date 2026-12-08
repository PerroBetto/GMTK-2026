shader_type canvas_item;
render_mode blend_mix;

uniform float speed;
uniform float water_speed;
uniform float wave_length;
// screen textures
uniform sampler2D SCREEN: hint_screen_texture;

// noise to add some ripples
uniform sampler2D noise: repeat_enable;

uniform float scale_y;
uniform float zoom_y;
uniform float wave_power = .001;
uniform float distort = 50.0;

float waveInput(float input) {
	return sin(TIME*speed + (input*distort))*wave_power;
}

void vertex() {
	// Called for every vertex the material is visible on.
	//VERTEX.x += 10.0*sin(TIME + VERTEX.y/10.0);
}

void fragment() {
	// Called for every pixel the material is visible on.
	vec2 uv = UV;
	uv.x -= .004*cos((-TIME * water_speed) + VERTEX.y/wave_length);
	vec4 text = texture(TEXTURE, uv);
	
	vec2 n = texture(noise, uv).rg;
	
	float uv_height = (SCREEN_PIXEL_SIZE.y / TEXTURE_PIXEL_SIZE.y);
	vec2 reflection_uv =  vec2(SCREEN_UV.x+ waveInput(SCREEN_UV.x), (SCREEN_UV.y+waveInput(SCREEN_UV.y)) - (uv_height * UV.y * scale_y * zoom_y));
	reflection_uv.x -= .004*cos((-TIME * water_speed) + VERTEX.y/wave_length);
	
	vec4 reflection = texture(SCREEN, reflection_uv);
	
	vec2 pixel = UV / TEXTURE_PIXEL_SIZE;
	//pixel.y += floor(mod(pixel.x, 10.0)) * 10.0 * n.r;
	pixel.y -= 5.0 * water_speed * TIME;
	pixel.y += 10.0 *n.r;
	pixel = mod(pixel, 30.0);
	//pixel.y = pixel.y + sin(TIME);
	
	 //COLOR = vec4(uv, 1.0, 1.0);
	COLOR = reflection * text - vec4(0.0, 0.0, 0.0, 0.2);
	if (pixel.y < 6.0) {
		COLOR = COLOR + vec4(1.0, 1.0, 1.0, 0.0);
	}
	//COLOR = COLOR * vec4(pixel.x, pixel.y, 1.0, 1.0);
}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}
