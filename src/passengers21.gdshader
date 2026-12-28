shader_type spatial;
render_mode unshaded,cull_disabled,fog_disabled;
uniform float charge=0.;
varying vec3 world;
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
float oval(vec2 a,vec2 size){return 1.-smoothstep(.93,1.,length(a/size));}
void fragment(){
 float cell=floor((world.x+5.975)/1.23);
 vec2 p=vec2(world.x+5.36-cell*1.23,world.y-8.94);
 float r=fract(sin(cell*23.869)*1198.34);
 float current=smoothstep(.22,.74,charge*1.56-.075*abs(cell-5.));
 float lit=max(current,cell==3.?1.:.0);
 float age=.91+.047*sin(TIME*9.+cell*8.);
 vec3 col=mix(vec3(.101,.123,.16),mix(vec3(.96,.61,.26),vec3(.69,.78,.72),r*.84),lit*age);
 col*=.81+.19*smoothstep(-.4,.4,p.y);
 col+=.063*step(.445,p.y);
 // Profiles in the stranded carriage disappear as you pass beneath it.
 vec2 q=p-vec2(.54*(r-.5),r*.25-.034);
 q.x-=.034*sin(TIME*.89+cell);
 float people=max(oval(q,vec2(.112,.147)),oval(q+vec2(.0,.439),vec2(.24,.35)));
 float nearby=length(world.xz-CAMERA_POSITION_WORLD.xz);
 col=mix(col,vec3(.063,.057,.085),people*step(.23,r)*smoothstep(6.,12.,nearby));
 col*=1.-.52*step(.473,abs(p.x));
 float fog=1.-exp(-pow(nearby*.029,1.62));
 ALBEDO=mix(col,vec3(.116,.17,.284),fog*.75);
}
