Shader "Kisaragi/Drizzle" {
 SubShader {
  Tags { "Queue"="Transparent" "RenderType"="Transparent" }
  Pass {
   Blend SrcAlpha OneMinusSrcAlpha
   ZWrite Off
   Cull Off
   CGPROGRAM
   #pragma vertex vert
   #pragma fragment frag
   #include "UnityCG.cginc"
   float _NightTime;
   struct Drop {float4 vert:POSITION; float2 end:TEXCOORD0;};
   struct F {float4 p:SV_POSITION; float alpha:TEXCOORD0;};
   F vert(Drop v){
    float3 p=v.vert.xyz;
    float t=_NightTime*(.84+.24*v.end.y);
    p.y=frac(p.y-t)*10;
    p.xz=frac((p.xz-_WorldSpaceCameraPos.xz+float2(1.2*t,0))/22+.5)*22-11;
    float fade=saturate((11-length(p.xz))*.45);
    p.xz+=_WorldSpaceCameraPos.xz;
    p+=float3(-.032,.22,0)*v.end.x;
    F o;
    o.p=mul(UNITY_MATRIX_VP,float4(p,1));
    o.alpha=fade*(.1+.2*v.end.y)*(1-.85*v.end.x);
    return o;
   }
   float4 frag(F i):SV_Target {return float4(.72,.84,.93,i.alpha);}
   ENDCG
  }
 }
}
