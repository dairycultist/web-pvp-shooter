shader_type spatial;

uniform sampler2D tex0 : source_color, repeat_enable;
uniform sampler2D tex1 : source_color, repeat_enable;

// what would be cool is a third tex for walls (detected via normals) and it
// also uses a normal map so you get "grass on top of cobbles but not under" type effect

void fragment() {
	ALBEDO = mix(texture(tex0, UV).rgb, texture(tex1, UV).rgb, COLOR.r);
}
