// Shared between the paint and ink passes. Local Y is height.
// A sweep through shoulder, elbow and wrist lets the toes keep a rigid shape.
uniform int motion = 0;
uniform float lift = 0.;
uniform vec3 wrist;
uniform vec3 elbow;
uniform vec3 knuckle;
uniform vec2 curl;
// Joint offsets in Charlie's model space, evaluated identically in both passes.
uniform vec3 toe;
uniform vec3 ankle;
uniform vec3 hinge;
uniform vec3 scapula;
uniform float paw_roll = 0.;

// Travel is along local +Z. The three centers can separate and turn,
// and the left and right sides of the shoulder and pelvis roll independently.
uniform vec3 chest;
uniform vec3 pelvis;
uniform vec3 lumbar;
uniform vec4 saddle; // shoulder roll, hip roll, shoulder slide, hip slide
uniform bool hind = false;

vec3 spine(vec3 p) {
    float z = p.z;
    float u = smoothstep(-.61,.55,z);
    float middle = 1.-smoothstep(.0,.607,abs(z+.019));
    vec3 move = mix(pelvis,chest,u) + middle*lumbar;
    float side = clamp(p.x*3.35,-1.,1.);
    vec2 roll = mix(saddle.yw,saddle.xz,u);
    float upper = smoothstep(.65,1.33,p.y);
    float hill = 1.-smoothstep(.02,.386,abs(z-(z<.0?-.563:.503)));
    move.y += side*roll.x*(.42+.58*upper);
    move.y += hill*upper*max(0.,side*roll.x)*.677;
    move.z += side*roll.y*upper;
    move.x += side*abs(roll.x)*.31*hill;
    return p+move;
}

// Smooth splines through separate toe, carpus/hock, elbow/stifle and
// shoulder/hip positions. Shared tangents keep the silhouette continuous.
vec3 hermite(vec3 a,vec3 b,vec3 da,vec3 db,float t) {
    return mix(a,b,t*t*(3.-2.*t))+t*(1.-t)*((1.-t)*da-t*db);
}
vec3 leg_offset(float h) {
    float low = hind ? .447 : .311;
    float high = hind ? .755 : .682;
    float top = hind ? 1.077 : 1.038;
    vec3 lower_slope = (hinge-toe)/(high-.147);
    vec3 upper_slope = (scapula-ankle)/(top-low);
    if (h<low) {
        float d = low-.147;
        return hermite(toe,ankle,vec3(0.),d*lower_slope,clamp((h-.147)/d,0.,1.));
    }
    if (h<high) {
        float d=high-low;
        return hermite(ankle,hinge,d*lower_slope,d*upper_slope,(h-low)/d);
    }
    float d=top-high;
    return hermite(hinge,scapula,d*upper_slope,vec3(0.),clamp((h-high)/d,0.,1.));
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
        vec3 center = spine(p);
        normal = normalize(cross(spine(p+.006*t)-center,spine(p+.006*b)-center));
        p = center;
    }
    if (motion==5) {
        float h = p.y;
        float a = paw_roll*(1.-smoothstep(.131,.263,h));
        mat2 r = mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)));
        p.yz = r*(p.yz-vec2(.122,.051))+vec2(.122,.051);
        normal.yz = r*normal.yz;
        vec3 tangent = vec3(0.,1.,0.)+(leg_offset(h+.012)-leg_offset(h-.012))/.024;
        normal.y = (normal.y-dot(normal.xz,tangent.xz))/max(.28,tangent.y);
        normal = normalize(normal);
        p += leg_offset(h);
    }
    if (motion==6) {
        float u = smoothstep(.05,1.35,p.y);
        float angle = curl.x*u;
        mat2 rot = mat2(vec2(cos(angle),sin(angle)),vec2(-sin(angle),cos(angle)));
        p.xz = rot*p.xz;
        normal.xz = rot*normal.xz;
        p.y += curl.y*u;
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
