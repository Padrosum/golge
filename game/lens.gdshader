shader_type canvas_item;
uniform float menu=1.;
uniform float stress=0.;
void fragment(){
 vec2 p=UV-.5;
 float vignette=smoothstep(.08,.56,dot(p,p));
 float grain=fract(sin(dot(floor(FRAGCOORD.xy)+floor(TIME*16.),vec2(12.99,78.233)))*43758.54);
 float a=mix(vignette*.54,.21+.77*(1.-smoothstep(.18,.69,UV.x))+vignette*.3,menu);
 COLOR=vec4(mix(vec3(.007,.024,.032),vec3(.45,.012,.001),stress*vignette)+(grain-.5)*.029,clamp(a+.5*stress*vignette,0.,1.));
}
