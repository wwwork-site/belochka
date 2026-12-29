shader_type spatial;
render_mode unshaded, cull_disabled;
uniform vec4 dye : source_color = vec4(1.);
uniform float gloss = 0.12;
void fragment(){
	vec3 n=normalize(NORMAL);
	vec3 l=normalize(vec3(-0.48,0.84,0.58));
	float lambert=clamp(dot(n,l)*0.68+0.54,0.,1.);
	float up=smoothstep(-.95,.68,n.y);
	vec3 ambient=mix(vec3(.46,.29,.42),vec3(.82,.82,.91),up);
	vec3 lit=dye.rgb * (ambient+.43*lambert*vec3(1.1,.95,.77));
	float edge=pow(1.-clamp(n.z,0.,1.),2.4);
	vec3 light=vec3(1.,.75,.38)*edge*smoothstep(-.2,.87,n.y-.62*n.x);
	float spec=pow(max(0.,dot(n,normalize(l+vec3(0.,0.,1.)))),gloss>.25?52.:12.);
	lit+=gloss*spec*vec3(1.,.89,.77)+.69*light;
	lit+=vec3(.11,.052,.021)*max(0.,-n.y);
	ALBEDO=lit;
}
