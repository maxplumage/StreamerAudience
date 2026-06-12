// Code yoinked from https://www.reddit.com/r/godot/comments/fpc10j/extend_the_pixalize_shader_from_the_demo_project/
// with some added code to display portions of the image.
// TODO: Loading portion was coded with the chunk set to 0.1. It breaks when chunk is not 0.1.
shader_type canvas_item;

uniform float size_x = 0.006;
uniform float size_y = 0.006;
uniform float load_progress = 1.0;
uniform float chunk = 0.1;

const float valuesPerComponent = 3.0;
const float maxComponentValue = valuesPerComponent - 1.0;
const float invMaxComponentValue = 1.0 / maxComponentValue;



void fragment() {
	vec2 uv = UV;
	vec2 size_actual = vec2(size_x, size_y) + (vec2(size_x, size_y) * ceil((1.0 - load_progress) / 0.33));
	uv -= mod(uv, size_actual);
	COLOR.rgb = textureLod(TEXTURE, uv, 0.0).rgb;
	COLOR = invMaxComponentValue * round(maxComponentValue * COLOR);
	
	if (all(equal(COLOR.rgb, vec3(0.0))) == true) {
		discard;
	}
	
	// This took me 2.5 hours to figure out.
	// Man, do I need to learn how to shader and/or math.
	float x_pos = (min(1.0, load_progress * 3.00) / chunk) * 0.1;
	float y_pos = floor(min(1.0, load_progress * 3.00) / chunk) * 0.1;
	
	if (UV.y >= y_pos && UV.x >= floor(mod(x_pos, chunk) / 0.01) * 0.1) {
		discard;
	}
	
	if (UV.y >= y_pos + chunk) {
		discard;
	}
}
