using UnityEngine;
using static UnityEngine.Mathf;

// A single shallow capture, cut at pavement level. All puddles share the same camera.
// Project on a world-locked grid so the broken reflection stays on the road while turning.
public sealed partial class WetNight57: MonoBehaviour {
    public bool reflect;
    Mesh paint;
    MeshRenderer brush;
    Material palette;
    Texture2D streak;
    Camera eye,mirror;
    RenderTexture film;
    Mesh sheet;
    MeshRenderer skin;
    Material glaze;
    const int X=133,Z=203;
    const float ground=.012f;
    readonly Vector3[] v=new Vector3[X*Z];
    readonly Color32[] color=new Color32[X*Z];
    readonly Vector2[] uv=new Vector2[X*Z];
    readonly float[] wet=new float[65536],ridge=new float[65536];
    Matrix4x4 projection;
    float next;
    Vector3 last,look;
    public void Setup(Camera camera,Archive52 data){
        city=data; MakeLamps();MakeSurface();PaintStreet();
        eye=camera;
        mirror=new GameObject("В отражении").AddComponent<Camera>();mirror.enabled=false;
        film=new RenderTexture(256,144,16){filterMode=FilterMode.Bilinear,wrapMode=TextureWrapMode.Clamp};
        var lane=new GameObject("Лужи");lane.layer=4;
        sheet=new Mesh();sheet.MarkDynamic();
        int[] index=new int[(X-1)*(Z-1)*6];int t=0;
        for(int z=1;z<Z;z++)for(int x=1;x<X;x++){
            int i=z*X+x;
            index[t++]=i-1;index[t++]=i;index[t++]=i-X;
            index[t++]=i-1;index[t++]=i-X;index[t++]=i-X-1;
        }
        var roll=new System.Random(389);
        for(int i=0;i<65536;i++){
            int x=i%256,z=i/256;
            float wave=(float)roll.NextDouble()-.5f;
            ridge[i]=PerlinNoise(x*.37f+1,z*1.14f+7)-.5f+wave*.54f;
            float pool=PerlinNoise(53+x*.073f,38+z*.051f)+ridge[i]*.32f;
            wet[i]=(.035f+.36f*SmoothStep(0,1,Clamp01((pool-.36f)*5)))*(.74f+wave*.57f);
        }
        sheet.vertices=v;sheet.triangles=index;
        lane.AddComponent<MeshFilter>().sharedMesh=sheet;
        skin=lane.AddComponent<MeshRenderer>();
        glaze=new Material(Shader.Find("Sprites/Default")){mainTexture=film,renderQueue=2980};
        skin.sharedMaterial=glaze;
        skin.shadowCastingMode=UnityEngine.Rendering.ShadowCastingMode.Off;
    }
    void OnDisable(){if(brush)brush.enabled=false;if(skin)skin.enabled=false;if(halos)halos.enabled=false;if(road)road.SetActive(false);}
    void OnDestroy(){
        if(brush)Destroy(brush.gameObject);Destroy(paint);Destroy(palette);Destroy(streak);
        if(road)Destroy(road);Destroy(chips);Destroy(splashes);Destroy(spots);Destroy(pavement);
        if(mirror)Destroy(mirror.gameObject);
        if(skin)Destroy(skin.gameObject);
        if(film)film.Release();
        if(halos)Destroy(halos.gameObject);Destroy(flare);Destroy(radial);Destroy(haloMesh);Destroy(glaze);Destroy(film);Destroy(sheet);
    }
    void OnPreCull(){
        if(!eye)return;
        Lights();
        Raindrops();
        brush.enabled=true;
        if(!reflect){skin.enabled=false;return;}
        Vector3 p=eye.transform.position,forward=eye.transform.forward;
        if(p.y<.14f||forward.y>.6f){skin.enabled=false;return;}
        skin.enabled=true;
        if(Time.unscaledTime<next&&(last-p).sqrMagnitude<.015f&&Vector3.Dot(look,forward)>.998f)return;
        next=Time.unscaledTime+.055f;last=p;look=forward;
        mirror.CopyFrom(eye);mirror.enabled=false;mirror.targetTexture=film;
        mirror.cullingMask=eye.cullingMask&~(1<<4);mirror.allowMSAA=false;
        mirror.transform.position=new Vector3(p.x,2*ground-p.y,p.z);
        mirror.worldToCameraMatrix=eye.worldToCameraMatrix*Matrix4x4.TRS(Vector3.up*(2*ground),Quaternion.identity,new Vector3(1,-1,1));
        Vector3 n=mirror.worldToCameraMatrix.MultiplyVector(Vector3.up);
        var cut=mirror.worldToCameraMatrix.MultiplyPoint(Vector3.up*.067f);
        mirror.projectionMatrix=eye.CalculateObliqueMatrix(new Vector4(n.x,n.y,n.z,-Vector3.Dot(cut,n)));
        projection=mirror.projectionMatrix*mirror.worldToCameraMatrix;
        bool invert=GL.invertCulling;
        try{GL.invertCulling=!invert;mirror.Render();}
        finally{GL.invertCulling=invert;}
        int left=RoundToInt((p.x+forward.x*6)*6)-X/2, bottom=RoundToInt((p.z+forward.z*6)*10)-Z/2;
        for(int j=0;j<Z;j++)for(int i=0;i<X;i++){
            int k=j*X+i,h=((left+i)&255)+(((bottom+j)&255)<<8);
            Vector3 a=v[k]=new Vector3((left+i)/6f,ground,(bottom+j)*.10f);
            Vector4 b=projection*new Vector4(a.x,a.y,a.z,1);
            float iz=.5f/Max(.15f,b.w);
            float shake=ridge[h];
            uv[k]=new Vector2(.5f+b.x*iz+shake*.014f,.5f+b.y*iz+shake*.057f);
            float alpha=(Abs(a.x)<4&&Abs(a.z+.67f)<1.08f?.45f:1)*wet[h]*Clamp01(b.w-.25f)*Clamp01((15-b.w)*.25f)*Clamp01(Min(Min(i,X-1-i),Min(j,Z-1-j))*.2f);
            if(OpenCut62(a.x,a.z))alpha=0;
            color[k]=new Color32(246,242,248,(byte)(255*alpha));
        }
        sheet.vertices=v;sheet.uv=uv;sheet.colors32=color;sheet.RecalculateBounds();
    }
    Archive52 city;
    Mesh haloMesh;
    MeshRenderer halos;
    Material flare;
    Texture2D radial;
    readonly System.Collections.Generic.List<Vector3> corners=new System.Collections.Generic.List<Vector3>();
    readonly System.Collections.Generic.List<Vector2> coords=new System.Collections.Generic.List<Vector2>();
    readonly System.Collections.Generic.List<Color32> tones=new System.Collections.Generic.List<Color32>();
    readonly System.Collections.Generic.List<int> tris=new System.Collections.Generic.List<int>();
    void MakeLamps(){
        radial=new Texture2D(64,64,TextureFormat.RGBA32,false);
        for(int i=0;i<4096;i++){
            float u=(i%64-31.5f)/32,v=(i/64-31.5f)/32,r=u*u+v*v;
            radial.SetPixel(i%64,i/64,new Color(1,1,1,Clamp01(.34f*Exp(-4*r)+.65f*Exp(-29*r)+.33f*Exp(-196*v*v-7*u*u))));
        }
        radial.Apply();radial.wrapMode=TextureWrapMode.Clamp;
        halos=new GameObject("Свет витрин").AddComponent<MeshRenderer>();
        haloMesh=new Mesh();haloMesh.MarkDynamic();
        halos.gameObject.AddComponent<MeshFilter>().sharedMesh=haloMesh;
        flare=new Material(Shader.Find("Sprites/Default")){mainTexture=radial};halos.sharedMaterial=flare;
        Debug.Log("Store lights: "+city.sources.Count);
    }
    void Lights(){
        halos.enabled=true;
        corners.Clear();coords.Clear();tones.Clear();tris.Clear();
        var axis=eye.transform;
        float time=Shader.GetGlobalFloat("_NightTime");
        foreach(var src in city.sources){
            Vector3 center=src;
            var delta=center-axis.position;
            float d=delta.magnitude;
            if(d<1||d>37||Vector3.Dot(axis.forward,delta)<.43f*d)continue;
            float radius=Abs(src.w)*.69f;
            center-=delta/d*Min(.49f,radius*.14f);
            var x=axis.right*radius*.8f;var y=axis.up*Min(1.35f,radius*.73f);
            int k=corners.Count;
            corners.Add(center-x-y);corners.Add(center-x+y);corners.Add(center+x+y);corners.Add(center+x-y);
            coords.Add(Vector2.zero);coords.Add(Vector2.up);coords.Add(Vector2.one);coords.Add(Vector2.right);
            tris.Add(k);tris.Add(k+1);tris.Add(k+2);tris.Add(k);tris.Add(k+2);tris.Add(k+3);
            int circuit=Archive52.Circuit63(src);
            float cycle=time+src.x*3.17f;
            float flux=.85f+.11f*Sin(cycle*3.9f)+.04f*Sin(cycle*11.3f);
            if(circuit>0)flux=Archive52.Filament63(circuit,time);
            Color c=src.w<0?new Color(.54f,.91f,1):new Color(1,.36f,.105f);
            c.a=flux*(src.w<0?.28f:.34f)*Clamp01((37-d)/19);
            if(src.w>0&&src.w<1)c=new Color(1,.174f,.047f,c.a*1.65f);
            for(int j=0;j<4;j++)tones.Add(c);
        }
        NeonRoad63(axis,time);
        Channel60(axis.position,time);
        Steam60(axis.position,axis.right,time);
        Street61(axis,time);
        Haze61(axis,time);
        haloMesh.Clear();haloMesh.SetVertices(corners);haloMesh.SetUVs(0,coords);haloMesh.SetColors(tones);haloMesh.SetTriangles(tris,0);
    }
}

