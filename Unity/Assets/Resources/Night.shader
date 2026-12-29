Shader "Kisaragi/Night" {
 Properties {
  _Atlas("Print",2D)="white"{}
  _Face("Portrait",2D)="white"{}
  _Frames("Frames",2D)="black"{}
  _Pose("Frames and blend",Vector)=(0,0,0,0)
  _Tint("Tint",Color)=(1,1,1,1)
  _Mode("0 city, 1-3 player, 4 NPC, 5 signal",Float)=0
 }
 SubShader {
  Tags {"RenderType"="Opaque"}
  Pass {
   Cull Off
   CGPROGRAM
   #pragma target 3.5
   #pragma vertex vert
   #pragma fragment frag
   #include "UnityCG.cginc"
   sampler2D _Atlas,_Face,_Frames;
   float4 _Pose, _Tint, _Frames_TexelSize;
   float _Mode;
   float4 _Flashlight;
   struct V {float4 p:POSITION; float4 c:COLOR; float2 uv:TEXCOORD0; float2 track:TEXCOORD1;};
   struct F {float4 p:SV_POSITION; float4 c:COLOR; float3 wp:TEXCOORD0; float2 uv:TEXCOORD1; float skin:TEXCOORD2;};
   F vert(V a) {
    F o;
    o.skin=0;
    if (_Mode>0 && _Mode<5) {
     float2 pix=_Frames_TexelSize.xy;
     float id=a.track.x;
     float3 p=tex2Dlod(_Frames,float4((float2(id,_Pose.x)+.5)*pix,0,0)).xyz;
     float3 q=tex2Dlod(_Frames,float4((float2(id,_Pose.y)+.5)*pix,0,0)).xyz;
     a.p.xyz=lerp(p,q,_Pose.z);
     if (_Mode<4) {
      bool wired=_Mode==2;
      bool neck=wired ? (id>=1586 && id<1634) : (id>=361 && id<433);
      bool arm=wired ? ((id>=2645 && id<2805)||(id>=3637 && id<3797)||(id>=3005 && id<3123)||(id>=3929 && id<4047)) : ((id>=2284 && id<2376)||(id>=3093 && id<3185));
      o.skin=id<(wired?240:361) ? 1 : (neck||arm?2:0);
     }
    }
    o.p=UnityObjectToClipPos(a.p);
    o.wp=mul(unity_ObjectToWorld,a.p).xyz;
    o.c=a.c;
    o.uv=a.uv;
    return o;
   }
   float4 frag(F i):SV_Target {
    float3 c=i.c.rgb;
    float3 n=normalize(cross(ddy(i.wp),ddx(i.wp))+1e-8);
    float d=distance(i.wp,_WorldSpaceCameraPos);
    if(_Mode==0) {
     float grit=frac(52.982*frac(dot(floor(i.p.xy*.55),float2(.0671,.00584))));
     c*=.77+.20*abs(n.y)+grit*.12;
     c+=float3(.025,.034,.07);
     if(i.wp.y<.14)c+=float3(.03,.055,.09)*grit;
    } else if(_Mode<5) {
     if (_Mode<4 && i.uv.x>=0)c*=tex2D(_Atlas,float2(i.uv.x,1-i.uv.y)).rgb;
     if (i.skin>.5) {
      c=float3(.93,.807,.736);
      if(i.skin<1.5) {
       float2 uv=_Mode==2 ? i.uv*2 : i.uv+float2(3,0);
       float4 ink=tex2D(_Face,float2(uv.x,1-uv.y));
       c=lerp(c,ink.rgb,ink.a);
      }
     }
     c*=.83+.18*abs(n.y)+.12*abs(n.z);
    }
    float cone=dot((i.wp-_WorldSpaceCameraPos)/max(d,.001),_Flashlight.xyz);
    float beam=smoothstep(.924,.991,cone)*_Flashlight.w/(1+.027*d*d);
    c+=beam*float3(.88,.77,.60)*(.24+c);
    return float4(lerp(c*_Tint.rgb,float3(.087,.137,.209),1-exp(-.00054*d*d)),1);
   }
   ENDCG
  }
 }
}
