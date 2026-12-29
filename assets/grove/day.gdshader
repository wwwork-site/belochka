shader_type canvas_item;
render_mode unshaded;
uniform int trail;
uniform bool focus_mode = false;
uniform float river_y = 1.0;
uniform float seconds;
uniform vec2 shift;
uniform vec2 extent;

void fragment() {
	vec2 p = UV;
	float depth = max(0., p.y - river_y);
	if (depth > 0.) {
		p.y -= depth*1.9;
		p.x += sin(p.y*280.+seconds*3.)*.004+sin(p.y*569.-seconds*2.)*.002;
	}
	p = shift+p*extent;
	p.x = 1.0 - abs(mod(p.x,2.)-1.0);
	if (trail>=4) { p = vec2(float((trail-4)%2),float((trail-4)/2))*.5 + .006 + clamp(p,vec2(0.),vec2(1.))*.488; }
	// A world-space focal plane, independent of the canvas pixel density.
	float lod = (trail >= 4 ? 1.0 : 1.65) + (focus_mode ? .78 : 0.);
	vec3 c = textureLod(TEXTURE,p,lod).rgb;
	float green = max(0.,c.g-c.b);
	float light = dot(c,vec3(.28,.58,.14));
	if (trail >= 4) { c = mix(c,vec3(.25,.24,.34),.19); } else if (trail == 1) {
		// Ochre and rose, with copper leaves where the day plate was green.
		c = mix(vec3(.24,.09,.23),vec3(1.11,.83,.59),light);
		c += vec3(.98,-.29,-.64)*green;
	} else if (trail == 2) {
		c = mix(c*vec3(.75,.99,1.12),vec3(.37,.78,.89),.24);
		if (depth > 0.) c = mix(c,vec3(.015,.27,.44),.44+min(.5,depth*2.3));
	} else if (trail == 3) {
		float amber = smoothstep(.26,.52,c.r-c.b)*smoothstep(.75,1.,c.r);
		c = mix(vec3(.031,.032,.15),vec3(.41,.42,.70),light*light);
		c += vec3(.78,.44,.08)*amber;
	} else {
		c = mix(c,vec3(.34,.70,.65),.19);
	}
	float lum = dot(c,vec3(.26,.63,.11));
	vec3 mist = trail==3 || trail==7 ? vec3(.22,.22,.4) : vec3(.59,.74,.78);
	vec3 softened = mix(vec3(lum),c,.77);
	c = mix(softened,mist,.11+.16*smoothstep(.27,.85,UV.y));
	c *= 1.-.14*smoothstep(.24,.7,UV.y);
	if (focus_mode) {
		float luma = dot(c,vec3(.299,.587,.114));
		c = mix(c,vec3(luma),.47)*.59 + vec3(.045,.076,.095);
	}
	COLOR = vec4(c,1.);
}
