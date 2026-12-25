shader_type spatial;
render_mode cull_disabled, ambient_light_disabled, specular_disabled;

// All pigments come from Blender. Work in an approximate perceptual space
// for the ramps, then return linear light to the mobile renderer.
#include "res://shaders/acting.gdshaderinc"
uniform sampler2D paper : repeat_enable, filter_linear_mipmap;
uniform sampler2D contacts : repeat_disable, filter_linear;
uniform bool actor = false;
uniform bool detail = false;
uniform bool lit_glass = false;
uniform bool leaves = false;
uniform bool carton = false;
uniform bool pavement = false;
uniform bool deck = false;
uniform float cat_height = 0.;
uniform float brush : hint_range(0,2) = 1.;
uniform float dawn = 0.;
uniform float evening : hint_range(0,1) = 0.;
uniform float steps : hint_range(0,1) = 1.;
uniform float shade : hint_range(0.,1.) = .7;
uniform float wash : hint_range(0.,1.) = 0.;
uniform bool napping = false;
uniform bool walking = false;
uniform vec3 body_shadow;
uniform vec3 feet[4];
uniform int vignette = 0;
uniform vec2 charlie = vec2(-.48,.7);
uniform vec2 tin = vec2(1.34,.12);
uniform float phase = 0.;
// Places away from Giovanni's bring their own lamps. Each one is a center and a reach.
uniform bool kitchen = true;
uniform bool lantern = false;
uniform float dapple : hint_range(0.,1.) = 1.;
uniform int lamp_count = 0;
uniform vec4 lamps[6];

varying vec3 pigment;
varying vec3 pos;
varying vec3 wn;
varying float cast;
varying float ao;
varying float lamp;
varying float texture_mark;

void vertex() {
    gesture(VERTEX,NORMAL);
    pos = (MODEL_MATRIX * vec4(VERTEX,1.)).xyz;
    if (leaves) {
        VERTEX.x += sin(phase*1.1+pos.z*3.2+pos.x)*.023;
        VERTEX.y += sin(phase*1.8+pos.x*3.7+pos.z*2.)*.02;
    }
    wn = MODEL_NORMAL_MATRIX * NORMAL;
}

