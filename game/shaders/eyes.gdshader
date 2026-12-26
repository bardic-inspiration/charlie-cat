// The eyelids sweep over a curved eye. The pupil keeps its shape through a
// blink. Upper and lower lids meet on the same arc as the dozing expression.
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;

uniform float side = 1.;
uniform float open = .83;
uniform float dilation = .81;
uniform vec2 gaze = vec2(0.);
uniform float dusk = 0.;
uniform vec3 iris_low = vec3(1.,.839,.352);
uniform vec3 iris_high = vec3(.536,.79,.479);
uniform float pupil_height = .835;
varying vec2 pt;

void vertex() {
    pt = VERTEX.xy/vec2(.174,.163);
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
    float stroke = mix(.16,.052,open)*arch;
    if (y>top+stroke || y<bottom-.02) { discard; }
    float aa = clamp(fwidth(y),.011,.106);
    float fade = smoothstep(-.79,.71,y);
    vec3 iris = mix(iris_low,iris_high,fade);
    iris += vec3(.132,.103,.056)*(1.-smoothstep(.24,.78,abs(y+.37)));
    iris *= 1.-.22*smoothstep(top-.39,top-.08,y);
    vec2 center = vec2(-.141*side,.011)+gaze;
    vec2 from = p-center;
    vec2 pupil = from/vec2(.528*dilation,pupil_height);
    float d = length(pupil);
    vec3 black = mix(vec3(.115,.078,.161),vec3(.165,.177,.25),smoothstep(.0,.813,from.y));
    iris = mix(black,iris,smoothstep(.957-aa*.52,.99+aa*.52,d));
    iris += vec3(.045,.1,.068)*(1.-smoothstep(.025,.109,abs(d-1.08)));
    iris += vec3(.091,.037,.013)*(1.-smoothstep(.024,.11,abs(d-1.31)))*max(0.,-y);
    float sparkle = 1.-smoothstep(.114-aa*.5,.132+aa*.45,length((from-vec2(-.167,.344))*vec2(1.,.89)));
    float small = 1.-smoothstep(.03,.062+aa*.42,length(from-vec2(.174,-.349)));
    iris = mix(iris,vec3(1.,.997,.889),max(sparkle,small*.9));
    iris = mix(iris,vec3(.088,.065,.142),smoothstep(top-.056-aa*.4,top-.024+aa*.36,y));
    if (open<.048) {iris=vec3(.067,.052,.124);}
    ALBEDO = iris*iris*mix(1.,.94,dusk);
}
