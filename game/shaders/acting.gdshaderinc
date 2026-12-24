// Shared between the paint and ink passes. Local Y is height.
// A sweep through shoulder, elbow and wrist lets the toes keep a rigid shape.
uniform int motion = 0;
uniform float lift = 0.;
uniform vec3 wrist;
uniform vec3 elbow;
uniform vec3 knuckle;
uniform vec2 curl;
// A single coat carries the spine, legs and tail. Both passes get
// four records per leg in front L/R, back L/R order. The fourth components
// hold toe rotation and the two rest coordinates of the wrist or hock.
uniform vec4 gait[16];
uniform vec3 chest;
uniform vec3 pelvis;
uniform vec3 lumbar;
uniform vec4 saddle; // shoulder roll, hip roll, shoulder slide, hip slide
uniform vec3 tail_base;
uniform mat3 tail_rotation;

vec3 spine_offset(vec3 p) {
    float u = smoothstep(-.61,.55,p.z);
    float middle = 1.-smoothstep(.0,.66,abs(p.z+.019));
    vec3 move = mix(pelvis,chest,u) + middle*lumbar;
    float side = clamp(p.x*3.1,-1.,1.);
    vec2 roll = mix(saddle.yw,saddle.xz,u);
    float upper = smoothstep(.65,1.33,p.y);
    move.yz += side*roll*vec2(.54+.46*upper,upper);
    return move;
}

vec3 hermite(vec3 a,vec3 b,vec3 da,vec3 db,float t) {
    return mix(a,b,t*t*(3.-2.*t))+t*(1.-t)*((1.-t)*da-t*db);
}

vec3 leg_offset(vec3 p) {
    bool hind = p.z<0.;
    int k = (hind ? 8 : 0)+(p.x>0. ? 4 : 0);
    vec3 toe = gait[k].xyz;
    vec3 ankle = gait[k+1].xyz;
    vec3 hinge = gait[k+2].xyz;
    vec3 scapula = gait[k+3].xyz;
    float h = p.y;
    float low = hind ? .447 : .311;
    float high = hind ? .755 : .682;
    float top = hind ? 1.077 : 1.038;
    vec3 lower_slope = (hinge-toe)/(high-.147);
    vec3 upper_slope = (scapula-ankle)/(top-low);
    if (h<low) {
        float a = gait[k].w*(1.-smoothstep(.122,.305,h));
        mat2 r = mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)));
        vec2 foot = p.yz-vec2(.122,gait[k+2].w+.051);
        float d = low-.147;
        return vec3(0.,r*foot-foot)+hermite(toe,ankle,vec3(0.),d*lower_slope,clamp((h-.147)/d,0.,1.));
    }
    if (h<high) {
        float d=high-low;
        return hermite(ankle,hinge,d*lower_slope,d*upper_slope,(h-low)/d);
    }
    float d=top-high;
    return hermite(hinge,scapula,d*upper_slope,vec3(0.),clamp((h-high)/d,0.,1.));
}

vec3 coat(vec3 p) {
    vec3 move = spine_offset(p);
    if (p.y<1.09) {
        // Feather through the underarms and the groin. The pads and lower
        // leg follow one chain, while the sternum stays with the rib cage.
        float mask = smoothstep(.012,.225,abs(p.x))*smoothstep(.035,.441,abs(p.z));
        float w = (1.-smoothstep(.363,1.09,p.y))*mix(1.,mask,smoothstep(.337,.549,p.y));
        move = mix(move,leg_offset(p),w);
    }
    vec3 tail = p-tail_base;
    if (tail.z<-.017) {
        float u = smoothstep(.05,1.35,tail.y);
        float angle = curl.x*u;
        vec3 q = tail;
        q.xz = mat2(vec2(cos(angle),sin(angle)),vec2(-sin(angle),cos(angle)))*tail.xz;
        q.y += curl.y*u;
        move = mix(move,pelvis+tail_rotation*q-tail,smoothstep(.017,.274,-tail.z));
    }
    return p+move;
}

vec3 align_axis(vec3 p, vec3 a, vec3 b) {
    vec3 r = cross(a,b);
    return p + cross(r,p) + cross(r,cross(r,p)) / max(.1,1.+dot(a,b));
}

void gesture(inout vec3 p, inout vec3 normal) {
    if (motion==7) {
        // Rebuild the deformed normal on the tangent plane so cel bands and
        // the ink hull track the rolling shoulder instead of the bind pose.
        vec3 t = normalize(cross(normal,abs(normal.x)<.85?vec3(1.,0.,0.):vec3(0.,1.,0.)));
        vec3 b = cross(normal,t);
        vec3 center = coat(p);
        normal = normalize(cross(coat(p+.004*t)-center,coat(p+.004*b)-center));
        p = center;
    }
    if (motion==1 && lift>.001) {
        float t = clamp((p.y-.18)/.66,0.,1.);
        float s = 1.-t;
        vec3 shoulder = vec3(.207,.84,.196);
        vec3 origin = vec3(.162+.058*sin(1.93*t),.18+.66*t,.413-.214*t);
        vec3 center = s*s*s*wrist + 3.*s*s*t*knuckle + 3.*s*t*t*elbow + t*t*t*shoulder;
        vec3 along = normalize(s*s*(knuckle-wrist)+2.*s*t*(elbow-knuckle)+t*t*(shoulder-elbow));
        vec3 idle = normalize(vec3(.135*cos(1.93*t),1.,-.325));
        vec3 tangent = normalize(mix(idle,along,lift));
        float w = lift*(1.-smoothstep(.81,1.,t));
        tangent = normalize(mix(idle,tangent,1.-smoothstep(.82,1.,t)));
        p = mix(origin,center,w)+align_axis(p-origin,idle,tangent);
        normal = align_axis(normal,idle,tangent);
    }
    if (motion==2) {
        float f = smoothstep(.06,1.04,p.y);
        p.x += curl.x*f;
        p.z += curl.y*f*f;
        p.y += f*(curl.x*.38+.21*curl.y);
        normal.y -= f*(normal.x*curl.x+normal.z*curl.y);
        normal = normalize(normal);
    }
    if (motion==3) {
        float f = smoothstep(.32,1.33,p.x);
        p.z += f*curl.x;
        p.y += f*curl.y;
    }
    if (motion==4) {
        p += smoothstep(.23,.97,p.z)*knuckle;
    }
}
