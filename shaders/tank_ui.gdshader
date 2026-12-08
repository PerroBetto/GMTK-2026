shader_type canvas_item;

uniform float liquid_level : hint_range(0.0, 1.0) = 0.5;

// Wave property
uniform float wave_amplitude : hint_range(0.0, 0.1) = 0.02;
uniform float wave_frequency : hint_range(0.0, 20.0) = 5.0;
uniform float wave_speed : hint_range(0.0, 5.0) = 2.0;

// Gravity property
uniform float gravity_angle : hint_range(-3.14159, 3.14159) = 0.0; // rotate in radian
uniform vec2 gravity_direction = vec2(0.0, 1.0);

// tank property
uniform float bottom = 117;
uniform float top = 9;
uniform float size = 128;

vec2 rotate(vec2 v, float angle) {
    float c = cos(angle);
    float s = sin(angle);
    return vec2(v.x * c - v.y * s, v.x * s + v.y * c);
}

void fragment() {
    vec2 uv = UV;
    vec2 centered_uv = uv - 0.5;
    vec2 rotated_uv = rotate(centered_uv, -gravity_angle);
    rotated_uv += 0.5;

    // Wave based on X in gravity coordinate
    float wave = sin(rotated_uv.x * wave_frequency + TIME * wave_speed) * wave_amplitude;
    float surface_y = ((bottom - ((bottom - top) * liquid_level))/size) + wave;
    if (rotated_uv.y <= surface_y) {
        COLOR = vec4(0.0, 0.0, 0.0, 0.0);
	} else {
		if(liquid_level < .40){
			COLOR = COLOR * vec4(1.0, 0.0, 0.0, 1.0);
		}
	}
}