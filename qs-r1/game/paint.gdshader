shader_type spatial;
render_mode cull_disabled, specular_disabled;
uniform bool portrait = false;
uniform bool ink = false;
uniform bool actor = false;
uniform bool cutaway = false;
uniform vec4 subject=vec4(0.);
uniform vec4 footing=vec4(0.);
uniform vec4 companion=vec4(0.);
varying vec3 pos;
varying vec3 world_pos;
varying flat float main_view;
float fleck(vec2 p) {
    vec3 p3 = fract(p.xyx * vec3(0.1031,0.1030,0.0973));
    p3 += dot(p3,p3.yzx+33.33);
    return fract((p3.x+p3.y)*p3.z);
}
uniform vec2 open_hem = vec2(0.0);
uniform bool feather_wrap = false;
uniform mat3 chest = mat3(1.0);
uniform vec2 elbow = vec2(1.0,0.0);
void vertex(){
    if (feather_wrap && VERTEX.y > .78) {
        vec3 hinge=vec3(0.,.78,0.);
        float influence=smoothstep(.78,.898,VERTEX.y);
        VERTEX=mix(VERTEX,chest*(VERTEX-hinge)+hinge,influence);
        NORMAL=normalize(mix(NORMAL,chest*NORMAL,influence));
    }
    // Sleeve03 is one continuous draw. Bend from inside the cuff.
    if (elbow.y < -.0001 && VERTEX.y < -.194) {
        mat2 bend=mat2(elbow,vec2(-elbow.y,elbow.x));
        vec2 joint=vec2(-.211,.003);
        float weight=smoothstep(.194,.324,-VERTEX.y);
        VERTEX.yz=mix(VERTEX.yz,bend*(VERTEX.yz-joint)+joint,weight);
        NORMAL.yz=mix(NORMAL.yz,bend*NORMAL.yz,weight);
        NORMAL=normalize(NORMAL);
    }
    if (VERTEX.y < .804 && (abs(open_hem.x)+abs(open_hem.y)) > .0001) {
        float side = smoothstep(-.054,.054,VERTEX.x);
        float bend = mix(open_hem.x,open_hem.y,side);
        float edge = 1.0-smoothstep(.54,.804,VERTEX.y);
        float face = smoothstep(-.068,.068,VERTEX.z);
        float pull = mix(min(bend,0.0),max(bend,0.0),face);
        if(feather_wrap && VERTEX.z > 0.0) {
            // The bias-cut front rides over the rising knee. Keep the belt fixed.
            float front = max(open_hem.x * (1.0-smoothstep(-.052,.115,VERTEX.x)),
                              open_hem.y * smoothstep(-.115,.052,VERTEX.x));
            float lift = smoothstep(.056,.216,front) * smoothstep(.0,.112,VERTEX.z);
            float skirt = 1.0-smoothstep(.746,.781,VERTEX.y);
            float ridge = smoothstep(.535,.732,VERTEX.y);
            pull = mix(pull,max(pull,front),lift);
            VERTEX.z += lift*skirt*mix(.079,.191,ridge);
            VERTEX.y += lift*skirt*mix(.111,.044,ridge);
        }
        VERTEX.z += .83*edge*pull;
        VERTEX.y += edge*abs(pull)*.46;
    }
    pos=VERTEX;
    main_view=dot(INV_VIEW_MATRIX[2].xyz,MAIN_CAM_INV_VIEW_MATRIX[2].xyz);
    world_pos=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
}
uniform float sunlit = 1.0;
// Only broad scenery can yield, and only along the main orthographic view.
float opening(vec4 feet,mat3 basis,float pitch) {
    vec3 rel=basis*(world_pos-feet.xyz);
    float h=rel.y;
    float depth=rel.z-h*pitch;
    if(depth<.08 || h<-.34 || h>1.65 || abs(rel.x)>.57) return 0.;
    float head=smoothstep(.65,1.05,h);
    float reach=.427+.052*head+.135*(1.-smoothstep(.0,.38,h));
    float tip=max(0.,max((h-1.08)/.54,(.12-h)/.46));
    float edge=1.-smoothstep(.49,1.,length(vec2(rel.x/reach,tip)));
    return edge*smoothstep(.08,.38,depth)*feet.w*.958;
}
// A short, flattened patch at ground level. No brightening or change to shadows.
float landing(vec4 feet,mat3 basis,float pitch){
    vec3 rel=basis*(world_pos-feet.xyz);
    float depth=rel.z-rel.y*pitch;
    if(depth<.10 || rel.y<-.48 || rel.y>.40 || abs(rel.x)>.76) return 0.;
    vec2 uv=vec2(rel.x/.76,(rel.y+.04)/.44);
    float edge=1.-smoothstep(.36,1.,dot(uv,uv));
    return edge*smoothstep(.10,.38,depth)*feet.w*.986;
}
uniform bool house_screen = false;
uniform float away = 0.0;
// LIGHT-01. All distances in town metres. +Z is the courtyard, -Z the high windows.
uniform vec3 morning_ray=vec3(0.);
uniform vec4 boot_a=vec4(0.);
uniform vec4 boot_b=vec4(0.);
float patch(vec2 p,vec2 halfsize,float blur){
    return 1.-smoothstep(0.,blur,length(max(abs(p)-halfsize,vec2(0.))));
}
float foot(vec2 p, float height,vec4 boot){
    vec2 q=p-boot.xy;
    float r=dot(q,q);
    return boot.w*(1.-smoothstep(.06,.23,abs(height-boot.z)))*
        (.38*(1.-smoothstep(.003,.031,r))+.22*(1.-smoothstep(.006,.145,r)));
}
float floor_ao(vec2 p){
    float border=min(2.94-abs(p.x),p.y+5.28);
    float ao=.39*(1.-smoothstep(0.,.52,border));
    ao+=.48*patch(p-vec2(-2.,-3.11),vec2(.78,1.32),.35);
    ao+= .24*patch(p-vec2(.12,-4.51),vec2(1.05,.42),.49);
    ao+=.34*patch(p-vec2(2.15,-4.67),vec2(.61,.45),.32);
    ao+=.46*patch(p-vec2(2.27,-2.46),vec2(.20,.14),.37);
    ao+=.45*patch(p-vec2(2.18,-1.81),vec2(.41,.06),.23);
    ao+=.46*patch(p-vec2(-2.34,-1.22),vec2(.15),.26);
    ao+=.43*patch(p-vec2(2.38,-.62),vec2(.29,.11),.26);
    ao+=.35*patch(vec2(abs(p.x)-1.01,p.y),vec2(.14),.28);
    ao+=.31*patch(p-vec2(1.37,-2.62),vec2(.13),.32);
    return min(.69,ao);
}
void morning(vec3 w, inout vec3 color, inout vec3 glow){
    vec2 p=w.xz-vec2(-10.55,14.50);
    float zone=max(patch(p-vec2(.6,-.4),vec2(3.6,5.3),1.5),
        patch(w.xz-vec2(1.,16.5),vec2(6.8,2.5),2.2));
    if(zone<.001||w.y>3.1)return;
    float day=smoothstep(.01,.28,morning_ray.y);
    float strength=day*zone;
    float room=patch(p-vec2(0.,-2.72),vec2(2.85,2.55),.49)*(1.-smoothstep(2.52,3.,w.y));
    float ao=0.;
    if(!actor && w.y<.43){
        ao=max(foot(w.xz,w.y,boot_a),foot(w.xz,w.y,boot_b));
        if(room>.0)ao+=floor_ao(p)*room;
        if(w.y<.14){
            ao+=.32*(1.-smoothstep(.85,1.23,length(w.xz-vec2(5.2,14.9))));
            ao+=.31*patch(w.xz-vec2(-12.5,15.46),vec2(.52,.18),.34);
            ao+=.28*patch(w.xz-vec2(-5.55,15.42),vec2(.45,.2),.34);
        }
    }
    vec3 key=vec3(0.);
    if(room>.0){
        // Indirect daylight through two north-facing openings. No direct sun from the north.
        float rear=p.y+5.29;
        float wx=abs(p.x)-1.47;
        float window=1.-smoothstep(.49,1.56,abs(wx));
        window*=1.-smoothstep(.06,2.82,length(vec2(rear,(w.y-1.89)*.79)));
        float slats=.94+.06*cos(wx*20.6)*(1.-smoothstep(.05,1.0,rear));
        float door=1.-smoothstep(.47,2.66,length(vec2(p.x,p.y*1.08)));
        vec3 tint=mix(vec3(.82,.91,1.06),vec3(.95,.98,1.04),actor?.68:.0);
        color*=mix(vec3(1.),tint,strength*room);
        key+=room*(vec3(.77,.57,.36)*window*slats+vec3(.52,.35,.195)*door+vec3(.35,.295,.232));
        if(!actor && w.y>.87&&w.y<.964 && abs(p.y+4.51)<.45){
            ao+=.43*patch(vec2(abs(p.x-.14)-.71,p.y+4.42),vec2(.04),.23);
            ao+=.35*patch(p-vec2(.19,-4.42),vec2(.06),.21);
        }
    }
    // Intersect the ray to the sun with the actual south door posts and lintel.
    if(p.y<.96 && p.y> -2.1 && abs(p.x)<3.1 && morning_ray.z>.01){
        float t=max(0.,-p.y)/morning_ray.z;
        vec2 hit=w.xy-vec2(-10.55,0.)+morning_ray.xy*t;
        float width=.055+t*.038;
        float portal=(1.-smoothstep(.87-width,.92+width,abs(hit.x)))*
            (1.-smoothstep(2.42,2.57,hit.y))*(1.-smoothstep(.1,.93,p.y));
        // Keep the aperture and direction; reduce the extra bounce at the sill.
        float mouth=1.-smoothstep(.12,1.16,abs(p.y));
        key*=1.-mouth*(actor?.72:.34)*portal;
        key+=vec3(.27,.174,.074)*portal*(1.-mouth*(actor?.84:.52));
    }
    if(actor){
        glow*=mix(vec3(1.),vec3(.62,.76,.99),strength);
        glow+=color*strength*(room*vec3(.243,.175,.143)+key*.42);
    }else{
        glow+=color*strength*key;
        color*=1.+strength*key*.34;
    }
    // Additional soft, short-range occlusion in the well's own shadow.
    if(!actor && w.y<.12 && w.x> -1.6 && w.z>10. && morning_ray.y>.05){
        vec2 sun=morning_ray.xz/max(morning_ray.y,.05);
        vec2 rel=w.xz-vec2(5.2,14.9);
        float slide=clamp(-dot(rel,sun)/max(.01,dot(sun,sun)),0.,.77);
        float stone=1.-smoothstep(.80,1.12,length(rel+sun*slide));
        float rails=patch(rel+sun*2.12,vec2(1.09,.042),.125);
        for(int i=0;i<2;i++){
            vec2 foot_rel=rel-vec2(float(i)*1.8-.9,0.);
            float f=clamp(-dot(foot_rel,sun)/max(.01,dot(sun,sun)),0.,2.12);
            rails=max(rails,1.-smoothstep(.046,.163,length(foot_rel+sun*f)));
        }
        float shade=max(stone*.36,rails*.29)*smoothstep(.8,1.14,length(rel));
        color*=1.-strength*vec3(1.,.86,.6)*shade;
    }
    float contact=1.-min(ao,.75)*zone;
    color*=contact;
    glow*=contact;
}
void fragment(){
    if(away>0.0 && main_view>.9999 && fleck(floor(FRAGCOORD.xy)) < away)discard;
    if(cutaway && COLOR.a>.99 && (subject.w>0. || companion.w>0. || footing.w>0.) &&
       main_view>.9999){
        float pitch=INV_VIEW_MATRIX[2].y/INV_VIEW_MATRIX[1].y;
        // In reverse, reveal ground leading up to the boots, not just their silhouette.
        if(house_screen && INV_VIEW_MATRIX[2].z < -.3 && subject.w>0.0) {
            vec3 ray=mat3(VIEW_MATRIX)*(world_pos-subject.xyz);
            float apron=length(vec2(ray.x/2.25,(ray.y+.22)/1.65));
            float edge=(1.-smoothstep(.48,1.,apron))*smoothstep(.18,.66,ray.z-ray.y*pitch);
            if(edge>0. && fleck(floor(FRAGCOORD.xy))<edge)discard;
        }
        float dissolve=subject.w>0.?opening(subject,mat3(VIEW_MATRIX),pitch):0.;
        if(footing.w>0.)dissolve=max(dissolve,landing(footing,mat3(VIEW_MATRIX),pitch));
        if(companion.w>0.)dissolve=max(dissolve,opening(companion,mat3(VIEW_MATRIX),pitch));
        if(dissolve>0. && fleck(floor(FRAGCOORD.xy))<dissolve)discard;
    }
    vec3 col=COLOR.rgb;
    vec2 q=pos.xz+vec2(0.28,0.77)*pos.y;
    float grain=fleck(floor(q*18.0))-.5;
    if(!actor){
        col*=1.0+grain*.092+(fleck(floor(q*6.0))-.5)*.053;
        if(ink){
            float warm=smoothstep(.045,.18,col.r-col.b);
            float green=smoothstep(.01,.11,col.g-col.r);
            float value=dot(col,vec3(.27,.6,.13));
            vec3 mineral=mix(vec3(.29,.46,.49),vec3(1.0,.908,.716),smoothstep(.41,.96,value));
            vec3 glaze=mix(mineral,mix(col,vec3(1.,.905,.706),smoothstep(.57,.86,value)*.69),warm);
            glaze=mix(glaze,vec3(.078,.247,.225)+vec3(.43,.47,.40)*value,green);
            float stone=(1.0-smoothstep(.03,.135,abs(col.r-col.g)))*smoothstep(.35,.56,value);
            glaze=mix(glaze,vec3(.735,.883,.979)*value,stone*.77);
            float brush=fleck(floor(vec2(q.x*5.0,q.y*31.0+sin(q.x*4.0)*2.1+q.x*7.0)));
            col=mix(col,glaze,.88)*(1.+(brush-.5)*.12);
        }
    }
    ALBEDO=col*(actor ? 0.92 : 0.848);
    vec3 fill=vec3(0.);
    if(actor) fill=mix(vec3(.19,.31,.56),vec3(1.),sunlit)*col*(portrait ? vec3(.47,.385,.325) : vec3(.14));
    if(morning_ray.y!=0.)morning(world_pos,ALBEDO,fill);
    EMISSION=fill;
}
