using UnityEngine;
using static UnityEngine.Mathf;

public sealed partial class Archive52 {
    // district.gd lit_panel: bank colours have byte alpha, so the five
    // sub-percent material IDs are recovered from their authored placements.
    readonly Material[] panels63=new Material[7];
    // The exported district preserves the shapes from district.gd but loses emission.
    // Select the actual lamp envelopes. Keep wooden grilles, cables and unlit panes dark.
    static int Emitter65(Vector3 p,float w,float h,float depth,Color c){
        if(c.r<.8f||c.r<c.g*1.45f)return 0;
        if(Abs(w-.32f)<.009f&&Abs(h-.54f)<.009f&&Abs(depth-.32f)<.009f)return 1;
        if(Abs(w-.819f)<.009f&&Abs(h-2.42f)<.009f&&Abs(depth-.09f)<.009f)return 2;
        if(Abs(p.y-4.87f)<.02f&&Abs(w-.29f)<.01f&&Abs(h-.29f)<.01f&&depth<.06f)return 3;
        return 0;
    }
    static Color Emission65(int part,Vector3 p,Vector3 center,Color surface){
        Color hue=part==1?new Color(1,.534f,.235f):part==2?new Color(1,.458f,.124f):new Color(1,.23f,.082f);
        float shade=part==3?1:part==2?.91f-.10f*(p.y-center.y):.94f-.21f*(p.y-center.y);
        return Color.Lerp(hue*shade,surface,.18f);
    }
    public static int Circuit63(Vector3 p){
        if(p.x< -6.68f&&p.x> -14.75f&&Abs(p.z-8.6f)<.12f&&p.y>2.86f&&p.y<4.06f)return 5;
        if(Abs(Abs(p.x)-5.2f)<.05f&&p.y>5.5f&&p.y<8.23f){
            if(p.x<0&&Abs(p.z-8.91f)<.05f)return 1;
            if(p.x>0&&Abs(p.z-20.4f)<.05f)return 2;
            if(p.x<0&&Abs(p.z-30)<.05f)return 3;
        }
        if(Abs(p.x-5.69f)<.05f&&Abs(p.z-56)<.05f&&Abs(p.y-6.85f)<.05f)return 4;
        return 0;
    }
    public static float Filament63(int id,float time){
        float t=(time+id*3.17f)*(.84f+.07f*id);
        float dip=Abs(Repeat(t*.248f,1)-.49f);
        float flutter=.77f+.14f*Sin(t*3.9f)+.065f*Sin(t*11.3f);
        return Lerp(.058f+.035f*Sin(t*14),flutter,Ramp63(.015f,.102f,dip));
    }
    void Power63(){
        float time=Shader.GetGlobalFloat("_NightTime");
        for(int i=1;i<=5;i++)if(panels63[i]){
            float level=.13f+(i==5?1.39f:1.16f)*Filament63(i,time);
            panels63[i].SetColor("_Tint",new Color(level,level,level,1));
        }
    }
}

public sealed partial class WetNight57 {
    // A small number of translucent streaks sit on the same road as the shopfront.
    void NeonRoad63(Transform camera,float time){
        var at=camera.position;
        if(Abs(at.x)>13||at.z< -19||at.z>26)return;
        float window=Archive52.Filament63(5,time),blade=Archive52.Filament63(1,time);
        float eye=Clamp(at.y,.25f,3.8f);
        for(int side=-1;side<=1;side+=2){
            float z=Lerp(at.z,8.65f,eye/(eye+3.46f));
            float x=Lerp(at.x,side*10.15f,eye/(eye+3.46f));
            if(Abs(x)>5.5f)continue;
            for(int j=-39;j<=39;j++){
                float zz=(Round(z*9)+j)/9;
                float sample=PerlinNoise(zz*13.9f+190,side+76);
                float ripple=PerlinNoise(zz*3.7f+40,side+88);
                float cx=x+(ripple-.5f)*.65f;
                float strength=Exp(-Abs(zz-z)*.60f)*Clamp01((sample-.22f)*1.59f)*Clamp01((4.8f-Abs(cx))*1.6f);
                if(strength<.018f)continue;
                Color ink=side<0?new Color(.2f,.74f,1,.48f*window):new Color(1,.38f,.085f,.32f);
                ink.a*=strength;
                Card60(new Vector3(cx,.031f,zz),Vector3.right*(.6f+.66f*ripple),Vector3.forward*.113f,ink);
                if(side<0)Card60(new Vector3(cx*.54f,.032f,zz),Vector3.right*.41f,Vector3.forward*.085f,
                    new Color(.05f,.82f,.91f,.24f*strength*blade));
            }
        }
    }
}
