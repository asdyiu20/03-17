shader_type spatial;
render_mode unshaded,cull_disabled,fog_disabled;
uniform vec4 paint;
uniform float neon;
uniform vec2 grid_power;
uniform float fault;
float filament(float id){
 float t=TIME+id*3.17;
 float t1=t*(.84+.07*id);
 float dip=abs(fract(t1*.248)-.49);
 float fail=1.-smoothstep(.015,.102,dip);
 float flutter=.77+.14*sin(t1*3.9)+.065*sin(t1*11.3);
 return mix(flutter,.058+.035*sin(t1*14.),fail);
}
uniform bool torch=false;
varying vec3 wp;
varying vec3 nw;
float h(vec2 p){
 vec3 q=fract(p.xyx*vec3(.1031,.1030,.0973));
 q+=dot(q,q.yzx+33.33);
 return fract((q.x+q.y)*q.z);
}
float n(vec2 p){
 vec2 a=floor(p),b=fract(p);
 b=b*b*(3.-2.*b);
 return mix(mix(h(a),h(a+vec2(1.,0.)),b.x),mix(h(a+vec2(0.,1.)),h(a+vec2(1.)),b.x),b.y);
}
void vertex(){
 wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 nw=normalize(mat3(MODEL_MATRIX)*NORMAL);
}
void fragment(){
 vec2 uv=abs(nw.y)>.62?wp.xz:vec2(wp.x+wp.z,wp.y);
 vec2 p=floor(uv*46.)/46.;
 float grit=h(p);
 float rough=n(p*2.7)*.29+n(p*vec2(5.,.66))*.3+grit*.22;
 float side=sign(wp.x);
 float x=abs(wp.x);
 float dz=mod(wp.z-1.+13.*side+13.,26.)-13.;
 float lamp=length(vec2(x-3.78,dz));
 float light=exp(-lamp*lamp*.084);
 vec3 tint=side>0.?vec3(.66,.84,.86):vec3(1.,.66,.35);
 vec3 col=paint.rgb;
 if(wp.y<.132){
   float wet=n(p*vec2(1.5,2.1))*.6+n(p*vec2(5.,19.))*.28+.12*grit;
   float lines=n(p*vec2(6.6,1.3)+.19*grit);
   float reflectivity=exp(-pow(abs(x-3.78+wet*.4),2.)*1.12);
   float valley=abs(n(p*.88+.094*n(p*6.))-.5);
   float mottled=n(p*.65);
   col*=.51+rough*.73+light*.4;
   if(x<4.64 && wp.y<.001){
    col*=.84+.16*mottled-.39*(1.-smoothstep(.0,.017,valley))-.22*smoothstep(4.0,4.52,x);
    col+=.07*vec3(.74,.87,1.)*(smoothstep(.42,.85,wet))+.038*(grit-.5);
    // Broken vertical reflections. Project lamp positions onto the wet
    // carriageway, sharing the strip light's flicker with the shop front.
    vec2 eye=CAMERA_POSITION_WORLD.xz;
    float height=max(.3,CAMERA_POSITION_WORLD.y);
    float warp=n(p*vec2(4.,28.))-.5;
    float streak=n(p*vec2(8.,1.4)+warp*.87);
    float puddle=smoothstep(.43,.58,mottled+warp*.13+.11*grit);
    vec2 tap=uv*1.65;
    float seed=h(floor(tap));
    float t=fract(TIME*.87+seed*19.);
    float ring=abs(length(fract(tap)-.5)-.43*t);
    float ripple=(1.-smoothstep(.0,.032,ring))*(1.-t)*step(.6,seed);
    float w=warp*.54+(grit-.5)*.11+.23*ripple;
    vec2 refl=uv+(uv-eye)*3.25/height;
    float k=1./(1.+3.25/height);
    float sx=refl.x*k+w;
    float sz=refl.y*k;
    vec2 lightUV=(refl-vec2(0.,-8.5))*k;
    float row=1.-smoothstep(.0,3.8,abs(lightUV.y));
    float strip=1.-smoothstep(2.5*k,5.7*k,abs(abs(sx)-10.6*k));
    vec3 shops=(sx<0.?vec3(.39,.88,1.)*filament(5.):vec3(1.,.42,.09))*(row*strip);
    float cycle=mod(refl.y-1.+6.5,13.)-6.5;
    float post=exp(-abs(abs(sx)-3.78*k)*4.3-abs(cycle)*.33);
    vec3 gleam=shops*.69+post*tint*.66;
    float end=exp(-abs(sz+55.*k)*.55);
    gleam+=end*(vec3(.99,.52,.19)*exp(-abs(sx)*1.6)+vec3(.94,.16,.07)*exp(-abs(abs(sx)-1.9)*5.));
    float mask=(.08+.92*puddle)*(.1+smoothstep(.24,.91,streak+.53*warp));
    col=mix(col,col*.53+vec3(.042,.065,.094),puddle);
    col+=gleam*mask+.16*ripple*puddle;
    float lane=abs(fract(p.x*.31+.5)-.5);
    if(abs(lane-.242)<.048)col*=.81;
   }
   vec3 sheen=tint*reflectivity*exp(-abs(dz-1.6)*.22)*smoothstep(.26,.64,lines*wet+.08*grit);
   col+=sheen*.54+tint*light*(.066+wet*.067);
   if(x>4.65 && min(fract(uv.y*.97),fract(uv.x*1.4))<.021)col*=.49;
   if(neon>.5 && (mottled+grit)*.5<.4)col*=.44;
 }else if(neon>.5){
   col*=.83+rough*.33;
 }else{
   float facing=.64+.24*nw.y+.15*nw.z;
   float stain=n(p*vec2(6.3,.51)+vec2(.3,0.));
   col*=facing*(.49+rough*.82+.39*light)*(.62+.48*stain);
   col*=.73+.32*min(1.,wp.y);
   if(wp.y<1.6&&x>6.)col*=.62+.38*smoothstep(.04,1.0,wp.y+.66*stain-.3);
   col+=tint*light*.09+.023*(grit-.5);
   if(x>6.8 && abs(nw.y)<.2 && wp.y>2.8){
    float tile=min(fract(p.x*.82),fract(p.y*.78));
    col*=.83+.17*smoothstep(.01,.04,tile);
    col*=.78+.22*smoothstep(.0,.2,fract((wp.y-2.85)/3.1));
   }
 }
 float interior=min(abs(wp.z+23.),abs(wp.z+41.));
 if(x>6.65 && x<15.35 && interior<4.5 && wp.y<3.25){
   float spot=exp(-.19*(pow(abs(abs(x-11.)-1.94),2.)+interior*interior));
   vec3 tintRoom=(wp.z < -35. && wp.x<0.)?vec3(1.,.71,.42):vec3(.69,.85,.82);
   col*=.75+spot*.47;
   col+=tintRoom*(spot*.19+.032*rough);
 }
 if(x>15. && x<21. && wp.y<4.){
   float pool=mod(wp.z+8.,8.)-4.;
   col+=vec3(.85,.65,.41)*.19*exp(-.19*(pool*pool+pow(abs(x-20.),2.)));
 }
 if(x>21. && x<49. && wp.z<0. && wp.z> -55.){
  float dz2=mod(wp.z+7.19+4.,8.)-4.;
  float market=exp(-.235*pow(abs(abs(wp.x+35.)-2.37),2.)-.18*dz2*dz2);
  float clinic=exp(-.054*pow(abs(wp.x-40.),2.)-.023*pow(abs(wp.z+25.),2.));
  float streak=.48+.59*n(p*vec2(4.,24.))+.16*grit;
  if(neon<.5)col*=.72+.28*rough;
  col+=(vec3(.69,.245,.076)*market+vec3(.28,.4,.42)*clinic)*streak*(wp.y<.14?.94:.63);
  if(wp.y<.001){
   float wet=smoothstep(.57,.74,n(p*vec2(.65,1.3)));
   col=mix(col,col*.53+vec3(.061,.08,.096)+market*.26,wet);
  }
 }
 if(wp.z>15. && wp.z<33. && x<6. && wp.y<4.){
  float shrineZ=min(abs(wp.z-19.5),min(abs(wp.z-24.5),abs(wp.z-29.6)));
  float warmth=exp(-.53*pow(abs(x-2.09),2.)-.61*shrineZ*shrineZ);
  col+=vec3(.39,.133,.035)*warmth*(.68+grit*.28+.15*sin(TIME*2.7+wp.z));
  if(wp.y<.051)col+=vec3(.31,.11,.025)*exp(-abs(x-2.12)*3.)*n(p*vec2(4.,24.));
 }
 if(wp.x>30. && wp.x<45. && wp.z< -16. && wp.z> -36. && wp.y<5.){
  float d=abs(wp.z+26.);
  float red=exp(-.036*pow(abs(wp.x-41.),2.)-.146*d*d);
  float sweep=smoothstep(.22,.91,sin(TIME*2.3+d*.23));
  col+=vec3(.29,.027,.014)*red*(.32+sweep*.82)*(.53+grit*.47);
  if(wp.y<.03)col+=vec3(.17,.33,.41)*exp(-abs(mod(d+1.,4.)-2.)*2.)*n(p*vec2(22.,5.));
 }
 float dist=length(wp-CAMERA_POSITION_WORLD);
 float f=1.-exp(-pow(max(dist-2.,.0)*.029,1.62));
 vec3 mist=vec3(.116,.17,.284)+.027*n(wp.xz*.08)-.042*smoothstep(3.,16.,wp.y);
 if(neon>.5)f*=.59;
 if(wp.x< -44.){
  float south=smoothstep(-18.,-6.,wp.z);
  float live=mix(grid_power.x,grid_power.y,south);
  float both=grid_power.x*grid_power.y;
  vec3 port=mix(vec3(.095,.58,.68),vec3(.99,.31,.06),south);
  vec2 rel=wp.xz+vec2(66.,12.);
  float yard=exp(-.009*dot(rel,rel));
  float row=abs(mod(wp.z+6.,10.41)-5.205);
  float quay=exp(-.084*pow(abs(wp.x+85.8),2.)-.18*row*row);
  float jetty=abs(abs(rel.x)-16.);
  float spot=exp(-.044*(jetty*jetty+pow(abs(abs(rel.y)-10.),2.)));
  vec3 sodium=vec3(1.,.43,.12);
  float tower=exp(-.097*dot(wp.xz+vec2(56.,45.),wp.xz+vec2(56.,45.)))+
   exp(-.089*dot(wp.xz+vec2(66.,-23.),wp.xz+vec2(66.,-23.)));
  vec3 glow=port*((.23+live*.39)*tower+.03*live)+sodium*(.39*quay+.27*spot*(.4+live))+
    yard*mix(vec3(.034,.079,.102),vec3(.27,.064,.03),both);
  if(wp.y<.03){
   float wet=n(p*vec2(.58,.42))+.21*grit;
   float strip=n(p*vec2(6.,1.4)+n(p*vec2(2.,21.))*.65);
   float shine=smoothstep(.35,.68,wet)*(.18+.82*strip);
   float drain=abs(fract((p.x+66.)*.5)-.5);
   col*=.81+.28*strip;
   col+=glow*(.33+.94*shine)+port*.13*shine;
   col+=sodium*(.07+.4*live)*exp(-jetty*2.7)*shine;
   if(wp.x> -85.8 && drain<.016 && abs(rel.y)>11.)col*=.53;
   if(wp.x< -87.){
    float wave=n(vec2(p.x*13.+TIME*1.1,p.y*.86));
    col=vec3(.04,.089,.147)+vec3(.057,.12,.19)*wave+sodium*.42*exp(-abs(row+wave-.5)*1.69)*wave;
   }
  }else if(neon<.5){
   col+=glow*(.42+.41*grit);
   float rust=n(p*vec2(8.,.47));
   col*=.83+.24*rust;
   if(wp.y<1.6)col*=.67+.34*smoothstep(.0,1.3,wp.y+.58*rust);
  }
  mist=mix(mist,vec3(.072,.19,.255),.59);
 }
 if(wp.x>46.8 && wp.z< -15.){
    vec2 tide=wp.xz;
    float ripple=n(tide*vec2(2.3,17.)+vec2(TIME*.26,-TIME*.52));
    float salt=smoothstep(.04,.9,n(p*2.7));
    vec2 d=tide-vec2(76.,-68.);
    float ring=abs(length(d)-10.7);
    mist=vec3(.069,.145,.164);
    f=min(1.,f*1.04);
    if(neon<.5)col*=mix(vec3(.69,.85,.96),vec3(.88,.96,1.),salt);
    if(wp.y<.14){
      float wetshade=pow(.38+.55*ripple,2.);
      float ice=exp(-abs(abs(d.x)-10.+ripple*.6)*.87);
      float brine=exp(-abs(wp.x-65.)*.3);
      col+=wetshade*vec3(.04,.24,.31)*(.38+ice+brine);
      col+=wetshade*vec3(.54,.19,.04)*exp(-abs(ring+ripple*.5)*1.8);
    }
 }
 if(wp.x>50. && wp.z> -15.){
  float x2=abs(wp.x-80.);
  float z2=mod(wp.z,3.5)-1.75;
  float pool=exp(-.15*pow(abs(x2-3.),2.)-.53*z2*z2);
  vec3 oil=paint.rgb*(.28+rough*.36+vec3(.69,.49,.27)*pool);
  oil+=vec3(.52,.095,.028)*exp(-.4*pow(abs(x2-7.6),2.)-.42*z2*z2);
  if(wp.y<.001)oil*=.62+.58*n(p*vec2(.55,4.));
  if(neon>.5)oil=paint.rgb;
  col=oil;mist=vec3(.16,.105,.086);f*=.79;
 }
 if(x<7. && wp.y<3.){
  float wetglow=exp(-abs(wp.z+10.9)*.35-abs(x-3.1)*.84);
  col+=vec3(.39,.115,.029)*wetglow*(.36+grit*.64);
  col+=vec3(.035,.124,.092)*exp(-abs(wp.z+10.)*.56-x*.95);
 }
 if(wp.x<48. && wp.y>=-.01){
  float zone=exp(-abs(wp.z+8.7)*.24);
  vec3 glow=wp.x<0.?vec3(.028,.56,.67):vec3(1.,.207,.035);
  vec3 tint2=wp.x<0.?vec3(.98,.085,.11):vec3(.092,.384,1.);
  if(neon>.5)col=col*1.18;
  else col*=vec3(.72,.79,1.03);
  if(wp.y<.14){
   float ripple=n(vec2(wp.x*3.,wp.z*26.));
   float streak=n(vec2(wp.x*2.,wp.z*.63));
   float shine=pow(streak,.87)*(.27+.89*ripple);
   float sig=abs(x-3.1-ripple*.47);
   col+=tint2*shine*exp(-sig*1.43)*exp(-abs(wp.z+5.)*.096)*.36*(wp.x<0.?filament(1.):.21);
   col+=glow*exp(-abs(x-5.7+.51*ripple)*.67)*exp(-abs(wp.z+6.6)*.18)*shine*(wp.x<0.?filament(5.):.62);
   col+=vec3(.044,.26,.23)*shine*exp(-x*.71-abs(wp.z+5.)*.14);
   float rr=mod(-wp.z+2.,12.)-6.;
   if(wp.z< -12.)col+=mix(tint2,glow,smoothstep(-3.,3.,rr))*shine*exp(-abs(x-4.+ripple)*.86-abs(rr)*.29)*.18;
  }else if(neon<.5){
   col+=glow*.23*zone*exp(-abs(x-7.)*.48-abs(wp.y-3.)*.52)*(.5+grit*.5);
  }
 }
 if(torch){
  vec3 ray=normalize(wp-CAMERA_POSITION_WORLD);
  float cone=dot(ray,-INV_VIEW_MATRIX[2].xyz);
  float beam=(smoothstep(.895,.969,cone)*.36+smoothstep(.96,.994,cone)*.72)/(1.+dist*dist*.022);
  col+=vec3(1.,.86,.68)*beam*(.17+paint.rgb)*(.52+.48*grit);
 }
 if(fault>.5)col*=filament(fault);
 ALBEDO=mix(col,mist,f);
}
