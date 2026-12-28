shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back;

uniform vec4 blood_color : source_color = vec4(0.35, 0.01, 0.01, 1.0);
uniform float blood_amount : hint_range(0, 0.9) = 0;
uniform float edge_softness : hint_range(0.01, 0.5) = 0.08;
uniform sampler2D blood_mask : source_color, hint_default_black;
uniform sampler2D blood_gradient : source_color, hint_default_white;

void vertex() {}

void fragment() {
	float is_head = texture(blood_mask, UV).r;
	float grad = texture(blood_gradient, UV).r;
	float combined = is_head * mix(0.25,1.0, grad);
	float blood_factor = smoothstep(1.0 - blood_amount - edge_softness, 1.0 - blood_amount, combined);

	ALBEDO = mix(ALBEDO, blood_color.rgb, blood_factor);
	ALPHA = blood_factor;
	ROUGHNESS = 0.3;
	SPECULAR = 0.5;
	METALLIC = 0.7;
}
