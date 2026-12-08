//Adapted from: https://godotshaders.com/shader/simple-noise-overlay/
//This is the original shader used for the dirt overlay texture on terrain.
//It had issues with being in screen space UV, making transitions disorienting.
//See terrain_v2 for final used shader.
shader_type canvas_item;
uniform sampler2D normal;
uniform vec2 uv_scale = vec2(1,1);
uniform vec2 uv_offset = vec2(0,0);

void fragment()
{
	// wood texture
	vec2 wood_uv = SCREEN_UV * uv_scale + uv_offset;
	vec4 blend;
	blend = texture(normal, wood_uv);
	
	COLOR.rgb = blend.rgb;
}