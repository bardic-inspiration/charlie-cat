shader_type canvas_item;
render_mode unshaded;
uniform float tape : hint_range(0.,1.) = .5;
uniform float contour = .5;
uniform float phase = 0.;
uniform sampler2D history : filter_linear, repeat_disable;
uniform bool has_history=false;

float noise(vec2 p){
    return fract(52.982*fract(dot(p,vec2(.06711056,.00583715))));
}
void fragment() {
    vec2 p=UV-.5;
    float corners = min(1.,dot(p,p)*2.2);
    vec2 dx=vec2(TEXTURE_PIXEL_SIZE.x,0.);
    vec2 dy=vec2(0.,TEXTURE_PIXEL_SIZE.y);
    vec2 blur=dx*(1.1+1.2*corners);
    vec3 src=texture(TEXTURE,UV).rgb;
    vec3 pre=texture(TEXTURE,UV-blur).rgb;
    vec3 post=texture(TEXTURE,UV+blur).rgb;
    vec3 left=texture(TEXTURE,UV-3.15*dx).rgb;
    vec3 blur5=(texture(TEXTURE,UV+4.*dx).rgb+texture(TEXTURE,UV-4.*dx).rgb+texture(TEXTURE,UV+dy*3.).rgb+texture(TEXTURE,UV-dy*3.).rgb)*.25;
    float under = dot((pre+post+texture(TEXTURE,UV-dy).rgb+texture(TEXTURE,UV+dy).rgb)*.25-src,vec3(.3,.56,.14));
    src *= 1.-contour*.24*smoothstep(.028,.132,under);
    vec3 s = mix(src,(pre+post)*.5,.425);
    s = mix(s,blur5,corners*.132);
    float bleed=max(0.,left.r-.5*(left.b+left.g));
    s.r=mix(s.r,left.r,.04+.26*bleed);
    s+=max(vec3(0.),blur5-.63)*vec3(.158,.133,.092);
    s = .931*s+vec3(.048,.04,.053);
    if (has_history){
        vec3 prev=texture(history,UV).rgb;
        s=mix(s,prev,.107*smoothstep(.019,.153,length(prev-src)));
    }
    float line=cos(UV.y/TEXTURE_PIXEL_SIZE.y*2.0944);
    s*=1.-.027*(.5+.5*line)*(1.-corners);
    s*=1.-.26*corners*corners;
    s+=(noise(floor(FRAGCOORD.xy)+mod(floor(phase*18.),64.))-.5)*.04;
    float amount = tape*mix(.56,1.,smoothstep(375.,710.,1./TEXTURE_PIXEL_SIZE.y));
    COLOR=vec4(mix(src,s,amount),1.);
}
