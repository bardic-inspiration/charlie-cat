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
uniform mat3 tail_root;
uniform mat3 tail_mid;
uniform mat3 tail_tip;
uniform vec3 throat;
uniform vec3 neck_shift;
uniform mat3 neck_turn;
uniform vec3 cheek_l;
uniform vec3 cheek_r;

vec3 spine_offset(vec3 p) {
    // Turn each cross section with the tangent to the back. This keeps
    // the chest round when the hindquarters are high over a landing.
    float u = clamp((p.z+.552)/1.05,0.,1.);
    float middle = 4.*u*(1.-u);
    vec3 move = mix(pelvis,chest,u) + middle*lumbar;
    vec3 along = normalize(vec3(0.,0.,1.05)+chest-pelvis+(4.-8.*u)*lumbar);
    vec3 radial = vec3(p.x,p.y-1.065,0.);
    vec3 axis = vec3(-along.y,along.x,0.);
    vec3 arc = cross(axis,radial);
    move += (arc+cross(axis,arc)/(1.+along.z))*smoothstep(.48,1.04,p.y);
    float side = clamp(p.x*3.1,-1.,1.);
    vec2 roll = mix(saddle.yw,saddle.xz,u);
    float upper = smoothstep(.65,1.33,p.y);
    move.yz += side*roll*vec2(.54+.46*upper,upper);
    // Carry the shoulder blade under the soft coat, blending away from
    // the leg socket towards the centre of the back and the collar.
    float blade = (1.-smoothstep(.0,.39,abs(p.z-.47)))*upper;
    move.y += side*saddle.x*.66*blade;
    return move;
}

// Each segment is a rotation about a measured joint. Blend the rotations
// around their shared pivot so the inside of a bent wrist keeps its width.
uniform vec3 bind_point[16];
uniform vec4 bone_rotation[16];

vec3 leg_offset(vec3 p) {
    int k = (p.z<0. ? 8 : 0)+(p.x>0. ? 4 : 0);
    float wrist_y = bind_point[k+1].y;
    int j = p.y < .21 ? k : (p.y < wrist_y+.09 ? k+1 : k+2);
    float span = j==k ? .085 : (j==k+1 ? .084 : .135);
    float pivot = bind_point[j].y;
    float f = smoothstep(j==k ? pivot : pivot-span,pivot+span,p.y);
    vec4 a = bone_rotation[j];
    vec4 b = bone_rotation[j+1];
    vec4 q = normalize(mix(a,dot(a,b)<0. ? -b : b,f));
    vec3 v = p-bind_point[j];
    return gait[j].xyz + 2.*cross(q.xyz,cross(q.xyz,v)+q.w*v);
}

vec3 coat(vec3 p) {
    vec3 move = spine_offset(p);
    if (p.y<1.09) {
        // Feather through the underarms and the groin. The pads and lower
        // leg follow one chain, while the sternum stays with the rib cage.
        float mask = smoothstep(.014,.16,abs(p.x))*smoothstep(.07,.36,abs(p.z));
        float w = (1.-smoothstep(.55,1.08,p.y))*mix(1.,mask,smoothstep(.37,.565,p.y));
        move = mix(move,leg_offset(p),w);
    }
    if (p.z>.15 && p.y>.55) {
        // Carry the skin under the strap with the neck. Fade the bend
        // back across the withers, leaving the foot chains independent.
        vec3 q = p-throat;
        vec3 axis = vec3(0.,.651,.759);
        float along = dot(q,axis);
        float follow = smoothstep(-.35,-.016,along);
        vec3 radial = q-axis*along;
        float radius = length(radial*vec3(1.,.94,.94));
        q -= radial*smoothstep(.0,.1,.1-abs(along))*max(0.,radius-.303)/max(radius,.001);
        move = mix(move,neck_shift+neck_turn*q+throat-p,follow);
    }
    vec3 tail = p-tail_base;
    if (tail.z<-.017) {
        // Blend three successive arcs about points on the rest centerline.
        vec3 a = vec3(.017,.319,-.451);
        vec3 b = vec3(.058,.957,-.553);
        vec3 root = tail_root*tail;
        vec3 mid = tail_root*a+tail_mid*(tail-a);
        vec3 tip = tail_root*a+tail_mid*(b-a)+tail_tip*(tail-b);
        vec3 q = mix(root,mid,smoothstep(.018,.649,tail.y));
        q = mix(q,tip,smoothstep(.625,1.304,tail.y));
        move = mix(move,pelvis+q-tail,smoothstep(.017,.274,-tail.z));
    }
    return p+move;
}

vec3 align_axis(vec3 p, vec3 a, vec3 b) {
    vec3 r = cross(a,b);
    return p + cross(r,p) + cross(r,cross(r,p)) / max(.1,1.+dot(a,b));
}

void gesture(inout vec3 p, inout vec3 normal) {
    if (motion==5) {
        // Brush the ends up and out, keeping each cheek anchored at its root.
        vec3 deflection = (p.x<0. ? cheek_l : cheek_r)*(1.-smoothstep(-.085,.067,p.y));
        float t = clamp((abs(p.x)-.412)/.188,0.,1.);
        float slope = sign(p.x)*6.*t*(1.-t)/.188;
        normal.x -= slope*dot(normal,deflection)/max(.25,1.+slope*deflection.x);
        normal = normalize(normal);
        p += deflection*t*t*(3.-2.*t);
    }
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
