using System.Collections.Generic;
using UnityEngine;
using static UnityEngine.Mathf;

// Translucent PS2-style strokes. One mesh for all spells, sparks and fragments.
// Simulation time comes from the game loop, not wall time, so reading freezes them.
public partial class Night52 {
    sealed class Strokes64 {
        readonly Mesh surface;
        readonly Material ink;
        readonly GameObject root;
        readonly List<Vector3> pos=new List<Vector3>(8192);
        readonly List<Color32> colors=new List<Color32>(8192);
        readonly List<int> indices=new List<int>(12288);
        public Vector3 right,up,forward;
        public int Count=>pos.Count;
        public Strokes64(){
            root=new GameObject("03:17 / strokes");
            surface=new Mesh{name="Shared combat strokes"};surface.MarkDynamic();
            ink=new Material(Shader.Find("Sprites/Default")){renderQueue=3020};
            root.AddComponent<MeshFilter>().sharedMesh=surface;
            var draw=root.AddComponent<MeshRenderer>();draw.sharedMaterial=ink;
            draw.shadowCastingMode=UnityEngine.Rendering.ShadowCastingMode.Off;
            draw.receiveShadows=false;
        }
        public void Dispose(){Object.Destroy(root);Object.Destroy(ink);Object.Destroy(surface);}
        public void Clear(){surface.Clear();pos.Clear();colors.Clear();indices.Clear();}
        public void Open(Transform lens){
            Clear();right=lens.right;up=lens.up;forward=lens.forward;
        }
        public void Close(){
            if(pos.Count==0)return;
            surface.SetVertices(pos);surface.SetColors(colors);surface.SetTriangles(indices,0);
        }
        public void Quad(Vector3 a,Vector3 b,Vector3 c,Vector3 d,Color color,float alpha,float tail=-1){
            int k=pos.Count;if(k>=60000)return;
            pos.Add(a);pos.Add(b);pos.Add(c);pos.Add(d);
            color.a=Clamp01(alpha);colors.Add(color);colors.Add(color);
            if(tail>=0)color.a=Clamp01(tail);
            colors.Add(color);colors.Add(color);
            indices.Add(k);indices.Add(k+1);indices.Add(k+2);
            indices.Add(k);indices.Add(k+2);indices.Add(k+3);
        }
        public void Line(Vector3 a,Vector3 b,float width,Color color,float alpha,float taper=1){
            Vector3 n=Vector3.Cross(forward,b-a).normalized*(width*.5f);
            Quad(a-n,a+n,b+n*taper,b-n*taper,color,alpha);
        }
        public void Light(Vector3 a,Vector3 b,float w,Color color,float alpha){
            Line(a,b,w*3.1f,color,alpha*.12f);Line(a,b,w*1.35f,color,alpha*.75f);
            Line(a,b,w*.49f,new Color(.89f,.97f,1),alpha);
        }
        public void Glow(Vector3 p,float r,Color color,float alpha){
            Vector3 a=right*r;
            for(int i=1;i<=10;i++){
                float angle=i*.62831853f;
                Vector3 b=(right*Cos(angle)+up*Sin(angle))*r;
                Quad(p,p,p+a,p+b,color,alpha,0);a=b;
            }
        }
        public void Star(Vector3 p,float w,Color color,float alpha){
            var x=right*w;var y=up*w;
            Quad(p-x,p+y*1.61f,p+x,p-y*1.61f,color,alpha);
        }
        public void Loop(Vector3 p,float r,float w,Color color,float alpha,float phase,int count,float gap=0,bool face=false){
            var x=face?right:Vector3.right;var y=face?up:Vector3.forward;
            float inc=2*PI/count;
            for(int i=0;i<count;i++){
                float a=i*inc+phase,b=a+inc*(1-gap);
                var u=x*Cos(a)+y*Sin(a);var v=x*Cos(b)+y*Sin(b);
                Quad(p+u*(r-w*.5f),p+u*(r+w*.5f),p+v*(r+w*.5f),p+v*(r-w*.5f),color,alpha);
            }
        }
    }
    static readonly Color ice64=new Color(.29f,.875f,1),seal64=new Color(.67f,.46f,1),
        hot64=new Color(1,.34f,.21f),gold64=new Color(1,.82f,.51f);
    Strokes64 fx64;
    enum Flash64 { Beam,Chain,Seal,Circle,Surge,Shot,Spark,Smoke,Brass,Steel }
    struct Stroke64 {
        public Flash64 type;public Vector3 a,b;public float age,life,size,seed;
        public int bounce;
    }
    readonly List<Stroke64> pulses64=new List<Stroke64>(128);
    readonly System.Random noise64=new System.Random(17323);
    float Noise64()=> (float)noise64.NextDouble();
    void Emit64(Flash64 type,Vector3 a,Vector3 b,float life,float size=1,float delay=0){
        if(Duo68&&!receiving68&&(type==Flash64.Shot||type==Flash64.Beam||type==Flash64.Steel||type==Flash64.Chain)){
            effect68=(byte)((int)type+1);source68=a;target68=b;
        }
        if(pulses64.Count>=128)pulses64.RemoveAt(0);
        pulses64.Add(new Stroke64{type=type,a=a,b=b,life=life,size=size,age=-delay,seed=Noise64()*32});
    }
    void Reset64(){ResetReel67();pulses64.Clear();fx64?.Clear();bladePrev64=false;}
    void Tick64(float dt){
        if(fx64==null)fx64=new Strokes64();
        fx64.Open(cam.transform);
        for(int i=pulses64.Count-1;i>=0;i--){
            Stroke64 shot=pulses64[i];
            if(shot.age>=shot.life){pulses64.RemoveAt(i);continue;}
            if(shot.age>=0){
                if(shot.type<=Flash64.Surge)Spell64(shot);
                else DrawShot64(ref shot,dt);
            }
            shot.age+=dt;pulses64[i]=shot;
        }
        if(hero==1&&hp>0)Field64();
        Slash64();
        Warnings65();
        if(depot&&page!=Page.Select)Concourse68();
        if(!depot)PaperLight65();
        DrawEcho67();
        fx64.Close();
    }
}
