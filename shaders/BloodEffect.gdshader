shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back;

uniform vec4 blood_color : source_color = vec4(0.35, 0.01, 0.01, 1.0);
uniform float blood_amount : hint_range(0, 0.9) = 0;
uniform float edge_softness : hint_range(0.01, 0.5) = 0.08;
uniform sampler2D blood_mask : source_color, hint_default_black;
uniform sampler2D blood_mask2 : source_color, hint_default_black;
uniform sampler2D blood_Pool : source_color;
uniform sampler2D blood_gradient : source_color, hint_default_white;

void vertex() {}

void fragment() {
	float is_head = texture(blood_mask, UV).r;
	float is_head2 = texture(blood_mask2, UV).r;
	float grad = texture(blood_gradient, UV).r;
	float grad2 = texture(blood_Pool, UV).r;
	
	float combined2 = is_head2 * mix(0.001,1, grad2);
	float combined = is_head * mix(0.25,1.0, grad);
	
	float blood_factor = smoothstep(1.0 - blood_amount - edge_softness, 1.0 - blood_amount, combined);
	float blood_factor2 = smoothstep(1.0 - blood_amount - edge_softness,1.0 - blood_amount, combined2);
	
	float AllCombined = blood_factor + mix(0.25,1.0, blood_factor2);
	ALBEDO = mix(ALBEDO, blood_color.rgb, AllCombined);
	ALPHA = AllCombined;
	ROUGHNESS = 0.3;
	SPECULAR = 0.5;
	METALLIC = 0.7;
}
