shader_type spatial;
render_mode unshaded,cull_front,shadows_disabled;
#include "res://shaders/acting.gdshaderinc"
uniform float weight=1.0;
void vertex(){
    gesture(VERTEX,NORMAL);
    VERTEX+=NORMAL*.018*weight;
}
void fragment(){
    ALBEDO=COLOR.rgb*vec3(.13,.10,.16)+vec3(.004,.002,.008);
}
