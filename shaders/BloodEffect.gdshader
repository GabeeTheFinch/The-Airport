shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back;

uniform vec4 blood_color : source_color = vec4(0.35, 0.01, 0.01, 1.0);
uniform float blood_amount : hint_range(0, 0.9) = 0;
uniform float splatter_scale : hint_range(0.1, 50.0) = 25.0; // Higher = smaller splatters
uniform float edge_softness : hint_range(0.01, 0.5) = 0.08;
uniform float move_speed : hint_range(0.0, 1.0, 0.1) = 0.05;
uniform sampler2D blood_mask : source_color, hint_default_black;
uniform sampler2D blood_waves : source_color;
uniform sampler2D blood_gradient : source_color, hint_default_white;

varying vec3 rest_pos;

// Fast 3D hash and value noise
//float hash31(vec3 p) {
//	p = fract(p * 0.1031);
//	p += dot(p, p.yzx + 33.33);
//	return fract((p.x + p.y) * p.z);
//}

//float noise3d(vec3 x) {
//	vec3 i = floor(x);
//	vec3 f = fract(x);
//	f = f * f * (3.0 - 2.0 * f);
//
//	return mix(
//		mix(mix(hash31(i + vec3(0,0,0)), hash31(i + vec3(1,0,0)), f.x),
//			mix(hash31(i + vec3(0,1,0)), hash31(i + vec3(1,1,0)), f.x), f.y),
//		mix(mix(hash31(i + vec3(0,0,1)), hash31(i + vec3(1,0,1)), f.x),
//			mix(hash31(i + vec3(0,1,1)), hash31(i + vec3(1,1,1)), f.x), f.y),
//		f.z
//	);
//}

// Layered noise for organic blood splatter shapes
//float fbm(vec3 p) {
//	float v = 0.0;
//	float amp = 0.5;
//	for (int i = 0; i < 3; i++) {
//		v += amp * noise3d(p);
//		p *= 2.05;
//		amp *= 0.5;
//	}
//	return v;
//}

void vertex() {
	// Read the locked rest-pose position baked in Step 1
	rest_pos = CUSTOM0.xyz;
}

void fragment() {
	float is_head = texture(blood_mask, UV).r;
	float grad = texture(blood_gradient, UV).r;
	float combined = is_head * mix(0.25,1.0, grad);
	vec2 test = vec2(rest_pos.x,rest_pos.y) + TIME * move_speed;
	vec4 col = texture(blood_waves, test);
	float blood_factor = smoothstep(1.0 - blood_amount - edge_softness, 1.0 - blood_amount, combined);
	//float mask = fbm(rest_pos * splatter_scale);

	// float alpha = smoothstep(1.0 - blood_amount - edge_softness, 1.0 - blood_amount, mask);
	// alpha *= step(0.001, blood_amount);

	//ALBEDO = blood_color.rgb * col.rgb;
	vec3 color = blood_color.rgb * col.rgb;
	ALBEDO = mix(ALBEDO, color.rgb, blood_factor);
	ALPHA = blood_factor;
	ROUGHNESS = 0.3;
	SPECULAR = 0.5;
	METALLIC = 0.7;
}
