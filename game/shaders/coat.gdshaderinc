// How black fur takes the light. The coat and the eyelids share this, so a
// closed eye disappears into the face.
uniform float brush : hint_range(0,2) = 1.;
uniform float dawn = 0.;
uniform float evening : hint_range(0,1) = 0.;
uniform float steps : hint_range(0,1) = 1.;
uniform float wash : hint_range(0.,1.) = 0.;

vec3 coat_tone(vec3 c, float n, float facing, float mark, float shadow, float upward) {
    // Black fur has no local color to speak of, so its planes are drawn with
    // three flat values: ink violet, coat, and a blue sheen on top.
    float edge = 1.-smoothstep(.1,.39,facing);
    float body = mix(smoothstep(-.35,.45,n),smoothstep(-.09,-.04,n+.17*mark),steps)*mix(1.,shadow,.75);
    float top = mix(smoothstep(.35,1.,n),smoothstep(.60,.65,n+.25*mark),steps)*shadow;
    c *= mix(vec3(.60,.55,.76),vec3(1.04,1.,1.03),body);
    c += c*top*vec3(.44,.50,.56)+top*vec3(.018,.022,.036);
    // Rust where the sun shines through the edge of the coat.
    c += edge*smoothstep(-.05,.35,n)*shadow*vec3(.20,.125,.085);
    c = mix(c,c*vec3(.65,.67,.97) + (vec3(.024,.043,.104)+edge*vec3(.128,.245,.28))*(.35*body+.65*top+.25),evening);
    c += vec3(.061,.026,.024)*wash;
    c += dawn*(vec3(.022,.012,.048)+edge*vec3(.27,.104,.053)*smoothstep(-.16,.46,n));
    c += vec3(.24,.124,.027)*evening*edge*smoothstep(.14,.62,upward);
    return c;
}