public sealed partial class WetNight57 {
    GameObject road;
    Texture2D chips;
    Material spots;
    Mesh splashes,pavement;
    const int drops=100;
    readonly Vector3[] ripples=new Vector3[drops*16];
    readonly Color32[] foam=new Color32[drops*16];
    void MakeSurface(){
        road=new GameObject("Следы дождя");road.layer=4;
        chips=new Texture2D(384,384,TextureFormat.RGBA32,true);
        var roll=new System.Random(712);
        var flecks=new Color32[384*384];
        for(int i=0;i<flecks.Length;i++){
            int x=i%384,z=i/384;
            float n=(float)roll.NextDouble(),scrape=PerlinNoise(x*.081f+7,z*.1f);
            float line=Abs(PerlinNoise(x*.023f+11+scrape*.23f,z*.028f+56)-.5f);
            float grit=n*.64f+.33f*scrape;
            bool glint=grit>.75f;
            float fade=glint?.21f:grit<.23f?.34f:.026f;
            if(line<.01f&&scrape<.52f){glint=false;fade=.48f;}
            Color c=glint?new Color(.49f,.65f,.76f):new Color(.027f,.037f,.075f);
            c.a=fade;flecks[i]=c;
        }
        chips.SetPixels32(flecks);chips.Apply(true,true);chips.filterMode=FilterMode.Bilinear;
        spots=new Material(Shader.Find("Sprites/Default")){mainTexture=chips,renderQueue=2984};
        pavement=new Mesh{vertices=new[]{new Vector3(-12,.0163f,-12),new Vector3(12,.0163f,-12),new Vector3(-12,.0163f,12),new Vector3(12,.0163f,12)},
            uv=new[]{Vector2.zero,3*Vector2.right,3*Vector2.up,3*Vector2.one},
            colors=new[]{Color.white,Color.white,Color.white,Color.white},triangles=new[]{0,2,1,1,2,3}};
        road.AddComponent<MeshFilter>().sharedMesh=pavement;
        road.AddComponent<MeshRenderer>().sharedMaterial=spots;
        var ring=new GameObject("Круги");ring.transform.SetParent(road.transform,false);ring.layer=4;
        splashes=new Mesh();splashes.MarkDynamic();
        int[] order=new int[drops*48];
        for(int i=0;i<drops*8;i++){
            int a=i*2,b=i%8==7?a-14:a+2;
            order[i*6]=a;order[i*6+1]=a+1;order[i*6+2]=b;
            order[i*6+3]=b;order[i*6+4]=b+1;order[i*6+5]=a+1;
        }
        splashes.vertices=ripples;splashes.triangles=order;
        splashes.bounds=new Bounds(Vector3.zero,Vector3.one*48);
        ring.AddComponent<MeshFilter>().sharedMesh=splashes;
        ring.AddComponent<MeshRenderer>().sharedMaterial=flare;
        var white=new Vector2[ripples.Length];
        for(int i=0;i<white.Length;i++)white[i]=Vector2.one*.5f;
        splashes.uv=white;
    }
    void Raindrops(){
        Vector3 p=eye.transform.position+eye.transform.forward*5;
        road.SetActive(true);
        var zero=new Vector3(8*Round(p.x/8),0,8*Round(p.z/8));
        road.transform.position=zero;WetEdge62(zero);
        float time=Shader.GetGlobalFloat("_NightTime");
        for(int i=0;i<drops;i++){
            float phase=(time+i*.873f)*1.9f;
            float seed=Floor(phase)+i*13.47f;
            float u=Repeat(phase,1);
            Vector3 at=new Vector3(p.x+Repeat(seed*7.9f-p.x,13)-6.5f,.024f,p.z+Repeat(seed*12.33f-p.z,11)-5.5f)-zero;
            var col=new Color32(149,184,199,(byte)(OpenCut62(at.x+zero.x,at.z+zero.z)?0:121*(1-u)));
            for(int j=0;j<8;j++){
                float angle=j*PI*.25f;
                Vector3 dir=new Vector3(Cos(angle),0,Sin(angle));
                int k=i*16+j*2;
                ripples[k]=at+dir*(u*.133f);
                ripples[k+1]=ripples[k]+dir*.012f;
                foam[k]=foam[k+1]=col;
            }
        }
        splashes.vertices=ripples;splashes.colors32=foam;
    }
}

