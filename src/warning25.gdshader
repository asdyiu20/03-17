shader_type spatial;
render_mode unshaded,cull_disabled,blend_mix,depth_draw_never,fog_disabled;
uniform vec3 ink : source_color;
uniform float charge;
uniform bool lane;
uniform bool released;
uniform float ratio;
void fragment(){
 vec2 uv=UV*2.-1.;
 float beat=.73+.27*cos(21.*TIME);
 float sweep=0.;
 float edge=0.;
 float mark=0.;
 float inside=0.;
 if(lane){
  float x=abs(uv.x);
  float z=uv.y*ratio;
  edge=smoothstep(.916,.956,x);
  mark=(1.-smoothstep(.056,.116,abs(fract(z*1.12+.39*x)-.5)))*smoothstep(.51,.65,x);
  sweep=1.-smoothstep(.012,.07,abs(uv.y*.5+.5-charge));
  inside=1.-smoothstep(charge,charge+.05,x);
 }else{
  float radius=length(uv);
  if(radius>1.) discard;
  float angle=atan(uv.y,uv.x);
  edge=smoothstep(.966,.984,radius);
  mark=smoothstep(.83,.88,radius)*step(.70,fract(angle*7.6394));
  sweep=1.-smoothstep(.005,.024,abs(radius-charge));
  inside=1.-smoothstep(charge,charge+.05,radius);
 }
 float details=max(edge,max(mark*.75,sweep));
 float alpha=.13+.105*inside+.06*beat+details*.68;
 if(released)alpha=(.46+.47*details)*(1.-charge);
 ALBEDO=mix(ink,vec3(1.,.86,.59),.34*details+.36*float(released));
 ALPHA=clamp(alpha,0.,.94);
}
