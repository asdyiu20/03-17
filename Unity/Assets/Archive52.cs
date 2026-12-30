using System;
using System.IO;
using System.Collections.Generic;
using System.Text;
using UnityEngine;
using UnityEngine.Rendering;

// Asset conversion is offline. The player reads only native mesh/texture data.
public sealed class Archive52 : IDisposable {
    readonly BinaryReader r;
    public readonly Material paint;
    public readonly Vector3[][] stops=new Vector3[5][];
    public readonly string[] rewards;
    public readonly Model[] cast=new Model[12];
    public readonly GameObject[] props=new GameObject[4];
    public readonly Dictionary<string,AudioClip> audio=new Dictionary<string,AudioClip>();

    public readonly Font font;
    public readonly GameObject city;
    public readonly List<Bounds> outlines=new List<Bounds>();
    public class Model {
        public Mesh mesh;
        public Material mat;
        public Vector3[] hand;
        public GameObject Spawn(string name) {
            var o=new GameObject(name);
            o.AddComponent<MeshFilter>().sharedMesh=mesh;
            o.AddComponent<MeshRenderer>().sharedMaterial=mat;
            return o;
        }
    }
    int Int()=>r.ReadInt32();
    Vector3 Raw()=>new Vector3(r.ReadSingle(),r.ReadSingle(),r.ReadSingle());
    Vector3 Point(){var v=Raw();v.z=-v.z;return v;}
    byte[] Blob()=>r.ReadBytes(Int());
    string Str()=>Encoding.UTF8.GetString(Blob());
    Color32 Ink(){uint b=r.ReadUInt32();return new Color32((byte)(b>>24),(byte)(b>>16),(byte)(b>>8),(byte)b);}
    int[] Indices(){
        int n=Int();var a=new int[n];
        Buffer.BlockCopy(r.ReadBytes(n*4),0,a,0,n*4);return a;
    }
    Texture2D Png(){
        var t=new Texture2D(2,2,TextureFormat.RGBA32,false);
        if(!t.LoadImage(Blob()))throw new InvalidDataException("Invalid atlas");
        t.wrapMode=TextureWrapMode.Clamp;t.filterMode=FilterMode.Bilinear;return t;
    }
    public Archive52(){
        r=new BinaryReader(File.OpenRead(Path.Combine(Application.streamingAssetsPath,"Kisaragi.bin")));
        using(r){
            if(Int()!=31752)throw new InvalidDataException("Wrong district version");
            paint=new Material(Resources.Load<Shader>("Night"));
            font=Font.CreateDynamicFontFromOSFont(new[]{"Yu Gothic","Meiryo","Arial"},48);
            city=Group("Кисараги",true);
            for(int j=0;j<4;j++){props[j]=Group(new[]{"Турель","Пистолет","Обрез","Катана"}[j],false);props[j].SetActive(false);}
            var walls=new GameObject("Коллизии");
            walls.transform.SetParent(city.transform,false);
            int nw=Int();
            for(int j=0;j<nw;j++){
                var part=new GameObject("Стена "+j);part.transform.SetParent(walls.transform,false);
                var b=part.AddComponent<BoxCollider>();b.center=Point();b.size=Raw();outlines.Add(new Bounds(b.center,b.size));
            }
            for(int k=0;k<5;k++){
                stops[k]=new Vector3[Int()];
                for(int j=0;j<stops[k].Length;j++)stops[k][j]=Point();
            }
            rewards=new string[stops[0].Length];
            for(int j=0;j<rewards.Length;j++)rewards[j]=Str();
            for(int j=0;j<cast.Length;j++)cast[j]=ReadModel(j);
            int ns=Int();
            for(int i=0;i<ns;i++){
                string name=Str();byte[] raw=Blob();
                var pcm=new float[raw.Length/2];
                for(int j=0;j<pcm.Length;j++)pcm[j]=BitConverter.ToInt16(raw,j*2)/32768f;
                var clip=AudioClip.Create(name,pcm.Length,1,24000,false);
                clip.SetData(pcm,0);audio[name]=clip;
            }
            r.BaseStream.Seek(Int(),SeekOrigin.Current); // Skip legacy UI artwork.
            if(Int()!=52317||r.BaseStream.Position!=r.BaseStream.Length)throw new InvalidDataException("Truncated district");
            Debug.Log("KISARAGI / 12 animated actors, "+nw+" walls, "+ns+" audio clips, "+rewards.Length+" caches");
        }
    }
    public void Dispose()=>r.Dispose();
    class Batch {
        public List<Vector3> pos=new List<Vector3>();
        public List<Color32> col=new List<Color32>();
        public List<int> idx=new List<int>();
    }
    // The exported district is unlit. Bake warm pools of light, cold shadow and road
    // reflections once into the vertices. Only the broad street tiles need subdivision.
    static Color32 NightTint(Vector3 p,Color c){
        float high=Mathf.Max(c.r,Mathf.Max(c.g,c.b));
        float hot=Mathf.Clamp01((high-.68f)*4.6f)*Mathf.Clamp01((high-Mathf.Min(c.g,c.b)) * 3);
        float alley=Mathf.Abs(p.x);
        float lamp=Mathf.Repeat(p.z+13,26)-13;
        float falloff=1f/(1+.24f*lamp*lamp+.56f*(alley-3.78f)*(alley-3.78f));
        float grit=Mathf.PerlinNoise(p.x*3.1f+151,p.z*16+392);
        float light= .42f + .13f*grit + .4f*falloff;
        if(p.y<.14f){
            float reflection=1/(1+5*Mathf.Pow(alley-3.85f+.15f*grit,2));
            c*=.47f+.58f*grit;
            falloff+=reflection*(.3f+grit*.9f)*(.42f+Mathf.PerlinNoise(p.x*2,p.z*.7f));
        }
        var lampColor=p.x<0 ? new Color(.97f,.48f,.23f):new Color(.32f,.75f,.91f);
        var tint=c*new Color(light*.79f,light*.93f,light*1.16f);
        tint+=lampColor*(falloff*(.115f+high*.23f));
        tint=Color.Lerp(tint,c*1.16f,hot*.92f);
        tint.a=1;return tint;
    }
    static void Asphalt(Batch b,Vector3 start,Vector3 width,Vector3 depth,Color paint){
        int nx=Mathf.Clamp(Mathf.CeilToInt(width.magnitude*3),2,84);
        int nz=Mathf.Clamp(Mathf.CeilToInt(depth.magnitude*6),2,480);
        for(int z=0;z<=nz;z++)for(int x=0;x<=nx;x++){
            var p=start+width*((float)x/nx)+depth*((float)z/nz);
            int i=b.pos.Count;b.pos.Add(p);b.col.Add(NightTint(p,paint));
            if(x==0||z==0)continue;
            b.idx.Add(i-nx-2);b.idx.Add(i-1);b.idx.Add(i);
            b.idx.Add(i-nx-2);b.idx.Add(i);b.idx.Add(i-nx-1);
        }
    }
    readonly List<TextMesh> displays=new List<TextMesh>();
    float nextUpdate;
    public void UpdateSigns(Camera view, Vector3 player){
        if(Time.unscaledTime<nextUpdate)return;
        nextUpdate=Time.unscaledTime+.08f;
        Vector3 eye=view.transform.position;
        foreach(var label in displays){
            var t=label.transform;
            var delta=t.position-eye;
            bool show=delta.sqrMagnitude<26*26 && Vector3.Dot(view.transform.forward,delta)>0
                && Vector3.Dot(delta.normalized,t.forward)>.4f;
            if(show){
                var end=t.position-delta.normalized*.24f;
                show=!Physics.Linecast(eye,end,1);
                var screen=view.WorldToViewportPoint(t.position);
                var body=view.WorldToViewportPoint(player+Vector3.up*.99f);
                if(screen.z>body.z && Mathf.Abs(screen.x-body.x)<.135f && Mathf.Abs(screen.y-body.y)<.59f)show=false;
            }
            if(label.gameObject.activeSelf!=show)label.gameObject.SetActive(show);
        }
    }
    GameObject Group(string name,bool world){
        var parent=new GameObject(name);
        int n=Int();var shapes=new Batch[n];
        for(int i=0;i<n;i++){
            var shape=shapes[i]=new Batch();int nv=Int();
            for(int j=0;j<nv;j++){shape.pos.Add(Raw());shape.col.Add(Ink());}
            shape.idx.AddRange(Indices());
            if(shape.idx.Count==0)for(int j=0;j<nv;j++)shape.idx.Add(j);
        }
        var batches=new Dictionary<Vector2Int,Batch>();
        int count=Int();
        for(int i=0;i<count;i++){
            var s=shapes[Int()];
            var x=world?Point():Raw();var y=world?Point():Raw();var z=world?Point():Raw();
            var origin=world?Point():Raw();
            Color tint=Ink();
            var key=world?new Vector2Int(Mathf.FloorToInt(origin.x/14),Mathf.FloorToInt(origin.z/14)):Vector2Int.zero;
            if(!batches.TryGetValue(key,out var b))batches.Add(key,b=new Batch());
            // The original rain billboards have no texture in a static mesh.
            if(world && s.pos.Count==4 && s.idx.Count==6)continue;
            if(world && s.pos.Count==24 && Mathf.Abs(x.x*z.z)>14 && origin.y+y.y*.5f<.12f && origin.y+y.y*.5f>-.26f){
                Asphalt(b,origin+y*.5f-x*.5f-z*.5f,x,z,tint);
                continue;
            }
            int start=b.pos.Count;
            for(int j=0;j<s.pos.Count;j++){
                var p=s.pos[j];var v=origin+p.x*x+p.y*y+p.z*z;
                Color surface=(Color)s.col[j]*tint;
                b.pos.Add(v);b.col.Add(world?NightTint(v,surface):(Color32)surface);
            }
            foreach(var k in s.idx)b.idx.Add(k+start);
        }
        if(world&&batches.Count<35)throw new InvalidDataException("District geometry is missing. Rebuild the 0.54 data.");
        foreach(var pair in batches){
            if(pair.Value.pos.Count==0)continue;
            var b=pair.Value;
            var mesh=new Mesh{indexFormat=IndexFormat.UInt32};
            mesh.SetVertices(b.pos);mesh.SetColors(b.col);mesh.SetTriangles(b.idx,0);
            mesh.UploadMeshData(true);
            var obj=new GameObject(name+" "+pair.Key);
            obj.transform.SetParent(parent.transform,false);
            obj.AddComponent<MeshFilter>().sharedMesh=mesh;
            obj.AddComponent<MeshRenderer>().sharedMaterial=paint;
        }
        int labels=Int();
        for(int i=0;i<labels;i++){
            string label=Str();var at=Point();var dir=Point();var col=Ink();float h=r.ReadSingle();
            var obj=new GameObject(label);
            obj.transform.SetParent(parent.transform,false);
            obj.transform.position=at;obj.transform.forward=-dir;
            var sign=obj.AddComponent<TextMesh>();
            sign.font=font;sign.fontSize=48;sign.characterSize=h*10/48;
            sign.anchor=TextAnchor.MiddleCenter;sign.alignment=TextAlignment.Center;
            sign.color=col;sign.text=label;if(world)displays.Add(sign);
            obj.GetComponent<MeshRenderer>().sharedMaterial=font.material;
        }
        return parent;
    }
    Model ReadModel(int index){
        var a=new Model();int n=Int();
        var ids=new Vector2[n];var uv=new Vector2[n];var col=new Color32[n];
        for(int i=0;i<n;i++){
            ids[i]=new Vector2(Int(),0);col[i]=Ink();uv[i]=new Vector2(r.ReadSingle(),r.ReadSingle());
        }
        var triangles=Indices();
        int w=Int(),h=Int();
        byte[] raw=Blob(),rgba;Vector3[] displacement=null;
        if(raw.Length!=6*w*h)throw new InvalidDataException("Bad pose track");
        if(index<3){
            var target=new Tailor55.ModelTarget();
            new Tailor55(index,w,ids,uv,col,triangles).Bake(ref w,h,raw,target);
            displacement=target.displacement;rgba=target.pixels;a.mesh=target.mesh;
        }else{
            a.mesh=new Mesh{vertices=new Vector3[n],colors32=col,uv=uv,uv2=ids,triangles=triangles,bounds=new Bounds(Vector3.up,Vector3.one*5)};
            if(index>=9)rgba=Civilian56.Build(index-9,w,h);
            else {rgba=new byte[8*w*h];for(int i=0;i<w*h;i++)Buffer.BlockCopy(raw,i*6,rgba,i*8,6);}
        }
        var poses=new Texture2D(w,h,TextureFormat.RGBAHalf,false,true){filterMode=FilterMode.Point,wrapMode=TextureWrapMode.Clamp};
        poses.LoadRawTextureData(rgba);poses.Apply(false,true);
        a.mat=new Material(paint);
        a.mat.SetTexture("_Frames",poses);a.mat.SetFloat("_Mode",Mathf.Min(index+1,4));
        if(index<3){
            a.mat.SetTexture("_Atlas",Png());a.mat.SetTexture("_Face",Png());
            a.hand=new Vector3[Int()];for(int j=0;j<a.hand.Length;j++)a.hand[j]=Vector3.Scale(Raw()+displacement[j]-Vector3.right*Tailor55.Clearance(index),index==0?new Vector3(.943f,1.012f,.967f):index==1?new Vector3(.986f,.959f,1):new Vector3(.907f,1.021f,.967f));
        }
        return a;
    }
}