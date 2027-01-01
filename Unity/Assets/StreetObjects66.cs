using UnityEngine;
using System.Collections.Generic;
using static UnityEngine.Mathf;

// debris23.gd. A separate seed keeps the encounter random stream unchanged.
// One mesh for all 17 sites, only updated while something is moving.
public partial class Night52 {
    sealed class StreetObjects66 {
        public sealed class Item {
            public Vector3 start,p,v,center;
            public float startYaw,startTilt,yaw,tilt,age=-1,spin;
            public int first,kind;
        }
        static readonly float[] height={.16f,.258f,.58f},radius={.046f,.049f,.165f};
        static readonly Vector2[] sites={
            new(-1.62f,-1.56f),new(3.1f,7),new(-4.2f,17),new(2.6f,25),new(-2.8f,39),new(3.5f,50),
            new(3.4f,-16),new(-17,11),new(18,43),new(-35,12),new(35,28),new(-47,-20),new(-48,11),
            new(-47,43),new(-64,17),new(-81,7),new(-65,-20)
        };
        struct Band {
            public float h,r;public Color tone;
            public Band(float bottom,float width,int rgb){
                h=bottom;r=width;tone=new Color32((byte)(rgb>>16),(byte)(rgb>>8),(byte)rgb,255);
            }
        }
        static readonly Band[][] profiles={
            new Band[]{new(0,.039f,0x939a98),new(.013f,.046f,0xaa3329),new(.046f,.046f,0xf7d8a7),
                new(.065f,.046f,0xae281d),new(.13f,.046f,0xb9bdba),new(.15f,.039f,0xebe0bc),new(.16f,.039f,0x7c898c)},
            new Band[]{new(0,.043f,0x203b37),new(.021f,.049f,0x487567),new(.05f,.049f,0xddbc72),new(.117f,.049f,0x8f3727),
                new(.14f,.049f,0x36554c),new(.174f,.048f,0x65887b),new(.205f,.02f,0x395946),new(.24f,.02f,0xc4703e),new(.258f,.022f,0xdeaa6e)},
            new Band[]{new(0,.231f,0x191e26),new(.037f,.231f,0x444246),new(.05f,.151f,0xd54a2b),new(.23f,.11f,0xdad8ba),
                new(.304f,.092f,0xe34822),new(.404f,.068f,0xe8e8d1),new(.467f,.054f,0xdf4527),new(.57f,.03f,0xfea060),new(.58f,.03f,0x452b27)}
        };
        readonly Vector3[][] shapes=new Vector3[3][];
        readonly Mesh mesh=new Mesh{name="Station litter"};
        readonly GameObject root=new GameObject("Забытые вещи");
        readonly System.Random seed=new System.Random(232317);
        public readonly List<Item> all=new List<Item>(68);
        readonly List<Item> moving=new List<Item>(12);
        readonly Vector3[] coords;
        Vector3 last;
        const float floor=.03f;
        float Range(float a,float b)=>Lerp(a,b,(float)seed.NextDouble());
        public StreetObjects66(Material mat){
            var colors=new List<Color32>();var triangles=new List<int>();
            var tones=new Color32[3][];
            for(int k=0;k<3;k++){
                var verts=new List<Vector3>();var ink=new List<Color32>();
                Band[] bands=profiles[k];
                for(int j=-1;j<bands.Length;j++){
                    var lo=bands[Max(0,j)];var hi=bands[Min(bands.Length-1,j+1)];
                    int n=k==2&&j<2?4:8;
                    Vector3 rim(int q,float r){
                        float a=(q+.5f)*2*PI/n;
                        return new Vector3(Cos(a)*r,0,Sin(a)*r);
                    }
                    var low=Vector3.up*(lo.h-height[k]*.5f);var high=Vector3.up*(hi.h-height[k]*.5f);
                    for(int i=0;i<n;i++){
                        float a=j<0?0:lo.r,b=j==bands.Length-1?0:hi.r;
                        verts.Add(low+rim(i,a));verts.Add(high+rim(i,b));
                        verts.Add(high+rim(i+1,b));verts.Add(low+rim(i+1,a));
                        Color c=lo.tone*(.76f+.25f*rim(i,1).x-.09f*rim(i,1).z);c.a=1;
                        for(int t=0;t<4;t++)ink.Add(c);
                    }
                }
                shapes[k]=verts.ToArray();tones[k]=ink.ToArray();
            }
            foreach(var site in sites)for(int j=0;j<4;j++){
                int k=j==0?2:j==2?1:0;
                var p=new Vector3(site.x,floor,site.y);
                if(k!=2)p+=new Vector3(-Sign(site.x)*Range(.32f,1.82f),0,Range(-.95f,.95f));
                if(Physics.CheckSphere(p+Vector3.up*.39f,.294f,1,QueryTriggerInteraction.Ignore))continue;
                int first=colors.Count;
                all.Add(new Item{kind=k,start=p,first=first,startYaw=Range(0,360),startTilt=k!=2&&Range(0,1)<.56f?90:0});
                colors.AddRange(tones[k]);
                for(int i=first;i<colors.Count;i+=4){
                    triangles.Add(i);triangles.Add(i+1);triangles.Add(i+2);
                    triangles.Add(i);triangles.Add(i+2);triangles.Add(i+3);
                }
            }
            coords=new Vector3[colors.Count];mesh.MarkDynamic();mesh.vertices=coords;
            mesh.SetColors(colors);mesh.SetTriangles(triangles,0);
            root.AddComponent<MeshFilter>().sharedMesh=mesh;
            var draw=root.AddComponent<MeshRenderer>();draw.sharedMaterial=mat;
            draw.shadowCastingMode=UnityEngine.Rendering.ShadowCastingMode.Off;
        }
        public void Dispose(){Destroy(root);Destroy(mesh);}
        public void Reset(Vector3 p){
            last=p;moving.Clear();root.SetActive(true);
            foreach(var i in all){
                i.p=i.start;i.v=Vector3.zero;i.age=-1;i.spin=0;i.yaw=i.startYaw;i.tilt=i.startTilt;Pose(i);
            }
            mesh.vertices=coords;mesh.RecalculateBounds();
        }
        public void Hide()=>root.SetActive(false);
        void Pose(Item i){
            var rot=Quaternion.Euler(i.tilt,i.yaw,0);
            var shape=shapes[i.kind];float min=0;
            for(int n=0;n<shape.Length;n++){
                var v=rot*shape[n];min=Min(min,v.y);coords[i.first+n]=v;
            }
            i.center=i.p-Vector3.up*min;
            for(int n=0;n<shape.Length;n++)coords[i.first+n]+=i.center;
        }
        void Launch(Item i,Vector3 dir,float power){
            if(i.age>=0&&i.age<.35f)return;
            if(i.age<0){if(moving.Count==12)return;moving.Add(i);}
            var impulse=Quaternion.Euler(0,Range(-21,21),0)*Flat(dir).normalized;
            if(impulse.sqrMagnitude<.01f)impulse=Vector3.forward;
            i.yaw=Atan2(impulse.x,impulse.z)*Rad2Deg;i.spin=Range(-271,271);
            i.v=(impulse+Vector3.up*Range(.33f,.56f))*power*(i.kind==2?.56f:1);
            i.age=0;
        }
        public void Shot(Vector3 a,Vector3 b){
            var line=b-a;float len=line.sqrMagnitude;
            if(len<.001f||!root.activeSelf)return;
            foreach(var i in all){
                var p=a+line*Clamp01(Vector3.Dot(i.center-a,line)/len);
                float r=.1f+height[i.kind]*.5f;
                if((p-i.center).sqrMagnitude<r*r)Launch(i,line,7);
            }
        }
        public void Tick(float dt,Vector3 player){
            if(dt<=0||!root.activeSelf)return;
            var step=player-last;last=player;
            if(player.y<.43f&&step.sqrMagnitude>.000001f&&step.sqrMagnitude<1){
                foreach(var i in all){
                    float range=.35f+radius[i.kind];
                    if((player-i.p).sqrMagnitude<range*range)Launch(i,step,3.8f);
                }
            }
            if(moving.Count==0)return;
            for(int n=moving.Count-1;n>=0;n--){
                var i=moving[n];
                for(float left=Min(dt,.1f);left>.00001f;){
                    float h=Min(left,1f/90);left-=h;
                    i.age+=h;i.yaw+=i.spin*h;i.tilt=MoveTowards(i.tilt,i.kind==2?103:90,h*(i.kind==2?344:573));
                    i.v.y-=12*h;
                    var motion=Flat(i.v)*h;float r=radius[i.kind];
                    if(motion.sqrMagnitude>1e-8f&&Physics.SphereCast(i.p+Vector3.up*(r+.09f),r,motion.normalized,out var wall,motion.magnitude,1,QueryTriggerInteraction.Ignore)){
                        motion=motion.normalized*Max(0,wall.distance-.005f);
                        i.v=Vector3.Reflect(Flat(i.v),Flat(wall.normal).normalized)*.42f+Vector3.up*i.v.y;
                    }
                    i.p+=motion+Vector3.up*(h*i.v.y);
                    if(i.p.y<=floor){
                        i.p.y=floor;i.v.y=i.v.y<-.85f?-.36f*i.v.y:0;
                        i.v=Vector3.MoveTowards(i.v,Vector3.zero,5*h);i.spin=MoveTowards(i.spin,0,573*h);
                    }
                }
                if(i.age>2.5f||i.age>.46f&&i.v.sqrMagnitude<.01f&&i.p.y<=floor){
                    i.p.y=floor;i.tilt=i.kind==2?103:90;i.age=-1;moving.RemoveAt(n);
                }
                Pose(i);
            }
            mesh.vertices=coords;mesh.RecalculateBounds();
        }
    }
    StreetObjects66 debris66;
}
