using UnityEngine;
using static UnityEngine.Mathf;

// night.gdshader, in the exported coordinate system (north is positive Z).
// Static pools are baked once during unpacking. Moving fog and live relays
// reuse the transparent weather batch so they also work in the Windows player.
public sealed partial class Archive52 {
    static float Sq61(float a)=>a*a;
    static Color District61(Vector3 p,float grain){
        float x=Abs(p.x),z=p.z;
        bool ground=p.y<.14f;
        Color add=Color.clear;
        if(x>6.65f&&x<15.35f&&p.y<3.25f){
            float room=Min(Abs(z-23),Abs(z-41));
            float spot=Exp(-.19f*(Sq61(Abs(x-11)-1.94f)+room*room));
            add+=(z>35&&p.x<0?new Color(1,.71f,.42f):new Color(.69f,.85f,.82f))*(spot*.19f);
        }
        if(x>15&&x<21&&p.y<4)
            add+=new Color(.85f,.65f,.41f)*(.19f*Exp(-.19f*(Sq61(Repeat(8-z,8)-4)+Sq61(x-20))));
        if(x>21&&x<49&&z>0&&z<55){
            float market=Exp(-.235f*Sq61(Abs(p.x+35)-2.37f)-.18f*Sq61(Repeat(11.19f-z,8)-4));
            float clinic=Exp(-.054f*Sq61(p.x-40)-.023f*Sq61(z-25));
            add+=(new Color(.69f,.245f,.076f)*market+new Color(.28f,.4f,.42f)*clinic)*(.48f+.75f*grain)*(ground?.94f:.63f);
        }
        if(p.x< -44){
            float yard=Exp(-.009f*(Sq61(p.x+66)+Sq61(z-12)));
            float quay=Exp(-.084f*Sq61(p.x+85.8f)-.18f*Sq61(Repeat(6-z,10.41f)-5.205f));
            float pier=Exp(-.044f*(Sq61(Abs(p.x+66)-16)+Sq61(Abs(z-12)-10)));
            float tower=Exp(-.097f*(Sq61(p.x+56)+Sq61(z-45)))+Exp(-.089f*(Sq61(p.x+66)+Sq61(z+23)));
            var port=Color.Lerp(new Color(.095f,.58f,.68f),new Color(.99f,.31f,.06f),SmoothStep(0,1,InverseLerp(18,6,z)));
            add+=port*(.23f*tower)+new Color(1,.43f,.12f)*(.39f*quay+.108f*pier)+new Color(.034f,.079f,.102f)*yard;
            if(ground){
                float strip=PerlinNoise(p.x*6+710,z*1.4f+grain*.65f+90);
                add=add*(.41f+strip)+new Color(.044f,.054f,.069f)*strip;
            }else add*=.42f+.41f*grain;
        }
        return add;
    }
}

