shader_type canvas_item;
render_mode unshaded, blend_premul_alpha;
uniform float edge_strength = 0.5;
varying vec4 modulate_color;
void vertex(){
	modulate_color = COLOR;
}
void fragment(){
	vec2 px = max(fwidth(UV),TEXTURE_PIXEL_SIZE);
	vec2 a = px*.24;
	vec4 c = (texture(TEXTURE,UV+a) + texture(TEXTURE,UV-a)
	        + texture(TEXTURE,UV+vec2(a.x,-a.y)) + texture(TEXTURE,UV+vec2(-a.x,a.y)))*.25;
	vec2 o = px*1.15;
	float foot = texture(TEXTURE,UV+vec2(0.,-o.y)).a;
	float side = max(texture(TEXTURE,UV+vec2(o.x,0.)).a,texture(TEXTURE,UV-vec2(o.x,0.)).a);
	float cap = texture(TEXTURE,UV+vec2(0.,o.y)).a;
	float rim = max(max(foot,side),cap)*(1.-c.a)*edge_strength;
	c.rgb += mix(vec3(.12,.046,.105),vec3(1.,.87,.59),cap*(1.-foot))*rim;
	c.a += rim;
	COLOR=vec4(c.rgb*modulate_color.rgb*modulate_color.a,c.a*modulate_color.a);
}
