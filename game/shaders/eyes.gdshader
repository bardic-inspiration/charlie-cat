// The eyelids sweep over a curved eye. The pupil keeps its shape through a
// blink. Upper and lower lids meet on the same arc as the dozing expression,
// and what they cover is fur, lit like the rest of his face.
shader_type spatial;
render_mode cull_disabled, ambient_light_disabled, specular_disabled;
#include "res://shaders/coat.gdshaderinc"

uniform float side = 1.;
uniform float open = .83;
uniform float dilation = .81;
uniform vec2 gaze = vec2(0.);
uniform vec3 fur = vec3(.170,.163,.222);    // near the painted coat around the eye
varying vec2 pt;
varying vec3 tint;
varying float lid;
varying vec3 wn;

void vertex() {
    // The lens is skinned to the skull, so its own coordinates ride in the UVs.
    pt = vec2(UV.x-.5,.5-UV.y)*4.;
    wn = MODEL_NORMAL_MATRIX * NORMAL;
}
void fragment() {
    vec2 p = pt;
    float u = p.x*side;
    float y = p.y-.067*u;
    float arch = pow(max(0.,1.-u*u),.548);
    float crease = -.165*arch+.02*u;
    float top = mix(crease,arch,clamp(open*1.06,0.,1.));
    top += .08*arch*u*(1.-open)*smoothstep(.0,.17,open);
    float bottom = mix(crease,-arch,smoothstep(.0,.58,open));
    float stroke = mix(.115,.060,open)*sqrt(arch);
    float aa = clamp(fwidth(y),.011,.106);
    ALBEDO = vec3(1.);
    NORMAL *= sign(dot(NORMAL,VIEW)+1e-5);
    // Look up the shadow in front of the brow, which would darken every lid.
    LIGHT_VERTEX = VERTEX+NORMAL*.10;
    lid = max(smoothstep(top-aa*.5,top+aa*.5,y),1.-smoothstep(bottom-aa*.5,bottom+aa*.5,y));

    // Lashes: a dark line on the edge of the upper lid, a thin one below. The
    // fold over the lid shows while the eye is part open.
    float line = step(top,y)*(1.-smoothstep(stroke-aa*.5,stroke+aa*.5,y-top));
    line = max(line,step(y,bottom)*(1.-smoothstep(.026,.026+aa,bottom-y)));
    float fold = (1.-smoothstep(.0,.05+aa,abs(y-mix(top,arch,.62)-.02)))*smoothstep(.12,.34,arch-top)*smoothstep(.0,.35,open);
    float round_ = smoothstep(top,top+.7,y);
    vec3 cover = fur*(1.06-.16*round_)*(1.-.30*fold);
    cover = mix(cover,vec3(.066,.052,.105),clamp(line,0.,1.));

    float fade = smoothstep(-.79,.71,y);
    vec3 iris = mix(vec3(1.,.839,.352),vec3(.536,.79,.479),fade);
    iris += vec3(.132,.103,.056)*(1.-smoothstep(.24,.78,abs(y+.37)));
    iris *= 1.-.22*smoothstep(top-.39,top-.08,y);
    vec2 center = vec2(-.141*side,.011)+gaze;
    vec2 from = p-center;
    vec2 pupil = from/vec2(.528*dilation,.835);
    float d = length(pupil);
    vec3 black = mix(vec3(.115,.078,.161),vec3(.165,.177,.25),smoothstep(.0,.813,from.y));
    iris = mix(black,iris,smoothstep(.957-aa*.52,.99+aa*.52,d));
    iris += vec3(.045,.1,.068)*(1.-smoothstep(.025,.109,abs(d-1.08)));
    iris += vec3(.091,.037,.013)*(1.-smoothstep(.024,.11,abs(d-1.31)))*max(0.,-y);
    float sparkle = 1.-smoothstep(.114-aa*.5,.132+aa*.45,length((from-vec2(-.167,.344))*vec2(1.,.89)));
    float small = 1.-smoothstep(.03,.062+aa*.42,length(from-vec2(.174,-.349)));
    iris = mix(iris,vec3(1.,.997,.889),max(sparkle,small*.9));
    iris = mix(iris,vec3(.088,.065,.142),smoothstep(top-.056-aa*.4,top-.024+aa*.36,y));
    tint = mix(iris*sqrt(mix(1.,.94,evening)),cover,lid);
}
void light() {
    // Eyes glow a little in any light. Lids are shaded.
    vec3 c = coat_tone(tint,dot(NORMAL,LIGHT),1.,0.,ATTENUATION,wn.y);
    c = mix(tint,c,lid);
    DIFFUSE_LIGHT += c*c;
}
