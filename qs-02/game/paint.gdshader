shader_type spatial;
render_mode cull_disabled, specular_disabled;
uniform bool portrait = false;
uniform bool ink = false;
uniform bool actor = false;
uniform bool cutaway = false;
uniform vec2 focus;
uniform float radius;
uniform float hero_depth;
varying vec3 pos;
varying float zdist;
float fleck(vec2 p) {
    vec3 p3 = fract(p.xyx * vec3(0.1031,0.1030,0.0973));
    p3 += dot(p3,p3.yzx+33.33);
    return fract((p3.x+p3.y)*p3.z);
}
void vertex(){
    pos=VERTEX;
    zdist=-(MODELVIEW_MATRIX*vec4(VERTEX,1.0)).z;
}
uniform float sunlit = 1.0;
void fragment(){
    if(cutaway && zdist < hero_depth-0.42){
        float r=length((SCREEN_UV-focus)*vec2(VIEWPORT_SIZE.x/VIEWPORT_SIZE.y,1.0));
        float dissolve=1.0-smoothstep(radius*0.57,radius,r);
        if(fleck(floor(FRAGCOORD.xy))<dissolve*0.995) discard;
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