public sealed partial class WetNight57 {
    public int grid;
    // Project the street lights onto the wet road as in night.gdshader.
    // The projected centre follows the eye, the broken strips stay on the ground.
    void Street61(Transform lens,float time){
        var at=lens.position;
        if(at.x< -37){
            var joint=new Color(.009f,.014f,.027f,.54f);
            float x=Round(at.x*1.4f)/1.4f,z=Round(at.z*.97f)/.97f;
            for(int i=-18;i<=18;i++){
                float xx=x+i/1.4f,zz=z+i/.97f;
                if(xx< -44&&xx> -86)
                    Card60(new Vector3(xx,.019f,z),Vector3.right*.008f,Vector3.forward*18,joint,true);
                float left=Max(-86,x-13),right=Min(-44,x+13);
                if(right>left)Card60(new Vector3((left+right)*.5f,.019f,zz),Vector3.right*((right-left)*.5f),Vector3.forward*.011f,joint,true);
            }
        }
        if(Abs(at.x)>13)return;
        float k=at.y/Max(.2f,at.y+3.25f);
        for(int side=-1;side<=1;side+=2){
            for(int id=-2;id<=5;id++){
                float z=13*id-1;
                if(Abs(at.z-z)>22||z< -9||z>64)continue;
                Color light=side<0?new Color(1,.61f,.31f):new Color(.66f,.84f,.97f);
                float x=Lerp(at.x,side*3.78f,k);
                float mid=Lerp(at.z,z,k);
                for(int j=-18;j<=18;j++){
                    float zz=(Round(mid*9)+j)/9;
                    float warp=PerlinNoise(zz*13+166,side+76)-.5f;
                    float shine=PerlinNoise(zz*23+200,x*5+23);
                    light.a=Exp(-Abs(zz-mid)*1.31f)*(.034f+.42f*SmoothStep(0,1,InverseLerp(.25f,.76f,shine)))
                        *Clamp01((22-Abs(at.z-z))*.16f)*Clamp01((4.55f-Abs(x))*2);
                    if(OpenCut62(x,zz))continue;
                    Card60(new Vector3(x+warp*.45f,.026f,zz),Vector3.right*(.31f+.42f*shine),Vector3.forward*.113f,light);
                }
            }
        }
        foreach(var c in city.cars){
            if(!c.medical||(c.point-at).sqrMagnitude>400)continue;
            float pulse=.39f+.61f*SmoothStep(0,1,InverseLerp(.22f,.91f,Sin(time*2.3f)));
            for(int dir=-1;dir<=1;dir+=2)for(int side=-1;side<=1;side+=2){
                var p=c.point+c.turn*new Vector3(.61f*side,.64f,dir*2.19f);
                if(Vector3.Dot(c.turn*Vector3.forward*dir,at-p)<0)continue;
                Card60(p,lens.right*.42f,lens.up*.31f,new Color(1,.28f,.05f,.69f*pulse));
                Card60(p,lens.right*.12f,lens.up*.044f,new Color(1,.62f,.22f,.91f*pulse),true);
                p.y=.032f;
                Card60(p,c.turn*Vector3.right*.37f,c.turn*Vector3.forward*1.23f,new Color(1,.32f,.11f,.41f*pulse));
            }
        }
    }
    // Back-to-front layers approximate the extra scattering over the base
    // distance fog. They are depth-tested against the city, never the HUD.
    static readonly float[] ranges61={53,42,34,28,23,19,15,12,9,7};
    void Haze61(Transform lens,float time){
        var at=lens.position;
        if(at.x< -34){
            for(int side=0;side<2;side++){
                if((grid&(1<<side))==0)continue;
                var lamp=side==0?new Vector3(-56,0,45):new Vector3(-66,0,-23);
                var light=side==0?new Color(.095f,.58f,.68f,.47f):new Color(.99f,.31f,.06f,.47f);
                Card60(lamp+Vector3.up*.034f,Vector3.right*4,Vector3.forward*6,light);
                for(int s=-1;s<=1;s+=2)
                    Card60(new Vector3(-66+s*16,.035f,side==0?22:2),Vector3.right*2,Vector3.forward*6,
                        new Color(1,.43f,.12f,.29f));
            }
            if(grid==3)Card60(new Vector3(-66,.036f,12),Vector3.right*12,Vector3.forward*12,new Color(.99f,.24f,.09f,.24f));
        }
        var mist=Color.Lerp(new Color(.162f,.205f,.365f),new Color(.09f,.244f,.317f),InverseLerp(-40,-63,at.x));
        mist=Color.Lerp(mist,new Color(.073f,.156f,.173f),InverseLerp(43,63,at.x)*InverseLerp(11,28,at.z));
        float tan=Tan(eye.fieldOfView*Deg2Rad*.5f)*1.02f;
        foreach(float d in ranges61){
            var center=at+lens.forward*d;
            float height=d*tan;
            var u=lens.right*(height*eye.aspect);
            var v=lens.up*height;
            float opacity=Lerp(.005f,.065f,InverseLerp(9,37,d));
            int k=corners.Count;
            Card60(center,u,v,mist,true);
            for(int j=k;j<k+4;j++){
                var p=corners[j];
                float noise=PerlinNoise(p.x*.08f+42+time*.012f,p.z*.08f+34);
                var c=mist+Color.white*(.027f*noise-.042f*SmoothStep(0,1,InverseLerp(3,16,p.y)));
                c.a=opacity*(.86f+.23f*noise);
                tones[j]=c;
            }
        }
    }
}
