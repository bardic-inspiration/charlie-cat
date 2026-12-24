// Shared between the paint and ink passes. Local Y is height.
// A sweep through shoulder, elbow and wrist lets the toes keep a rigid shape.
uniform int motion = 0;
uniform float lift = 0.;
uniform vec3 wrist;
uniform vec3 elbow;
uniform vec3 knuckle;
uniform vec2 curl;

vec3 align_axis(vec3 p, vec3 a, vec3 b) {
    vec3 r = cross(a,b);
    return p + cross(r,p) + cross(r,cross(r,p)) / max(.1,1.+dot(a,b));
}

void gesture(inout vec3 p, inout vec3 normal) {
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
