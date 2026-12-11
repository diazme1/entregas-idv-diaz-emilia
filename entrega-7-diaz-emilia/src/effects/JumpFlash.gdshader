shader_type canvas_item;

uniform float flash : hint_range(0.0, 1.0) = 0.0;
uniform vec4 tint : source_color = vec4(0.57, 0.97, 0.87, 1.0);

void fragment() {
	COLOR.rgb = mix(COLOR.rgb, tint.rgb, flash);
}
