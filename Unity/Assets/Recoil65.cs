using UnityEngine;
using static UnityEngine.Mathf;

// survivor.gd / kick_pose. Only update a single strip on frames with active recoil.
public sealed class Recoil65 : MonoBehaviour {
    Texture2D row;
    Vector2[] weights;
    public static float Ramp(float a,float b,float x)=>SmoothStep(0,1,InverseLerp(a,b,x));
    public static Vector3 Bend(Vector3 p,Vector3 kick,float trunk,float skull){
        Vector3 axis=new Vector3(kick.z,0,-kick.x);
        var arc=Vector3.Cross(axis,p-Vector3.up*.86f);
        return p+trunk*(arc+.5f*Vector3.Cross(axis,arc))+skull*new Vector3(.19f*kick.x,0,kick.y);
    }
    public Texture2D Pose(Texture2D src,Vector4[] bind,Vector4 pose,Vector3 kick){
        int n=src.width;
        if(!row){
            row=new Texture2D(n,1,TextureFormat.RGBAFloat,false,true){
                wrapMode=TextureWrapMode.Clamp,filterMode=FilterMode.Point,name="Impact / 03:17"};
            weights=new Vector2[n];
            for(int i=0;i<n;i++)weights[i]=new Vector2(Ramp(.7f,1.31f,bind[i].y),Ramp(1.44f,1.69f,bind[i].y));
        }
        var input=src.GetPixelData<ushort>(0);var output=row.GetPixelData<Color>(0);
        int a=4*n*(int)pose.x,b=4*n*(int)pose.y;
        Vector3 Read(int k)=>new Vector3(HalfToFloat(input[k]),HalfToFloat(input[k+1]),HalfToFloat(input[k+2]));
        for(int i=0;i<n;i++){
            Vector3 p=Vector3.LerpUnclamped(Read(a+4*i),Read(b+4*i),pose.z);
            if(weights[i].x>0)p=Bend(p,kick,weights[i].x,weights[i].y);
            output[i]=new Color(p.x,p.y,p.z,1);
        }
        row.Apply(false,false);return row;
    }
    void OnDestroy(){if(row)Destroy(row);}
}

public partial class Night52 {
    void Express65(Mob m,Vector4 sample,Vector3 action){
        if(m.hurt>0){
            float t=Clamp01(1-m.hurt/.4f);
            float strength=m.big?.38f:m.kind==2?.74f:m.kind==1?1.12f:1;
            float pulse=strength*Recoil65.Ramp(0,.15f,t)*(1-Recoil65.Ramp(.20f,.80f,t));
            float head=Recoil65.Ramp(1.43f,1.54f,m.hitLevel);
            float late=strength*Recoil65.Ramp(.04f,.23f,t)*(1-Recoil65.Ramp(.24f,.65f,t))*head;
            var local=m.obj.transform.InverseTransformDirection(m.impact65);
            float lean=pulse*Lerp(.085f,.18f,head);
            action+=new Vector3(local.x*lean,local.z*.07f*late,local.z*lean);
        }
        bool active=action.sqrMagnitude>.000001f;
        bool restoring=m.bend65!=Vector3.zero;
        m.bend65=active?action:Vector3.zero;
        if(!active&&!restoring){ApplyPose(m.obj,sample);return;}
        var draw=m.obj.GetComponent<MeshRenderer>();
        var model=arc.cast[3+m.kind];
        var tex=(Texture2D)model.mat.GetTexture("_Frames");
        if(active){
            if(!m.overlay65)m.overlay65=m.obj.AddComponent<Recoil65>();
            tex=m.overlay65.Pose(tex,model.weights,sample,action);
        }
        var block=Current(draw);
        block.SetTexture("_Frames",tex);block.SetVector("_Pose",sample);
        draw.SetPropertyBlock(block);
    }
    void BossPose65(Mob m,float dt){
        Duel d=m.duel;float u=Clamp01(1-d.left/Max(.001f,d.total));
        int clip=48;float frame;Vector3 lean;
        if(d.state==State.Warning||d.state==State.Strike){
            bool wind=d.state==State.Warning;
            var coil=d.move==Act.Slam?new Vector3(-.119f,0,-.116f):
                d.move==Act.Bell?new Vector3(.107f,0,.081f):
                d.move==Act.Rush?new Vector3(.055f,0,.165f):
                d.move==Act.Wave?new Vector3(0,0,.192f):new Vector3(-.055f,0,-.063f);
            var drive=d.move==Act.Slam?new Vector3(.096f,0,.22f):
                d.move==Act.Rush?new Vector3(-.026f,0,.238f):
                d.move==Act.Wave?new Vector3(0,0,-.112f):new Vector3(-coil.x,0,.077f);
            if(wind){
                float load=Recoil65.Ramp(0,d.move==Act.Rush?.67f:.85f,u);
                float release=Recoil65.Ramp(.79f,1,u);
                frame=8*load+3*release;
                lean=Vector3.Lerp(load*coil,drive,release*.81f);
            }else{
                float strike=Recoil65.Ramp(0,.16f,u);
                frame=11+4*strike+8*Recoil65.Ramp(.08f,1,u);
                lean=Vector3.Lerp(coil,drive,.81f+.19f*strike)*(1-Recoil65.Ramp(d.move==Act.Rush?.73f:.22f,1,u));
            }
        }else{
            bool broken=d.state==State.Broken;
            clip=72;
            float weight=1-Recoil65.Ramp(.38f,1,u);
            frame=weight*(broken?11:7)+weight*Sin(PI*3*u);
            lean=new Vector3(broken?.081f:0,0,broken?.24f:.104f)*weight*Recoil65.Ramp(0,.17f,u);
        }
        Express65(m,m.motion.Sample(clip,frame,24,dt,.104f),lean);
    }
}
