using System;
using System.IO;
using System.IO.Compression;
using System.Collections.Generic;
using System.Text;
using UnityEngine;
using UnityEngine.Rendering;

// Standalone Unity content. The district, each animated actor and the audio bank load independently.
public sealed partial class Archive52 : IDisposable {
    BinaryReader r;
    static readonly string[] actors={"Kurisu","Lain","Akame","Walker","Runner","Heavy","Driver","Watchman","Drowned","LocalA","LocalB","LocalC"};
    static BinaryReader OpenBank(string name){
        var folder=Path.Combine(Application.streamingAssetsPath,"Kisaragi");
        using(var compressed=new MemoryStream()){
            for(int i=0;;i++){
                string file=Path.Combine(folder,name+"."+i.ToString("D2")+".bytes");
                if(i>0&&!File.Exists(file))break;
                using(var part=File.OpenRead(file))part.CopyTo(compressed);
            }
            compressed.Position=0;
            var bytes=new MemoryStream();
            using(var gzip=new GZipStream(compressed,CompressionMode.Decompress))gzip.CopyTo(bytes);
            bytes.Position=0;
            return new BinaryReader(bytes);
        }
    }
    void CheckEnd(string name){
        if(r.BaseStream.Position!=r.BaseStream.Length)throw new InvalidDataException("Unexpected end of "+name);
    }
    // Animation samples store the low and high bytes of the frame deltas in separate planes.
    static byte[] Poses(byte[] packed,int stride){
        int count=packed.Length/2;var values=new ushort[count];
        for(int i=0;i<count;i++){
            int diff=packed[i]|(packed[i+count]<<8);
            values[i]=unchecked((ushort)(diff+(i<stride?0:values[i-stride])));
        }
        Buffer.BlockCopy(values,0,packed,0,packed.Length);return packed;
    }
    public readonly Material paint;
    public class Vehicle {
        public Vector3 point;
        public Quaternion turn;
        public Mesh surface;
        public Color32[] good,broken;
        public bool hit,empty,medical;
        public GameObject lamps,cross;
        public float alarm;
    }
    public readonly List<Vehicle> cars=new List<Vehicle>();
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
        public Vector4[] weights;
        public Vector3[] skull;
        public Vector3[] feet;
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
        int nw;
        using(r=OpenBank("District")){
            if(Int()!=31757)throw new InvalidDataException("Wrong district version");
            paint=new Material(Resources.Load<Shader>("Night"));
            font=Font.CreateDynamicFontFromOSFont(new[]{"Yu Gothic","Meiryo","Arial"},48);
            Font.textureRebuilt+=Reprint;
            city=Group("Кисараги",true);
            for(int j=0;j<4;j++){props[j]=Group(new[]{"Турель","Пистолет","Обрез","Катана"}[j],false,j==0);props[j].SetActive(false);}
            var walls=new GameObject("Коллизии");
            walls.transform.SetParent(city.transform,false);
            nw=Int();
            for(int j=0;j<nw;j++){
                var part=new GameObject("Стена "+j);part.transform.SetParent(walls.transform,false);
                var b=part.AddComponent<BoxCollider>();var middle=Point();var size=Raw();
                // The old collision stream only stored top elevation. Restore bottom heights
                // for the arcade, record store and photo lab, including their upstairs furniture.
                float bottom=0;
                if(Mathf.Abs(middle.x+11)<4.03f && (Mathf.Abs(middle.z+13)<4.48f||Mathf.Abs(middle.z+4)<4.48f||Mathf.Abs(middle.z-14)<4.48f)){
                    if(Mathf.Abs(size.y-6.4f)<.01f)bottom=3.18f;
                    else if(Mathf.Abs(size.x-7.86f)<.01f&&Mathf.Abs(size.y-3.36f)<.01f)bottom=3.14f;
                    else if(size.y>4.4f)bottom=3.36f;
                }
                b.center=middle+Vector3.up*(bottom*.5f);b.size=size-Vector3.up*bottom;outlines.Add(new Bounds(b.center,b.size));
            }
            for(int k=0;k<5;k++){
                stops[k]=new Vector3[Int()];
                for(int j=0;j<stops[k].Length;j++)stops[k][j]=Point();
            }
            rewards=new string[stops[0].Length];
            for(int j=0;j<rewards.Length;j++)rewards[j]=Str();
            CheckEnd("District");
        }
        for(int j=0;j<actors.Length;j++){
            using(r=OpenBank(actors[j])){
                cast[j]=ReadModel(j);
                CheckEnd(actors[j]);
            }
        }
        using(r=OpenBank("Bind")){
            for(int j=3;j<=8;j++){
                var m=cast[j];int width=m.mat.GetTexture("_Frames").width;
                m.weights=new Vector4[width];
                for(int k=0;k<width;k++){
                    var p=Raw();float link=r.ReadSingle();
                    if(link<0||link>9)throw new InvalidDataException("Bone index "+link);
                    m.weights[k]=new Vector4(p.x,p.y,p.z,link);
                }
                BakeStride63(m,j-3);
            }
            CheckEnd("Bind");
        }
        using(r=OpenBank("Sounds")){
            int ns=Int();
            for(int i=0;i<ns;i++){
                string name=Str();byte[] raw=Blob();
                var pcm=new float[raw.Length/2];
                for(int j=0;j<pcm.Length;j++)pcm[j]=BitConverter.ToInt16(raw,j*2)/32768f;
                var clip=AudioClip.Create(name,pcm.Length,1,24000,false);
                clip.SetData(pcm,0);audio[name]=clip;
            }
            if(Int()!=52317||r.BaseStream.Position!=r.BaseStream.Length)throw new InvalidDataException("Truncated district");
            Debug.Log("KISARAGI / 12 animated actors, "+nw+" walls, "+ns+" audio clips, "+rewards.Length+" caches");
        }
    }
    public void Dispose(){
        Font.textureRebuilt-=Reprint;r.Dispose();
        foreach(var mat in panels63)if(mat)UnityEngine.Object.Destroy(mat);
    }
    class Batch {
        public List<Vector3> pos=new List<Vector3>();
        public List<Color32> col=new List<Color32>();
        public List<int> idx=new List<int>();
    }
    // The exported district is unlit. Bake warm pools of light, cold shadow and road
    // reflections once into the vertices. Only the broad street tiles need subdivision.
    static Color32 NightTint(Vector3 p,Color c,bool stripe=false){
        float high=Mathf.Max(c.r,Mathf.Max(c.g,c.b));
        float hot=Mathf.Clamp01((high-.59f)*5f)*(p.y>.34f?1:.27f);
        float alley=Mathf.Abs(p.x);
        float lamp=Mathf.Repeat(p.z+14-13*Mathf.Sign(p.x),26)-13;
        float falloff=1f/(1+.24f*lamp*lamp+.56f*(alley-3.78f)*(alley-3.78f));
        float grit=Mathf.PerlinNoise(p.x*3.1f+151,p.z*16+392);
        float light=.38f+.25f*grit+.64f*falloff;
        float window=Mathf.Exp(-.24f*Mathf.Abs(p.z-8.7f)-.48f*Mathf.Abs(alley-6.7f));
        Color spill=p.x<0?new Color(.018f,.57f,.84f):new Color(1,.265f,.05f);
        if(p.y<.14f){
            light*=.72f+.47f*grit;
            if(high>.56f)light+=.85f*grit;
            window+=Mathf.Exp(-.09f*Mathf.Abs(p.z-5)-.86f*Mathf.Abs(alley-4.1f))*grit*1.24f;
        }
        if(p.y<.14f){
            float reflection=1/(1+5*Mathf.Pow(alley-3.85f+.15f*grit,2));
            c*=.77f+.38f*grit;
            falloff+=reflection*grit*.14f;
        }
        var lampColor=p.x<0 ? new Color(.97f,.48f,.23f):new Color(.32f,.75f,.91f);
        var tint=c*new Color(light*.79f,light*.93f,light*1.16f);
        tint+=lampColor*(falloff*(.115f+high*.23f));
        tint+=spill*(window*(p.y<.14f?.54f:.22f)*(.32f+grit));
        tint+=District61(p,grit);
        if(p.y<.14f&&alley<4.64f)tint*=.83f+.35f*grit;
        if(stripe){
            // Chips in the zebra paint stay fixed to the asphalt as the eye moves.
            uint h=unchecked((uint)Mathf.RoundToInt(p.x*100)*73856093u ^ (uint)Mathf.RoundToInt(p.z*100)*19349663u);
            h=unchecked((h^(h>>16))*2246822519u);h^=h>>13;
            float fleck=(h&65535u)/65535f;
            float mask=Mathf.SmoothStep(0,1,Mathf.InverseLerp(.18f,.51f,fleck*.64f+grit*.36f));
            tint=Color.Lerp(new Color(.145f,.16f,.177f),new Color(.96f,.86f,.664f),mask*(.62f+.46f*grit));
        }else{
            if(p.y<.14f){
                float axis=alley-3.78f;
                float pool=Mathf.Exp(-.084f*(lamp*lamp+axis*axis));
                var sodium=p.x<0?new Color(1,.66f,.35f):new Color(.66f,.84f,.86f);
                tint+=sodium*(pool*(.051f+.057f*grit));
            }
            if(p.y>.14f&&high>.64f&&c.r>c.g*1.11f&&c.g>c.b*1.4f)
                c=new Color(c.r*1.28f,c.g*.712f,c.b*.61f);
            tint=Color.Lerp(tint,c*1.59f,hot);
        }
        tint.a=1;return tint;
    }
    static void Asphalt(Batch b,Vector3 start,Vector3 width,Vector3 depth,Color paint,bool stripe){
        int nx=Mathf.Clamp(Mathf.CeilToInt(width.magnitude*(stripe?40:3)),2,84);
        int nz=Mathf.Clamp(Mathf.CeilToInt(depth.magnitude*(stripe?38:6)),2,480);
        for(int z=0;z<=nz;z++)for(int x=0;x<=nx;x++){
            var p=start+width*((float)x/nx)+depth*((float)z/nz);
            int i=b.pos.Count;b.pos.Add(p);b.col.Add(NightTint(p,paint,stripe));
            if(x==0||z==0)continue;
            b.idx.Add(i-nx-2);b.idx.Add(i-1);b.idx.Add(i);
            b.idx.Add(i-nx-2);b.idx.Add(i);b.idx.Add(i-nx-1);
        }
    }
    public readonly List<Vector4> sources=new List<Vector4>();
    readonly List<TextMesh> displays=new List<TextMesh>();
    Material lettering;
    Texture2D glyphs;
    bool refresh=true;
    void Reprint(Font changed){if(changed==font)refresh=true;}
    void PrintSigns(){
        Texture atlas=font.material.mainTexture;
        if(!atlas)return;
        var rt=RenderTexture.GetTemporary(atlas.width,atlas.height,0,RenderTextureFormat.ARGB32);
        var old=RenderTexture.active;
        Graphics.Blit(atlas,rt);RenderTexture.active=rt;
        if(glyphs)UnityEngine.Object.Destroy(glyphs);
        glyphs=new Texture2D(rt.width,rt.height,TextureFormat.RGBA32,false);
        glyphs.ReadPixels(new Rect(0,0,rt.width,rt.height),0,0);
        var pixels=glyphs.GetPixels32();
        for(int i=0;i<pixels.Length;i++)pixels[i]=new Color32(255,255,255,pixels[i].a);
        glyphs.SetPixels32(pixels);glyphs.Apply(false,true);
        RenderTexture.active=old;RenderTexture.ReleaseTemporary(rt);
        lettering.mainTexture=glyphs;refresh=false;
    }
    public void UpdateSigns(Camera view, Vector3 player){
        Power63();
        if(!lettering)return;
        // The dynamic font can replace its atlas after a new Japanese glyph is requested.
        if(refresh)PrintSigns();
        var eye=view.transform.position;
        foreach(var label in displays){
            var t=label.transform;
            var delta=t.position-eye;
            float d=delta.sqrMagnitude;
            float fade=Mathf.Clamp01((2304-d)/1400)*Mathf.Clamp01((Vector3.Dot(delta.normalized,t.forward)+.02f)*6);
            bool show=fade>0;
            if(label.gameObject.activeSelf!=show)label.gameObject.SetActive(show);
            if(show){var c=label.color;c.a=fade;label.color=c;}
        }
    }
    GameObject Group(string name,bool world,bool sentry=false){
        var parent=new GameObject(name);
        int n=Int();var shapes=new Batch[n];
        for(int i=0;i<n;i++){
            var shape=shapes[i]=new Batch();int nv=Int();
            for(int j=0;j<nv;j++){shape.pos.Add(Raw());shape.col.Add(Ink());}
            shape.idx.AddRange(Indices());
            if(shape.idx.Count==0)for(int j=0;j<nv;j++)shape.idx.Add(j);
        }
        var faces62=world?new Facades62():null;
        var batches=new Dictionary<Vector2Int,Batch>();
        int count=Int();
        for(int i=0;i<count;i++){
            int shape=Int();var s=shapes[shape];
            var x=world?Point():Raw();var y=world?Point():Raw();var z=world?Point():Raw();
            var origin=world?Point():Raw();
            Color tint=Ink();
            // The final turret part is a translucent shadow card in Godot.
            // The static bank has no alpha texture for it.
            if(sentry&&shape==5)continue;
            if(world&&s.pos.Count==24){
                if(!faces62.Place(ref origin,ref x,ref y,ref z))continue;
                KeepProp62(origin,x,y,z);
            }
            int panel=world&&s.pos.Count==24&&
                (Mathf.Abs(x.magnitude-7.9f)<.03f||Mathf.Abs(x.magnitude-1.19f)<.03f)?Circuit63(origin):0;
            int fixture=world&&s.pos.Count==24?Emitter65(origin,x.magnitude,y.magnitude,z.magnitude,tint):0;
            if(fixture!=0){
                panel=6;
                if(fixture==3)sources.Add(new Vector4(origin.x,origin.y,origin.z,.93f));
                if(fixture==1&&Mathf.Abs(x.z)<.01f)sources.Add(new Vector4(origin.x,origin.y,origin.z,1.58f));
                if(fixture==2)sources.Add(new Vector4(origin.x,origin.y,origin.z,2.52f));
            }
            else if(panel>0)sources.Add(new Vector4(origin.x,origin.y,origin.z,panel==5?-4.5f:-2.63f));
            else if(world&&origin.y>1.8f&&origin.y<6.8f&&Mathf.Max(tint.r,tint.g,tint.b)>.81f){
                bool face=x.magnitude>.68f&&y.magnitude>.22f&&z.magnitude<.8f;
                bool lamp=y.magnitude>.5f&&x.magnitude>.31f&&x.magnitude<.34f&&tint.g>.45f;
                if(face||lamp&&Mathf.Abs(x.z)<.01f)sources.Add(new Vector4(origin.x,origin.y,origin.z,(tint.b>.78f?-1:1)*Mathf.Clamp(x.magnitude+.8f,1.7f,4.7f)));
            }
            var key=world?new Vector2Int(Mathf.FloorToInt(origin.x/14),Mathf.FloorToInt(origin.z/14)):Vector2Int.zero;
            if(panel>0)key=new Vector2Int(-1000,panel);
            // turret.gd exported the display pose. Undo it before batching the
            // rotating parts, leaving the feet and base in their original space.
            if(sentry&&shape>=2&&shape<=4){
                key=new Vector2Int(shape,0);
                x=Vector3.right;y=Vector3.up;z=Vector3.forward;origin=Vector3.zero;
            }
            if(world&&(s.pos.Count==7440||s.pos.Count==7368)){
                key=new Vector2Int(1000+cars.Count,0);
                cars.Add(new Vehicle{point=origin,turn=Quaternion.LookRotation(z,Vector3.up),
                    medical=Mathf.Abs(origin.z-17.1f)<.05f||Mathf.Abs(origin.z+9.37f)<.05f||origin.x< -71});
            }
            if(!batches.TryGetValue(key,out var b))batches.Add(key,b=new Batch());
            // The original rain billboards have no texture in a static mesh.
            if(world && s.pos.Count==4 && s.idx.Count==6)continue;
            bool stripe=Mathf.Abs(origin.x)<4.2f&&tint.r>.7f&&tint.g>.61f&&tint.b>.5f&&x.magnitude<.65f&&y.y<.02f&&origin.y>.002f&&origin.y<.02f&&Mathf.Abs(x.x*z.z)>.45f;
            if(world && s.pos.Count==24 && (Mathf.Abs(x.x*z.z)>14||stripe) && origin.y+y.y*.5f<.12f && origin.y+y.y*.5f>-.26f){
                Asphalt(b,origin+y*.5f-x*.5f-z*.5f,x,z,tint,stripe);
                continue;
            }
            int start=b.pos.Count;
            for(int j=0;j<s.pos.Count;j++){
                var p=s.pos[j];var v=origin+p.x*x+p.y*y+p.z*z;
                Color surface=(Color)s.col[j]*tint;
                b.pos.Add(v);b.col.Add(fixture>0?(Color32)Emission65(fixture,v,origin,surface):
                    panel>0?(Color32)(surface*1.35f):world?NightTint(v,surface):(Color32)surface);
            }
            foreach(var k in s.idx)b.idx.Add(k+start);
        }
        if(world)Debug.Log("FIX62 / duplicates "+faces62.duplicates+" separated "+faces62.separated+" visibility cells "+props62.Count);
        if(world&&batches.Count<35)throw new InvalidDataException("District geometry is missing. Check the district bank in StreamingAssets.");
        foreach(var pair in batches){
            if(pair.Value.pos.Count==0)continue;
            var b=pair.Value;
            var mesh=new Mesh{indexFormat=IndexFormat.UInt32};
            mesh.SetVertices(b.pos);mesh.SetColors(b.col);mesh.SetTriangles(b.idx,0);
            if(pair.Key.x>=1000){
                var car=cars[pair.Key.x-1000];
                car.surface=mesh;car.good=b.col.ToArray();car.broken=b.col.ToArray();
                for(int i=0;i<b.pos.Count;i++){
                    var color=b.col[i];
                    if(b.pos[i].y>.85f&&color.b>color.r+4){
                        car.broken[i]=b.pos[i].y<.94f?new Color32(69,91,93,255):new Color32(5,9,13,255);
                        car.good[i]=Color.Lerp((Color)color,new Color(.25f,.37f,.47f),b.pos[i].y>.99f?.53f:.12f);
                    }
                }
                mesh.colors32=car.good;
            }else mesh.UploadMeshData(true);
            var obj=new GameObject(name+" "+pair.Key);
            obj.transform.SetParent(parent.transform,false);
            obj.AddComponent<MeshFilter>().sharedMesh=mesh;
            var renderer=obj.AddComponent<MeshRenderer>();renderer.sharedMaterial=paint;
            if(pair.Key.x==-1000){
                var bulb=new Material(paint);bulb.SetFloat("_Mode",5);
                panels63[pair.Key.y]=renderer.sharedMaterial=bulb;
                Debug.Log("PANEL63 "+pair.Key.y+" vertices "+b.pos.Count);
            }
        }
        if(sentry){
            Transform Hinge(int id,string label,Transform parentNode){
                var part=parent.transform.Find(name+" "+new Vector2Int(id,0));
                part.name=label;part.SetParent(parentNode,false);return part;
            }
            var mount=Hinge(2,"Mount",parent.transform);mount.localPosition=Vector3.up*.86f;
            var receiver=Hinge(3,"Receiver",mount);
            Hinge(4,"Barrel",receiver);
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
            if(!lettering)lettering=new Material(Shader.Find("Sprites/Default")){mainTexture=font.material.mainTexture};
            obj.transform.position+=dir.normalized*.049f;
            obj.GetComponent<MeshRenderer>().sharedMaterial=lettering;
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
        if(raw.Length!=(index>=9?0:6*w*h))throw new InvalidDataException("Bad pose track");
        if(index<9)raw=Poses(raw,3*w);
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
        poses.LoadRawTextureData(rgba);poses.Apply(false,index>=9);
        a.mat=new Material(paint);
        a.mat.SetTexture("_Frames",poses);a.mat.SetFloat("_Mode",Mathf.Min(index+1,4));
        if(index<3){
            a.mat.SetTexture("_Atlas",Png());a.mat.SetTexture("_Face",Png());
            a.hand=new Vector3[Int()];for(int j=0;j<a.hand.Length;j++)a.hand[j]=Vector3.Reflect(Vector3.Scale(Raw()+displacement[j]-Vector3.right*Tailor55.Clearance(index),index==0?new Vector3(.943f,1.012f,.967f):index==1?new Vector3(.986f,.959f,1):new Vector3(.907f,1.021f,.967f)),Vector3.right);
        }
        return a;
    }
}
