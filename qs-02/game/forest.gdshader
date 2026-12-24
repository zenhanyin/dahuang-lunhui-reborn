shader_type spatial;
render_mode cull_disabled,specular_disabled;
uniform int mode;
varying vec3 pos;
float hash(vec2 p){
	vec3 h=fract(p.xyx*vec3(.1031,.103,.0973));
	h+=dot(h,h.yzx+33.33);
	return fract((h.x+h.y)*h.z);
}
float noise(vec2 p){
	vec2 i=floor(p),f=fract(p);
	f=f*f*(3.0-2.0*f);
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);
}
float seg(vec2 p,vec2 a,vec2 b){
	vec2 d=b-a;
	return length(p-a-d*clamp(dot(p-a,d)/dot(d,d),0.,1.));
}
void vertex(){
	pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
uniform float sunlit = 1.0;
void fragment(){
	if(mode==0 && pos.z< -10.35)discard;
	vec2 p=floor(pos.xz*24.)/24.;
	float z=p.y;
	float wave=.45*sin(.52*p.x)-.08*(p.x-8.);
	float d=abs(z-wave);
	float grains=hash(floor(p*24.));
	float n=noise(p*1.47)+.5*noise(p*3.7)+.31*noise(p*9.);
	float light=noise(p*.54)+.48*noise(p*1.6);
	vec3 c;
	if(mode==1){
		float r=TIME*.64;
		float f=noise(p*vec2(1.3,4.2)+vec2(-r,.25*sin(r+p.x*1.3)));
		float a=noise(p*vec2(4.,9.)+vec2(-1.31*r,r*.45));
		c=mix(vec3(.074,.334,.35),vec3(.166,.614,.509),smoothstep(.38,1.48,f+n*.52));
		c=mix(c,vec3(.39,.67,.31),smoothstep(1.07,2.3,d)*.56);
		c+=vec3(.34,.48,.39)*smoothstep(1.04,1.28,f*.72+a*.71);
		c+=vec3(.34,.61,.6)*smoothstep(1.98,2.15,d)*step(.41,a);
		c*=.90+.067*grains+.06*n;
		EMISSION=mix(vec3(.17,.31,.57),vec3(1.),sunlit)*c*.085;
	}else{
		float t=abs(p.x-7.95-.46*sin(z*.98));
		float fork=abs(abs(p.x-7.87)-clamp((6.52-abs(z))*1.03,0.,2.93));
		t=min(t+max(0.,6.-abs(z)),fork+.32);
		t=min(t,seg(p,vec2(-4.,9.),vec2(5.63,9.)));
		t=min(t,seg(p,vec2(5.63,9.),vec2(7.81,7.14)));
		float m=smoothstep(6.,16.,-z)*.8+.3*smoothstep(6.,10.,abs(p.x-8.));
		if(mode==2){
			t=abs(z+4.5-.12*sin(p.x*1.33));
			m=0.;
			if(p.x<25.7+(n-.84)*1.95)discard;
		}
		float l=smoothstep(.24,1.54,n);
		vec3 grass=mix(vec3(.295,.424,.123),vec3(.56,.665,.167),l);
		vec3 soil=mix(vec3(.78,.515,.291),vec3(.965,.717,.426),l);
		float edge=smoothstep(1.03,1.7,t+(n-.86)*.61+grains*.174);
		if(mode==3){
			float sun=COLOR.g;
			m=mix(.70,.01,sun);
			edge=smoothstep(.14,.76,1.-COLOR.r+(n-.9)*.46);
			float spot=smoothstep(.76,1.08,light)*sun;
			soil=mix(soil,vec3(.77,.73,.54),smoothstep(11.8,12.66,p.x)*smoothstep(18.2,19.7,-z)*smoothstep(-23.8,-22.7,z));
			grass=mix(grass,grass*vec3(.68,.87,1.3),1.-sun);
			soil*=.93+.18*spot;
			grass*=.9+.36*spot;
		}
		c=mix(soil,grass,edge);
		c=mix(c,vec3(.023,.139,.097),clamp(m,0.,.83));
		c*=.842+.171*smoothstep(.44,1.07,light)+.087*grains;
		if(grains>.974)c*=.854;
		EMISSION=mix(vec3(.17,.31,.57),vec3(1.),sunlit)*c*(mode==3 ? .065+.095*COLOR.g : .065);
	}
	ALBEDO=c;
}

