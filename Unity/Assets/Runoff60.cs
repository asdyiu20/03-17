using UnityEngine;
using static UnityEngine.Mathf;

// weather21.gd / vents and runoff. The export flips Z. All effects share the
// existing lamp mesh, texture and depth test, with no second camera or scripts
// per lamp. Positions stay anchored to the drain as the player turns.
public sealed partial class WetNight57 {
    static readonly Vector3[] grates={
        new Vector3(-4.31f,0,0),new Vector3(4.31f,0,10),new Vector3(-4.31f,0,20),
        new Vector3(4.31f,0,35),new Vector3(-4.31f,0,50),new Vector3(18,0,14),new Vector3(-18,0,25)
    };
    struct Disturbance {public Vector3 at;public float start,strength;}
    readonly Disturbance[] waves=new Disturbance[12];
    int waveSlot;
    public void Footfall(Vector3 at,Vector3 side,float strength){
        if(!enabled||at.y>.26f||at.y<-.08f)return;
        var center=at+side*.116f;center.y=.038f;
        waves[waveSlot]=new Disturbance{at=center,start=Shader.GetGlobalFloat("_NightTime"),strength=strength};
        waveSlot=(waveSlot+1)%waves.Length;
    }
    void Card60(Vector3 p,Vector3 u,Vector3 v,Color tint,bool solid=false){
        int k=corners.Count;
        corners.Add(p-u-v);corners.Add(p-u+v);corners.Add(p+u+v);corners.Add(p+u-v);
        if(solid){for(int i=0;i<4;i++)coords.Add(Vector2.one*.5f);}
        else{coords.Add(Vector2.zero);coords.Add(Vector2.up);coords.Add(Vector2.one);coords.Add(Vector2.right);}
        for(int i=0;i<4;i++)tones.Add(tint);
        tris.Add(k);tris.Add(k+1);tris.Add(k+2);tris.Add(k);tris.Add(k+2);tris.Add(k+3);
    }
    void Steam60(Vector3 camera,Vector3 right,float time){
        foreach(var grate in grates){
            float d=Vector3.Distance(camera,grate);
            if(d>26)continue;
            float fade=1-SmoothStep(0,1,InverseLerp(8,26,d));
            float t=time*1.6f-grate.z;
            // Uneven rising wisps, fading at both ends of a cycle.
            for(int j=0;j<12;j++){
                float h=Repeat(time*.51f+j/12f+grate.z*.073f,1);
                float offset=.09f*Sin(h*6+t)+.026f*Sin(17*h+t*1.6f);
                var p=grate+Vector3.up*(.08f+h*1.84f)+Vector3.left*(h*(.34f+offset*2));
                float a=fade*Min(h*12,1)*(1-h)*(1-h)*(.20f+.056f*Cos(19*h-3*t));
                Card60(p,right*(.15f+.87f*h),Vector3.up*(.19f+.32f*h),new Color(.57f,.69f,.83f,a));
            }
        }
        // splash21.gd. Two crests and a spray of droplets with staggered flight times.
        foreach(var wave in waves){
            float t=(time-wave.start)*2.15f;
            if(wave.strength<=0||t>=1||t<0)continue;
            float fade=InverseLerp(22,8,Vector3.Distance(camera,wave.at));
            if(fade<=0)continue;
            float r=(.057f+.38f*t)*wave.strength;
            float phase=Repeat(wave.start*3.1f,2*PI);
            for(int j=0;j<16;j++){
                float a=j*(PI/8)+phase;
                var axis=new Vector3(Cos(a),0,Sin(a));
                var tangent=new Vector3(-axis.z,0,axis.x);
                var c=new Color(.64f,.83f,.94f,fade*(1-t)*(.26f+.17f*Sin(7*a)));
                Card60(wave.at+axis*r,tangent*(r*.184f),axis*(.013f-.01f*t),c,true);
                if(j%3!=0&&t<.8f){
                    c.a*=.65f-t*.8f;
                    Card60(wave.at+axis*(r*.63f),tangent*(r*.119f),axis*.006f,c,true);
                }
            }
            for(int i=0;i<10;i++){
                float flight=.34f+.35f*Repeat(i*.733f,1);
                float f=t/flight;
                if(f>=1)continue;
                float a=phase+i*2.4f,reach=(.17f+.15f*Repeat(i*.413f,1))*wave.strength;
                var p=wave.at+new Vector3(Cos(a),0,Sin(a))*(f*reach);
                p.y+=t*(flight-t)*1.12f*wave.strength;
                var c=new Color(.73f,.86f,.97f,.61f*fade*InverseLerp(1,.65f,f));
                Card60(p,right*.011f,Vector3.up*(.012f+.024f*Abs(2*f-1)),c,true);
            }
        }
    }
    void Channel60(Vector3 camera,float time){
        for(int s=-1;s<=1;s+=2){
            for(int i=0;i<4;i++){
                float z=4+i*16;
                Pool60(camera,new Vector3(s*18.49f,.029f,z-.46f),new Vector3(s*20.68f,3.98f,z),false,time);
            }
            for(int j=0;j<2;j++){
                float x=-66+16*s,z=22-20*j;
                Pool60(camera,new Vector3(x-s*1.56f,.029f,z),new Vector3(x,6.83f,z),false,time);
            }
        }
        for(int i=0;i<8;i++){
            float z=-31+i*10.41f;
            Pool60(camera,new Vector3(-83.37f,.029f,z+1),new Vector3(-85.79f,2.32f,z),true,time);
        }
    }
    void Pool60(Vector3 camera,Vector3 at,Vector3 lamp,bool amber,float time){
        float dist=Vector3.Distance(camera,at);
        if(dist>23)return;
        float fade=1-SmoothStep(0,1,InverseLerp(10,23,dist));
        Vector3 reflected=Vector3.Lerp(camera,lamp,camera.y/Max(.1f,camera.y+lamp.y));
        reflected.y=at.y;
        Vector3 dir=lamp-camera;dir.y=0;dir.Normalize();
        Vector3 across=new Vector3(-dir.z,0,dir.x);
        Card60(at,Vector3.right*1.31f,Vector3.forward*2.18f,new Color(.052f,.085f,.137f,.54f*fade));
        for(int i=-12;i<=12;i++){
            float n=Sin(i*13.141f+at.z*1.93f+at.x);
            var p=at+new Vector3(.21f*Sin(31*i+at.z),.003f,i*.151f);
            float light=Exp(-Abs(Vector3.Dot(dir,p-reflected))*.91f-Abs(Vector3.Dot(across,p-reflected))*2.4f);
            Color tint=amber?new Color(1,.58f,.22f):new Color(.58f,.8f,1);
            tint.a=fade*(.085f+.51f*light)*(.58f+.29f*n+.13f*Sin(time*5+i));
            Card60(p,Vector3.right*(.7f+.46f*n),Vector3.forward*(.077f+.035f*n),tint);
        }
    }
}
