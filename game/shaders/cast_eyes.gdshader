shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;

// The eyelid is a single brush stroke sliding over a flat painted eye.
// A high outer corner gives a listening squint. Lean the other way for worry.
uniform float side = 1.;
uniform float open = .8;
uniform float cant = .06;
uniform vec2 gaze = vec2(0.);
uniform vec3 paper = vec3(.985,.893,.706);
uniform vec2 pupil = vec2(.314,.487);
varying vec2 pt;

void vertex() {
    pt = VERTEX.xy/vec2(.174,.163);
}
void fragment() {
    float u = pt.x*side;
    float y = pt.y-.067*u;
    float span = pow(max(0.,1.-u*u),.548);
    float crease = -.13*span + .04*u;
    float top = mix(crease, min(span,1.69*open-.62+cant*u-.08*u*u),smoothstep(.0,.33,open));
    float bottom = mix(crease,-span,smoothstep(.02,.61,open));
    float w = .152*span + .026;
    float aa = clamp(fwidth(y),.01,.11);
    if (y > top || y < min(bottom,top-w)) { discard; }
    vec3 ink = vec3(.133,.093,.143);
    vec2 center = gaze+vec2(-.127*side,-.068);
    float dist = length((pt-center)/pupil);
    float lid = min((top-y-w),y-bottom-.054);
    vec3 cell = paper * mix(.91,1.,smoothstep(.14,.23,top-y));
    cell = mix(ink,cell,smoothstep(1.-aa,1.+aa,dist));
    cell = mix(ink,cell,smoothstep(-aa,aa,lid));
    if (open<.08) cell = ink;
    ALBEDO = cell*cell;
}
