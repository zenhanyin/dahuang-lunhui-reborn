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
void vertex(){
    if (VERTEX.y < .804 && (abs(open_hem.x)+abs(open_hem.y)) > .0001) {
        float side = smoothstep(-.054,.054,VERTEX.x);
        float bend = mix(open_hem.x,open_hem.y,side);
        float edge = 1.0-smoothstep(.54,.804,VERTEX.y);
        float face = smoothstep(-.068,.068,VERTEX.z);
        float pull = mix(min(bend,0.0),max(bend,0.0),face);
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
void fragment(){
    if(cutaway && COLOR.a>.99 && (subject.w>0. || companion.w>0. || footing.w>0.) &&
       main_view>.9999){
        float pitch=INV_VIEW_MATRIX[2].y/INV_VIEW_MATRIX[1].y;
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
    if(actor) EMISSION=mix(vec3(.19,.31,.56),vec3(1.),sunlit)*col*(portrait ? vec3(.47,.385,.325) : vec3(.14));
}