public sealed partial class WetNight57 {
    // Coloured light is painted into the road, fixed to the scene like the original light cards.
    void PaintStreet(){
        var rand=new System.Random(31703);
        float Next()=>(float)rand.NextDouble();
        streak=new Texture2D(96,192,TextureFormat.RGBA32,true){wrapMode=TextureWrapMode.Clamp,filterMode=FilterMode.Bilinear};
        var pixels=new Color32[96*192];
        for(int z=0;z<192;z++){
            float y=(z-95.5f)/96;
            float offset=(Next()-.5f)*.19f,band=Next();
            for(int x=0;x<96;x++){
                float u=(x-47.5f)/48+offset;
                float r=PerlinNoise(.083f*x,z*.56f)*.61f+Next()*.24f+band*.15f;
                float mark=Clamp01((r-.41f)*6);
                float shine=Exp(-5*u*u-2.25f*y*y)*(.045f+mark*mark*.89f);
                pixels[z*96+x]=new Color(1,1,1,shine*Clamp01(12*(1-Abs(y)))*Clamp01(11*(1-Abs(u))));
            }
        }
        streak.SetPixels32(pixels);streak.Apply(true,true);
        var points=new System.Collections.Generic.List<Vector3>();
        var tex=new System.Collections.Generic.List<Vector2>();
        var ink=new System.Collections.Generic.List<Color32>();
        var order=new System.Collections.Generic.List<int>();
        void Coat(float x,float z,float width,float depth,Color shade,bool across=false){
            var origin=new Vector3(x,.020f,z);
            var u=(across?Vector3.forward:Vector3.right)*width;
            var w=(across?Vector3.right:Vector3.forward)*depth;
            int k=points.Count;
            points.Add(origin-u-w);points.Add(origin-u+w);points.Add(origin+u+w);points.Add(origin+u-w);
            tex.Add(Vector2.zero);tex.Add(Vector2.up);tex.Add(Vector2.one);tex.Add(Vector2.right);
            for(int n=0;n<4;n++)ink.Add(shade);
            order.Add(k);order.Add(k+1);order.Add(k+2);order.Add(k+2);order.Add(k+3);order.Add(k);
        }
        Color aqua=new Color(.14f,.57f,1,.41f),soda=new Color(.98f,.38f,.085f,.33f);
        Coat(-2.87f,-2.36f,1.31f,8.3f,aqua);Coat(-2.27f,-2.8f,.42f,5.6f,aqua);
        Coat(2.43f,-2.09f,1.21f,7.5f,soda);Coat(2.72f,-1.7f,.32f,7.1f,soda);
        Coat(-.53f,6,1.66f,7,new Color(.3f,.62f,.58f,.32f));
        for(int i=0;i<15;i++){
            int side=i%2==1?-1:1;
            var c=Next()<.45f?soda:aqua;c.a*=.72f;
            Coat(side*(2.5f+Next()),9+i*3.1f,1.3f,3.8f+Next()*4,c);
            Coat(-67+i*8.6f,6.6f+side*(1.9f+Next()),1.17f,5f,c,true);
        }
        var card=new GameObject("Свет на асфальте");card.layer=4;
        paint=new Mesh{vertices=points.ToArray(),uv=tex.ToArray(),colors32=ink.ToArray(),triangles=order.ToArray()};
        palette=new Material(Shader.Find("Sprites/Default")){mainTexture=streak,renderQueue=2983};
        card.AddComponent<MeshFilter>().sharedMesh=paint;
        brush=card.AddComponent<MeshRenderer>();brush.sharedMaterial=palette;
        brush.shadowCastingMode=UnityEngine.Rendering.ShadowCastingMode.Off;
    }
}
