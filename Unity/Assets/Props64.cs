using UnityEngine;
using System.Collections.Generic;
using static UnityEngine.Mathf;

// Shared, vertex-painted equipment. One static mesh per shape, no primitive colliders.
public partial class Night52 {
    sealed class Hardware64 {
        readonly List<Vector3> pos=new List<Vector3>();
        readonly List<Color32> ink=new List<Color32>();
        readonly List<int> order=new List<int>();
        void Face(Vector3 a,Vector3 b,Vector3 c,Vector3 d,Color tone){
            int k=pos.Count;
            pos.Add(a);pos.Add(b);pos.Add(c);pos.Add(d);
            for(int i=0;i<4;i++)ink.Add(tone);
            order.Add(k);order.Add(k+1);order.Add(k+2);order.Add(k);order.Add(k+2);order.Add(k+3);
        }
        public void Part(float x,float y,float z,float w,float h,float depth,Color tone,float tilt=0,float corner=0){
            var rot=Quaternion.Euler(0,0,tilt);
            var mid=new Vector3(x,y,z);var dz=Vector3.forward*depth*.5f;
            float a=w*.5f,b=h*.5f,c=Min(Min(a,b),corner);
            var loop=c>0?new Vector2[]{new(-a+c,-b),new(a-c,-b),new(a,-b+c),new(a,b-c),
                new(a-c,b),new(-a+c,b),new(-a,b-c),new(-a,-b+c)}:
                new Vector2[]{new(-a,-b),new(a,-b),new(a,b),new(-a,b)};
            for(int j=0;j<loop.Length;j++){
                var p=mid+rot*(Vector3)loop[j];var q=mid+rot*(Vector3)loop[(j+1)%loop.Length];
                float light=.76f-.29f*(q-p).normalized.x;
                Face(p-dz,p+dz,q+dz,q-dz,tone*light);
                Face(mid-dz,p-dz,q-dz,mid-dz,tone);
                Face(mid+dz,q+dz,p+dz,mid+dz,tone);
            }
        }
        public Mesh Finish(){
            var m=new Mesh();m.SetVertices(pos);m.SetColors(ink);m.SetTriangles(order,0);m.UploadMeshData(true);return m;
        }
    }
    readonly Mesh[] props64=new Mesh[7];
    Material lamp64;
    void Attach64(Transform root,int id,Material material,System.Action<Hardware64> draw){
        if(!props64[id]){var b=new Hardware64();draw(b);props64[id]=b.Finish();}
        root.gameObject.AddComponent<MeshFilter>().sharedMesh=props64[id];
        root.gameObject.AddComponent<MeshRenderer>().sharedMaterial=material;
    }
    void DisposeProps64(){foreach(var mesh in props64)if(mesh)Destroy(mesh);if(lamp64)Destroy(lamp64);}
    void PulseRadio64(){
        if(lamp64)lamp64.SetColor("_Tint",new Color(1,.79f,.39f)*(1+.45f*Sin(clock*5)));
    }
    void RigRadio64(Transform t){
        if(!lamp64){lamp64=new Material(arc.paint);lamp64.SetFloat("_Mode",5);PulseRadio64();}
        Attach64(t,0,arc.paint,b=>{
            var steel=new Color(.278f,.294f,.29f);var brass=new Color(.73f,.48f,.23f);
            b.Part(0,.35f,0,.58f,.7f,.39f,new Color(.196f,.208f,.227f));
            b.Part(0,.06f,0,.63f,.12f,.43f,Ink);
            b.Part(0,.72f,0,.61f,.04f,.41f,brass);
            b.Part(0,.91f,0,.55f,.35f,.29f,new Color(.88f,.427f,.203f),0,.028f);
            b.Part(-.23f,1.34f,0,.017f,.58f,.017f,Muted,6);
            b.Part(0,1.172f,0,.26f,.021f,.037f,Ink);
            foreach(float side in new[]{-.12f,.12f})b.Part(side,1.13f,0,.022f,.095f,.037f,Ink);
            foreach(int s in new[]{-1,1}){
                b.Part(0,.375f,s*.198f,.52f,.55f,.013f,steel);
                b.Part(-.127f,.519f,s*.211f,.18f,.117f,.012f,Cream,-5);
                b.Part(-.132f,.536f,s*.219f,.115f,.014f,.004f,Ink,-5);
                for(int j=0;j<3;j++)b.Part(0,.22f+.04f*j,s*.212f,.405f,.02f,.014f,Ink);
                for(int j=0;j<5;j++)b.Part(-.093f,.8f+.048f*j,s*.15f,.257f,.025f,.02f,Ink);
                b.Part(.14f,.865f,s*.16f,.097f,.097f,.041f,Ink,0,.028f);
                b.Part(.14f,.882f,s*.183f,.012f,.04f,.006f,Cream,-23);
                b.Part(.14f,.985f,s*.152f,.186f,.06f,.018f,Ink);
            }
        });
        var lamp=new GameObject("Tuner").transform;lamp.SetParent(t,false);
        Attach64(lamp,1,lamp64,b=>{
            foreach(int s in new[]{-1,1})b.Part(.14f,.985f,s*.165f,.163f,.035f,.011f,Color.white);
            b.Part(-.26f,1.64f,0,.053f,.059f,.053f,Color.white,0,.014f);
        });
    }
    void Case64(Transform t){
        Attach64(t,2,arc.paint,b=>{
            var hide=new Color(.22f,.33f,.34f);var brass=new Color(.77f,.56f,.29f);
            b.Part(0,.22f,0,.78f,.35f,.47f,hide,0,.038f);
            b.Part(0,.402f,0,.796f,.032f,.486f,Ink);
            b.Part(0,.467f,0,.793f,.109f,.487f,hide*1.3f,0,.024f);
            foreach(int s in new[]{-1,1}){
                b.Part(s*.281f,.279f,0,.058f,.499f,.499f,new Color(.34f,.228f,.143f));
                b.Part(s*.281f,.354f,0,.077f,.095f,.518f,brass);
                b.Part(s*.281f,.354f,0,.04f,.049f,.526f,Ink);
                b.Part(s*.111f,.552f,0,.025f,.081f,.063f,Ink);
                b.Part(s*.353f,.075f,0,.074f,.069f,.484f,brass);
            }
            b.Part(0,.591f,0,.242f,.036f,.059f,Ink,0,.009f);
            b.Part(0,.417f,0,.132f,.143f,.508f,brass,0,.018f);
            b.Part(0,.417f,0,.086f,.077f,.515f,Ink);
            b.Part(0,.427f,0,.053f,.021f,.524f,Jade);
        });
    }
    void Payphone64(Transform t){
        Attach64(t,3,arc.paint,b=>{
            var green=new Color(.15f,.45f,.34f);
            b.Part(0,.47f,0,.13f,.94f,.132f,new Color(.21f,.26f,.26f));
            b.Part(0,.057f,0,.31f,.11f,.292f,Ink);
            b.Part(0,.95f,0,.38f,.103f,.31f,Ink);
            b.Part(0,1.26f,0,.38f,.51f,.28f,green,0,.024f);
            b.Part(.036f,1.386f,0,.23f,.112f,.293f,Ink);
            b.Part(.036f,1.386f,0,.194f,.071f,.304f,Jade);
            b.Part(.036f,1.18f,0,.19f,.21f,.297f,Ink);
            for(int j=0;j<12;j++)b.Part(-.02f+(j%3)*.056f,1.255f-(j/3)*.048f,0,.039f,.028f,.308f,Muted);
            b.Part(-.196f,1.244f,0,.066f,.321f,.333f,Ink,-5,.018f);
            for(int k=-1;k<=1;k+=2)b.Part(-.196f+k*.012f,1.244f+k*.154f,0,.098f,.08f,.353f,green,-5,.02f);
        });
    }
}
