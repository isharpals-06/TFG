shader_type canvas_item;

uniform bool mist_mantle = false;
varying vec4 draw_tint;

void vertex() {
	draw_tint = COLOR;
}

void fragment() {
	vec4 pixel = texture(TEXTURE, UV);
	// Select the olive cloth/moss range, leaving warm skin, leather and ink alone.
	bool cloth = pixel.g >= pixel.r * 0.90 && pixel.g > pixel.b * 1.10 && pixel.g - pixel.b > 0.055;
	if (mist_mantle && cloth) {
		float shade = max(pixel.r, pixel.g);
		pixel.rgb = min(vec3(1.0), vec3(shade * 0.82, shade * 0.99, shade * 1.18));
	}
	COLOR = pixel * draw_tint;
}