float oval(vec2 p, vec2 r) {
    vec2 st = p/r;
    return exp(-dot(st,st));
}
void fragment() {
    pigment = sqrt(max(COLOR.rgb,vec3(.0001)));
    cast = 1.;
    ao = 0.;
    texture_mark = 0.;
    lamp = 0.;
    ALBEDO = vec3(1.);
    if (!actor) {
        // Project two independent scales of tooth and broken strokes.
        vec3 axis=abs(wn);
        vec2 uv=axis.y>.66 ? pos.xz : vec2(axis.z>axis.x?pos.x:pos.z, pos.y);
        vec3 grain = texture(paper,uv*.274).rgb-.5;
        vec3 stamp = texture(paper,uv*.62+.13*grain.g+vec2(.53,.19)).rgb-.5;
        texture_mark = dot(grain,vec3(.123,.157,.061))+dot(stamp,vec3(.034,.04,.025));
        // Broad drifts of moving shade on the street, broken up by leaves.
        vec2 g = pos.xz + pos.y*vec2(.74,-.5);
        vec2 offset = .009*vec2(sin(phase*.71+g.x*1.5),cos(phase*.42+g.y*1.19));
        vec3 crown = texture(paper,g*.064+offset).rgb;
        float edge = length((g-vec2(.04,-.31))*vec2(.123,.173));
        float cover = dapple*smoothstep(.27,.75,edge+.28*(crown.r-.5));
        float breakup = smoothstep(.25,.53, .58*crown.b+.31*crown.r+.11*grain.r+.08*grain.b+.09);
        float patch = smoothstep(.36,.64,crown.r+.26*crown.b-.08);
        cast = 1.-shade*cover*(.19+.54*breakup+.28*patch);
        if(pavement) {
            ao = texture(contacts,pos.xz*.05+.5).r;
            if(walking) {
                vec2 p=pos.xz-charlie;
                vec2 dir=body_shadow.xy;
                ao += oval(vec2(dot(p,dir),dot(p,dir.yx*vec2(-1.,1.))),vec2(.912,.385))*body_shadow.z;
                for (int i=0;i<4;++i) {
                    ao+=oval(pos.xz-feet[i].xy,vec2(.182,.167))*feet[i].z;
                }
                if(vignette==1) {
                    ao+=oval(pos.xz-vec2(-4.292,1.701),vec2(.479,.479));
                    ao+=oval(pos.xz-vec2(-5.06,1.109),vec2(.89,.403));
                }
                if(vignette==2) ao+=oval(pos.xz-vec2(2.66,1.65),vec2(1.,.48));
                if(vignette==3) ao+=oval(pos.xz-vec2(4.434,1.847),vec2(1.755,1.01));
            } else {
                ao += oval(pos.xz-charlie,vec2(.637,.443))*.86;
                ao += oval(pos.xz-charlie-vec2(-.754,-.354),vec2(.47,.235))*.53;
            }
            if (napping) ao += oval(pos.xz-vec2(-.616,1.231),vec2(1.354,.63));
            ao += oval(pos.xz-tin,vec2(.579,.54))*.935;
        } else {
            ao = .35*(1.-smoothstep(.0,.53,pos.y));
        }
        if(deck && pos.y>.91) {
            ao+=oval(pos.xz-charlie,vec2(.953,.354))*.84*(1.-smoothstep(.021,.798,abs(cat_height-.939)));
            for (int i=0;i<4;++i) ao+=oval(pos.xz-feet[i].xy,vec2(.202,.177))*feet[i].z;
        }
        if(lit_glass){
            float glow = smoothstep(.865,.94,pigment.r)*smoothstep(.54,.816,pigment.g);
            float glass = 1.-smoothstep(.74,.83,abs(pos.y-1.91));
            float door = smoothstep(2.,2.12,pos.y)*(1.-smoothstep(2.98,3.04,pos.y));
            lamp=glow*(pos.x < -2.1?door:glass)*smoothstep(2.85,3.08,-pos.z);
        }
        if(lantern) lamp=smoothstep(.865,.94,pigment.r)*smoothstep(.54,.816,pigment.g)*(1.-smoothstep(.72,.9,pigment.b));
    }
}
void light() {
    float n = dot(NORMAL,LIGHT);
    float facing = clamp(dot(NORMAL,VIEW),0.,1.);
    float rough = texture_mark*brush;
    float lighting = smoothstep(-.23,.83,n+rough)*ATTENUATION;
    float band = .43*smoothstep(-.12,.03,n+rough)+.57*smoothstep(.5,.63,n+rough);
    float sun = mix(lighting,band*ATTENUATION,.48*steps)*clamp(cast,0.,1.);
    vec3 c=pigment;
    float edge = 1.-smoothstep(.1,.39,facing);
    if (actor) {
        float cel = .58*smoothstep(-.19,-.15,n) + .42*smoothstep(.58,.61,n);
        float lum=mix(clamp(n*.75+.38,0.,1.),cel,steps);
        if (detail) {lum = .77+.23*lum;}
        c *= mix(vec3(.66,.63,.79),vec3(1.12,1.07,1.08),lum);
        if (!detail){
            c+=vec3(.23,.141,.076)*edge*smoothstep(.0,.61,n);
            c = mix(c,c*vec3(.65,.67,.97) + (vec3(.024,.043,.104)+edge*vec3(.128,.245,.28))*lum,evening);
            c+=vec3(.061,.026,.024)*wash;
            c+=dawn*(vec3(.022,.012,.048)+edge*vec3(.27,.104,.053)*smoothstep(-.16,.46,n));
            c+=vec3(.24,.124,.027)*evening*edge*smoothstep(.14,.62,wn.y);
        }
    } else {
        vec3 cool = c*vec3(.61,.594,.726)+vec3(.078,.058,.105);
        vec3 warm = c*vec3(1.126,1.044,.886)+vec3(.084,.066,.042);
        vec3 day = mix(cool,warm,sun);
        vec3 pastel = mix(c*vec3(.61,.70,.742)+vec3(.097,.11,.091), c*vec3(.93,.97,.84)+vec3(.142,.132,.104),sun);
        float value = dot(pastel,vec3(.26,.59,.15));
        pastel = mix(pastel,vec3(value)*vec3(1.02,1.,.93),.19);
        // Low evening sun gives way to a pool of tungsten under the awning.
        vec3 p = pos-vec3(-.55,1.93,-3.);
        vec3 q = pos-vec3(-3.21,2.32,-3.09);
        float pool = kitchen ? exp(-dot(p*p,vec3(.242,.215,.192)))+exp(-dot(q*q,vec3(.551,.27,.31))) : 0.;
        float spill = kitchen ? oval(pos.xz-vec2(-.22,-1.3),vec2(2.38,1.693)) : 0.;
        for (int i=0;i<lamp_count;++i) {
            vec3 away = (pos-lamps[i].xyz)/lamps[i].w;
            pool += exp(-dot(away,away));
        }
        float gold = clamp(.826*pool+.71*spill+lamp,0.,1.);
        float v = dot(c,vec3(.299,.49,.211));
        vec3 moon = mix(c,vec3(v),.352)*mix(vec3(.288,.267,.546),vec3(.434,.614,.932),sun)+vec3(.038,.036,.113);
        moon += edge*max(n,0.)*vec3(.04,.11,.21);
        vec3 night = mix(moon,c*vec3(1.012,.826,.56)+vec3(.199,.083,.024),gold);
        c = mix(mix(day,pastel,wash),night,evening);
        vec3 first_light = mix(c*vec3(.55,.526,.636)+vec3(.062,.054,.124),warm*vec3(1.04,.863,.94)+vec3(.063,.053,.06),sun);
        first_light += vec3(.22,.099,.049)*pool+vec3(.156,.067,.045)*spill;
        c = mix(c,first_light,dawn);
        if (carton) {
            float inside = (1.-smoothstep(.85,1.13,pos.y))*smoothstep(.02,.749,-pos.z-.34*(pos.x+3.65));
            c = c*(1.063+.028*wn.y)*(1.-.46*inside);
        }
        c *= 1.-min(1.,ao)*vec3(.468,.513,.428);
        c += vec3(1.,.92,.682)*rough*(.364+c*.789)*(1.-.39*evening);
        c += lamp*vec3(.32,.261,.113)*(.68+evening);
        c += vec3(.095,.039,.011)*pool*(1.-evening);
        c += vec3(.058,.029,.0)*smoothstep(.788,1.02,sun);
    }
    c=max(c,vec3(.001));
    DIFFUSE_LIGHT += c*c;
}
