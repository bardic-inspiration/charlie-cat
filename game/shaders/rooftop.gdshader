shader_type spatial;
render_mode ambient_light_disabled, specular_disabled, cull_disabled;

uniform sampler2D paper : repeat_enable, filter_linear_mipmap;
uniform bool ledge;
uniform vec3 tint = vec3(1.);
uniform vec3 horizon = vec3(.99,.81,.61);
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
        float air = .25 + .10*(-pos.z-2.);
        c = mix(c,horizon,air);
        c += .085*smoothstep(.69,1.74,pos.y);
        c *= tint;
    }
    c += dot(brush,vec3(.096,.079,.044));
    DIFFUSE_LIGHT += c*c;
}
