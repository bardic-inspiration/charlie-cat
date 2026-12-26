shader_type spatial;
render_mode ambient_light_disabled, specular_disabled, cull_disabled;

uniform sampler2D paper : repeat_enable, filter_linear_mipmap;
uniform bool ledge;
uniform vec3 tint = vec3(1.);
uniform vec3 horizon = vec3(.962,.764,.551);
uniform float dusk;
uniform vec2 footprint;
uniform float span = .57;
varying vec3 pos;
varying vec3 pigment;

void vertex() {
    pos = (MODEL_MATRIX * vec4(VERTEX,1.)).xyz;
}
void fragment() {
    pigment = sqrt(COLOR.rgb);
    ALBEDO = vec3(1.);
}
void light() {
    vec2 uv = ledge ? pos.xz : pos.xy;
    vec3 brush = texture(paper, uv * .36).rgb - .5;
    vec3 c = pigment;
    if (ledge) {
        vec2 p = (uv - footprint)/vec2(span,.43);
        float contact = exp(-dot(p,p));
        float sun = smoothstep(.1,.67,dot(NORMAL,LIGHT))*ATTENUATION;
        c *= mix(vec3(.69,.67,.79),vec3(1.08,1.04,.96),sun);
        c *= 1. - contact*.42;
        c *= mix(tint,vec3(1.),.46);
    } else {
        float air = .18 + .111*(-pos.z-2.);
        float high = smoothstep(.08,1.55,pos.y);
        if (pos.z < -4.96) {
            c = mix(horizon,pigment,high);
        } else {
            vec3 veil = mix(horizon,vec3(.72,.69,.66),high);
            c = mix(c,veil,air);
        }
        c *= tint;
        // Some small windows pick up the yellow of the streetlights at dusk.
        float lamps = step(.79,pigment.r)*step(pigment.b,.63)*step(-4.45,pos.z);
        c = mix(c,vec3(.982,.704,.37),lamps*dusk*.8);
    }
    c += dot(brush,vec3(.073,.062,.043));
    DIFFUSE_LIGHT += c*c;
}
