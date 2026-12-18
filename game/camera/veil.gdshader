shader_type spatial;
render_mode shadows_disabled;
uniform vec4 tint : source_color;
uniform vec2 center;
uniform float strength;
uniform float aspect;

void fragment() {
	vec2 offset = (SCREEN_UV - center) * vec2(aspect, 1.0);
	float cut = (1.0 - smoothstep(0.075, 0.145, length(offset))) * strength;
	float pattern = fract(52.982 * fract(dot(floor(FRAGCOORD.xy), vec2(0.06711056, 0.00583715))));
	if (pattern < cut) { discard; }
	ALBEDO = tint.rgb;
	ROUGHNESS = 0.94;
}
