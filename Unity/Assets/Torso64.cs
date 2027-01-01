using UnityEngine;
using static UnityEngine.Mathf;

// actor.gd: lower-body travel continues under reload, shove and long-gun aim.
// Composite one row only for the local actor while layers are actually in use.
public partial class Night52 {
    sealed class Overlay64 {
        public Texture2D row,source;
        public Color[] points;
        public float[] torso;
        readonly float[] locks;
        readonly int actor;
        public Overlay64(Texture2D tex,int hero){
            source=tex;int n=tex.width;
            row=new Texture2D(n,1,TextureFormat.RGBAFloat,false,true){
                wrapMode=TextureWrapMode.Clamp,filterMode=FilterMode.Point,name="Upper and lower body"
            };
            points=new Color[n];torso=new float[n];
            actor=hero;locks=new float[n];
            bool mage=hero==1;
            for(int i=0;i<n;i++){
                var rest=tex.GetPixel(i,0);
                bool sleeves=mage?(i>=2645&&i<3123||i>=3637&&i<4047||i>=5272)
                    :(i>=2025&&i<2376||i>=2834&&i<3185||i>=4422&&i<4654||i>=6218);
                bool hair=mage?i>=240&&i<1271||i>=1524&&i<1586:
                    i>=433&&i<1216||(hero==2?i>=5314&&i<6370||i>=7326&&i<7444:i>=5966);
                locks[i]=hair?Clamp01((1.57f-rest.g)*(mage?4.7f:hero==2?1.32f:2.2f)):0;
                torso[i]=sleeves||hair?1:SmoothStep(0,1,InverseLerp(.82f,1.19f,rest.g));
            }
        }
        public void Bake(Vector4 upper,Vector4 lower,float blend,float radians,Vector4 breeze){
            int n=source.width;
            var data=source.GetPixelData<ushort>(0);
            float sn=Sin(radians),cs=Cos(radians);
            int k0=4*n*(int)upper.x,k1=4*n*(int)upper.y;
            int k2=4*n*(int)lower.x,k3=4*n*(int)lower.y;
            int k4=4*n*Next68((int)upper.x),k5=4*n*Next68((int)upper.y);
            Vector3 Read(int k)=>new Vector3(HalfToFloat(data[k]),HalfToFloat(data[k+1]),HalfToFloat(data[k+2]));
            for(int i=0;i<n;i++){
                int k=i*4;
                float mix=blend*(1-torso[i]);
                Vector3 p=Vector3.zero;
                if(mix<1)p=Vector3.LerpUnclamped(Read(k+k0),Read(k+k1),upper.z);
                if(upper.w>0&&mix<1){
                    Vector3 next=Vector3.LerpUnclamped(Read(k+k4),Read(k+k5),upper.z);
                    p=Vector3.LerpUnclamped(p,next,upper.w);
                }
                if(mix>0)p=Vector3.LerpUnclamped(p,Vector3.LerpUnclamped(Read(k+k2),Read(k+k3),lower.z),mix);
                if(torso[i]>0&&radians!=0){
                    float y=p.y-1.33f,z=p.z;
                    p.y+=torso[i]*(y*(cs-1)-z*sn);
                    p.z+=torso[i]*(z*(cs-1)+y*sn);
                }
                // Forward streaming is already baked into walk/run. Add lateral drag,
                // loose ends and landing compression only, leaving the roots fixed.
                float len=locks[i];
                if(len>0){
                    float wave=breeze.z-3.1f*len+p.x*6;
                    float tip=len*len*(actor==2?1:actor==1?.17f:.55f);
                    p.x+=tip*(breeze.y+(.018f+.015f*breeze.x)*Sin(wave)+.025f*Sin(.5f*wave));
                    p.y+=tip*(breeze.w+.016f*breeze.x*Cos(wave));
                    p.z-=tip*(.05f*breeze.x+.62f*Abs(breeze.y)+.015f*Sin(2*wave));
                }
                points[i]=new Color(p.x,p.y,p.z,1);
            }
            row.SetPixels(points);row.Apply(false,false);
        }
    }
    readonly Overlay64[] layers64=new Overlay64[3];
    float legs64,aimPitch64;
    bool layered64;
    void DisposeLayers64(){foreach(var layer in layers64)if(layer!=null)Destroy(layer.row);}
    Vector3 Wrist64(Vector3 p){
        Vector3 pivot=Vector3.up*1.33f;
        return pivot+Quaternion.Euler(aimPitch64,0,0)*(p-pivot);
    }
    void PoseHero64(Vector4 sample,float dt,int clip,bool moving,bool ready,bool side,bool air,bool preview){
        bool act=hero!=2&&(clip==272||clip==304||clip==336);
        legs64=air||preview?0:MoveTowards(legs64,act&&moving?1:0,dt*10);
        float target=hero!=2&&ready&&!air&&!preview&&reload<=0&&melee<=0?Clamp(pitch,-30,42):0;
        aimPitch64=air||preview?0:Lerp(aimPitch64,target,1-Exp(-dt*19));
        if(Abs(aimPitch64)<.1f)aimPitch64=0;
        bool active=legs64>0||aimPitch64!=0;
        var draw=avatar.GetComponent<MeshRenderer>();
        var tex=(Texture2D)arc.cast[hero].mat.GetTexture("_Frames");
        var layer=layers64[hero]??(layers64[hero]=new Overlay64(tex,hero));
        int start=side?208:ready?120:32;
        float f=Repeat(gait*32,32);int j=FloorToInt(f);
        var breeze=new Vector4(wind66,sweep66,flow66,compression*.108f);
        upper68=sample;lower68=new Vector4(start+j,start+(j+1)%32,f-j,0);wind68=breeze;
        layer.Bake(sample,lower68,legs64,aimPitch64*Deg2Rad,breeze);
        Texture2D applied=layer.row;
        var block=Current(draw);block.SetTexture("_Frames",applied);block.SetVector("_Pose",sample);
        draw.SetPropertyBlock(block);layered64=active;
    }
}
