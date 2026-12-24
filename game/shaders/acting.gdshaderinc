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

vec3 leg_offset(float h) {
    vec3 low = mix(toe, ankle, smoothstep(.14,.35,h));
    vec3 high = mix(hinge,scapula,smoothstep(.553,.874,h));
    return mix(low,high,smoothstep(.311,.591,h));
}

vec3 align_axis(vec3 p, vec3 a, vec3 b) {
    vec3 r = cross(a,b);
    return p + cross(r,p) + cross(r,cross(r,p)) / max(.1,1.+dot(a,b));
}

void gesture(inout vec3 p, inout vec3 normal) {
    if (motion==5) {
        // Taper the toe roll into the wrist and correct normals for the bend.
        float h = p.y;
        float a = paw_roll*(1.-smoothstep(.112,.228,h));
        mat2 r = mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)));
        p.yz = r*(p.yz-vec2(.117,.044))+vec2(.117,.044);
        normal.yz = r*normal.yz;
        vec3 tangent = vec3(0.,1.,0.)+(leg_offset(h+.012)-leg_offset(h-.012))/.024;
        normal.y = (normal.y-dot(normal.xz,tangent.xz))/max(.33,tangent.y);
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
