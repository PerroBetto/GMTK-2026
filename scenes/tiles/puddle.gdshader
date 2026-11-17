shader_type canvas_item;
render_mode blend_mix;

uniform float split;
uniform float speed;
// screen textures
uniform sampler2D SCREEN: hint_screen_texture;

// noise to add some ripples
uniform sampler2D noise: repeat_enable;
uniform float dampen;

//float wave(float input) {
	//return(sin(TIME * speed + input) + 1.0)/2.0;
//}
//
//vec4 wave(vec4 input) {
	//return(sin(TIME * speed) + 1.0)/2.0 * input;
//}
//
//float loop(float input) {
	//return mod(input + TIME * speed, split);
//}
//
//vec2 loop(vec2 input) {
	//return mod(input + TIME * speed, split);
//}

uniform float scale_y;
uniform float zoom_y;

void vertex() {
	// Called for every vertex the material is visible on.
	//VERTEX.y += wave(VERTEX.x);
}

uniform float wave_power = .001;
uniform float distort = 50.0;

float waveInput(float input) {
	return sin(TIME*speed + (input*distort))*wave_power;
}

void fragment() {
	// Called for every pixel the material is visible on.
	vec2 uv = UV;
	vec4 text = texture(TEXTURE, uv);
	
	vec2 n = texture(noise, uv).rg;
	
	float uv_height = (SCREEN_PIXEL_SIZE.y / TEXTURE_PIXEL_SIZE.y);
	vec2 reflection_uv =  vec2(SCREEN_UV.x+ waveInput(SCREEN_UV.x), (SCREEN_UV.y+waveInput(SCREEN_UV.y)) - (uv_height * UV.y * scale_y * zoom_y));
	
	vec4 reflection = texture(SCREEN, reflection_uv);
	
	COLOR = reflection * text - vec4(0.0, 0.0, 0.0, 0.2);
}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}
