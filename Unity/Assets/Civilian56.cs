using System.IO;
using UnityEngine;
using static UnityEngine.Mathf;

// Retarget the three original localbind32 meshes. Positions use metres, +Z forward.
// Build shared animation textures once. Civilians never play combat or death clips.
internal static class Civilian56 {
    public const int Idle=0,Walk=24,Run=48,Hide=72,Wave=96,Nod=120,Look=144;
    public const float Pace=1.27f,Escape=2.04f;
    struct Joint {
        public Quaternion spin;
        public Vector3 shift;
        public Joint(Quaternion r,Vector3 pivot,Vector3 dest){spin=r;shift=dest-r*pivot;}
        public Vector3 At(Vector3 v)=>spin*v+shift;
    }
    static void Skeleton(Joint[] bone,int type,int clip,float cycle){
        bool run=clip==Run,walk=clip==Walk,hide=clip==Hide,move=walk||run;
        float a=cycle*PI*2,s=Sin(a),c=Cos(a);
        float bow=clip==Nod?.5f-.5f*c:0;
        float lean=hide?33:run?17:clip==Look?8:4+type;
        float roll=move?(run?4:2.2f)*s:1.55f*s;
        float twist=move?(run?14:9)*c:3*s;
        float drop=hide?.452f+.012f*s:move?(run?.088f:.065f)+(run?.036f:.026f)*Cos(2*a):.021f+.007f*c;
        Vector3 hip=new Vector3(0,.902f,0),body=hip+new Vector3(move?.033f*s:.013f*s,-drop,hide?-.146f:0);
        bone[0]=new Joint(Quaternion.Euler(lean+bow*12,twist,roll),hip,body);
        var neck=new Vector3(0,1.49f,.008f);
        float turn=clip==Look?44*s:clip==Idle?18*s:6*s;
        bone[1]=new Joint(Quaternion.Euler((hide?48:run?7:2)+bow*23,turn,roll*.45f),neck,bone[0].At(neck));
        for(int i=0;i<2;i++){
            int side=i*2-1;
            var thigh=new Vector3(side*.105f,.902f,0);
            var knee=new Vector3(side*.105f,.488f,0);
            var shin=new Vector3(side*.105f,.095f,0);
            Vector3 socket=thigh+body-hip;
            float phase=Repeat(cycle+.5f*i,1);
            float support=run?.365f:.59f;
            float recovery=Clamp01((phase-support)/(1-support));
            float arc=Sin(PI*recovery);
            float stride=run?Escape:Pace;
            float z=phase<support?(support*.5f-phase)*stride:
                stride*support*(SmoothStep(0,1,recovery)-.5f)-.061f*Sin(2*PI*recovery);
            var target=shin+new Vector3(0,move?arc*arc*(run?.249f:.086f):0,move?z:side*(hide?.123f:.048f));
            var delta=target-socket;
            float d=Clamp(delta.magnitude,.08f,.8069f);
            float hipAngle=Acos(Clamp((.414f*.414f+d*d-.393f*.393f)/(.828f*d),-1,1));
            float pitch=Atan2(delta.z,-delta.y)+hipAngle;
            bone[2+i]=new Joint(Quaternion.Euler(-pitch*Rad2Deg,0,0),thigh,socket);
            var kneecap=bone[2+i].At(knee);
            bone[4+i]=new Joint(Quaternion.FromToRotation(shin-knee,target-kneecap),knee,kneecap);

            bool handUp=clip==Wave&&i==1;
            var shoulder=new Vector3(side*.225f,1.385f,0);
            var elbow=new Vector3(side*.225f,1.067f,0);
            float swing=move?side*c*(run?41:27):4*s;
            float upper=hide?-57:handUp?-123:run?4:walk?4:-6;
            float bend=hide?79:handUp?31:run?82+12*s*side:walk?20+6*s*side:14+type*5;
            bone[6+i]=new Joint(Quaternion.Euler(upper+swing,0,side*(handUp?39:hide?18:8)),shoulder,bone[0].At(shoulder));
            bone[8+i]=new Joint(Quaternion.Euler(upper+swing-bend,handUp?28*s:side*(hide?-36:-9),handUp?21+23*Sin(a*2):side*4),
                elbow,bone[6+i].At(elbow));
        }
    }
    public static byte[] Build(int type,int w,int h){
        var points=new Vector3[w];var groups=new int[w];
        using(var reader=new BinaryReader(File.OpenRead(Path.Combine(Application.streamingAssetsPath,"Residents.bytes")))){
            reader.BaseStream.Position=(type==0?0:type==1?1470:2920)*16;
            if(h!=168||w!=(type==0?1470:type==1?1450:1498))throw new InvalidDataException("Resident topology");
            for(int j=0;j<w;j++){
                points[j]=new Vector3(reader.ReadSingle(),reader.ReadSingle(),reader.ReadSingle());
                groups[j]=(int)reader.ReadSingle();
            }
        }
        var bones=new Joint[10];var pixels=new ushort[4*w*h];int t=0;
        for(int frame=0;frame<h;frame++){
            int clip=frame/24*24;
            float phase=(frame%24)/24f;
            Skeleton(bones,type,clip,phase);
            for(int j=0;j<w;j++){
                int id=groups[j];var v=points[j];var q=bones[id].At(v);
                if(id==4||id==5){
                    // Rotate the shoe independently of the shin to keep its sole planted.
                    var ankle=new Vector3(id==4?-.105f:.105f,.095f,0);
                    var shoe=bones[id].At(ankle)+v-ankle;
                    q=Vector3.Lerp(shoe,q,InverseLerp(.115f,.245f,v.y));
                    q=Vector3.Lerp(q,bones[id-2].At(v),.5f*InverseLerp(.44f,.508f,v.y));
                }
                if(id==2||id==3)q=Vector3.Lerp(q,bones[0].At(v),InverseLerp(.817f,.915f,v.y));
                if(id>=8)q=Vector3.Lerp(q,bones[id-2].At(v),.6f*InverseLerp(1.012f,1.096f,v.y));
                pixels[t++]=FloatToHalf(q.x);pixels[t++]=FloatToHalf(Max(.003f,q.y));pixels[t++]=FloatToHalf(q.z);t++;
            }
        }
        var raw=new byte[pixels.Length*2];System.Buffer.BlockCopy(pixels,0,raw,0,raw.Length);
        return raw;
    }
}
