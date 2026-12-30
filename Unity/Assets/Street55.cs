using UnityEngine;
using System.Collections.Generic;
using static UnityEngine.Mathf;

// Street props are baked into the district at load. Each sector uses one
// existing city material, with no individual renderers or blocking colliders.
internal sealed class Street55 {
    public static readonly Vector3[] Pages={new Vector3(-1,0,1),new Vector3(-2.37f,0,21),new Vector3(-36.8f,0,24.5f),new Vector3(44,0,24.5f)};
    readonly List<Vector3> v=new List<Vector3>();
    readonly List<int> tri=new List<int>();
    readonly List<Color32> col=new List<Color32>();
    readonly System.Random dice=new System.Random(550317);
    readonly List<Vector3> placed=new List<Vector3>();
    readonly Archive52 arc;
    readonly Transform root;
    Vector3 at;Quaternion rot;
    int batches;
    static readonly Color Ink=Rgb(0x161922),Nickel=Rgb(0x898983),Tape=Rgb(0xb4986d),Rice=Rgb(0xb8b7aa),Red=Rgb(0xcc4831);
    static Color Rgb(int n)=>new Color((n>>16)/255f,((n>>8)&255)/255f,(n&255)/255f);
    float R(float lo,float hi)=>lo+(hi-lo)*(float)dice.NextDouble();
    static Vector3 P(float x,float y,float z)=>new Vector3(x,y,z);
    Street55(Archive52 archive){
        arc=archive;root=new GameObject("Последние пассажиры").transform;root.SetParent(arc.city.transform,false);
    }
    void Face(Vector3 a,Vector3 b,Vector3 c,Vector3 d,Color paint){
        int i=v.Count;
        v.Add(at+rot*a);v.Add(at+rot*b);v.Add(at+rot*c);v.Add(at+rot*d);
        col.Add(paint*.84f);col.Add(paint*.91f);col.Add(paint);col.Add(paint*.95f);
        tri.Add(i);tri.Add(i+1);tri.Add(i+2);tri.Add(i);tri.Add(i+2);tri.Add(i+3);
    }
    void Box(float x,float y,float z,float w,float h,float depth,Color paint,float tilt=0){
        Vector3 u=Quaternion.Euler(0,0,tilt)*Vector3.right*w*.5f;
        Vector3 b=Quaternion.Euler(0,0,tilt)*Vector3.up*h*.5f;
        Vector3 f=Vector3.forward*depth*.5f,c=P(x,y,z);
        Face(c-u-b-f,c+u-b-f,c+u+b-f,c-u+b-f,paint);
        Face(c-u-b+f,c+u-b+f,c+u+b+f,c-u+b+f,paint*.83f);
        Face(c-u-b-f,c-u-b+f,c-u+b+f,c-u+b-f,paint*.74f);
        Face(c+u-b-f,c+u-b+f,c+u+b+f,c+u+b-f,paint*.63f);
        Face(c-u+b-f,c+u+b-f,c+u+b+f,c-u+b+f,paint*1.14f);
    }
    void Sheet(float x,float y,float z,float w,float depth,Color c,float angle=0){
        var q=Quaternion.Euler(0,angle,0);var m=P(x,y,z);
        var u=q*Vector3.right*w*.5f;var f=q*Vector3.forward*depth*.5f;
        Face(m-u-f,m+u-f,m+u+f,m-u+f,c);
    }
    void Shadow(float x,float z,float w,float d){
        Sheet(x,.002f,z,w,d,Ink*.53f);
        Sheet(x+.02f,.003f,z,w*.7f,d*1.13f,Ink*.57f,5);
    }
    void Luggage(Color leather,bool ribbon){
        Shadow(0,0,.59f,.36f);
        Box(0,.333f,0,.414f,.555f,.267f,leather);
        Box(0,.333f,0,.449f,.495f,.245f,leather*.88f);
        Box(0,.338f,0,.458f,.526f,.024f,Ink);
        for(int i=-1;i<=1;i+=2){
            float x=i*.164f;
            Box(x,.039f,0,.058f,.078f,.139f,Ink);
            Box(x,.335f,0,.04f,.565f,.277f,Ink*1.38f);
            Box(x,.485f,-.141f,.049f,.047f,.013f,Nickel);
            Box(x,.485f,-.15f,.023f,.019f,.011f,Ink);
            Box(i*.071f,.724f,.084f,.018f,.253f,.018f,Nickel);
            for(int j=0;j<2;j++)Box(i*.198f,.085f+.494f*j,0,.05f,.046f,.258f,Nickel*.74f);
        }
        Box(0,.851f,.084f,.19f,.032f,.037f,Ink);
        Box(0,.623f,0,.15f,.023f,.045f,Ink);
        Box(-.027f,.372f,-.136f,.133f,.077f,.007f,Rice,-11);
        Box(-.027f,.382f,-.142f,.10f,.018f,.005f,Red,-11);
        if(ribbon){
            Box(.082f,.81f,.059f,.053f,.036f,.029f,Red,18);
            Box(.119f,.748f,.057f,.032f,.15f,.01f,Red,24);
            Box(.083f,.735f,.041f,.022f,.147f,.014f,Red,-7);
        }
    }
    void Parcel(float x,float z,float h){
        Shadow(x,z,.56f,.44f);
        Color kraft=Rgb(0x917455)*R(.69f,1.08f);
        Box(x,h*.5f,z,.47f,h,.367f,kraft);
        Box(x,h*.5f,z,.056f,h+.006f,.373f,Tape);
        Box(x-.116f,h*.63f,z-.186f,.122f,.073f,.005f,Rice);
        Box(x-.116f,h*.66f,z-.19f,.089f,.021f,.005f,Ink);
    }
    void Refuse(float x,float z,float h){
        Shadow(x,z,h*.78f,h*.83f);
        var tone=Rgb(dice.Next(4)==0?0x878887:0x343b46);
        Vector3[] last=new Vector3[8];
        float skew=R(-.12f,.12f);
        for(int k=0;k<5;k++){
            float radius=k==0?.28f:k==1?.395f:k==2?.295f:k==3?.058f:.135f;
            var ring=new Vector3[8];
            for(int i=0;i<8;i++){
                float a=i*PI/4+k*.22f;
                ring[i]=P(x+h*(Cos(a)*radius*R(.87f,1.15f)+k*.25f*skew),h*k*.25f,z+h*Sin(a)*radius);
            }
            if(k>0)for(int i=0;i<8;i++){
                int j=(i+1)%8;
                Face(last[i],last[j],ring[j],ring[i],tone*(.43f+.2f*k)*R(.7f,1.2f));
            }
            last=ring;
        }
    }
    void Parasol(){
        Shadow(0,0,.62f,.47f);var blue=Rgb(dice.Next(2)==0?0x425878:0x883b3c);
        Vector3 Point(float a,float r)=>P(Cos(a)*r,.387f-.61f*r-.22f*r*r,Sin(a)*r);
        for(int i=0;i<8;i++){
            float a=PI*i/4,b=a+PI/4;
            Color c=blue*R(.67f,1.16f);
            Face(Point(a,0),Point(a,.316f),Point(b,.316f),Point(b,0),c);
            Face(Point(a,.316f),Point(a,.51f),Point(b,.51f),Point(b,.316f),c*.79f);
            Face(Point(a,.02f),Point(a,.51f),Point(a+.014f,.51f),Point(a+.016f,.02f),Nickel);
        }
        Box(0,.408f,0,.023f,.055f,.023f,Ink);
    }
    void Spill(int n){
        for(int i=0;i<n;i++){
            float x=R(-1.25f,1.25f),z=R(-.95f,.95f),y=.006f+i*.0006f;
            if(i%5==1){
                Box(x,.04f,z,.139f,.065f,.071f,i%2==0?Red:Nickel);
                Box(x+.05f,.04f,z,.021f,.067f,.073f,Rice);
            }else{
                float w=R(.075f,.232f),a=R(-72,72);
                Sheet(x,y,z,w,.73f*w,Rice*R(.41f,1.01f),a);
                Sheet(x,y+.0004f,z,w*.65f,w*.16f,i%2==0?Red*.75f:Ink,a);
            }
        }
    }
    bool Open(Vector3 p){
        if(p.x>67&&p.z<17)return false;
        foreach(var b in arc.outlines)if(b.SqrDistance(p+Vector3.up*.48f)<.89f)return false;
        foreach(var sites in arc.stops)foreach(var s in sites)if((p-s).sqrMagnitude<5)return false;
        foreach(var q in Pages)if((p-q).sqrMagnitude<4)return false;
        foreach(var q in placed)if((p-q).sqrMagnitude<12)return false;
        return true;
    }
    void Begin(Vector3 origin,float angle){
        placed.Add(origin);at=origin+Vector3.up*.058f;rot=Quaternion.Euler(0,angle,0);
    }
    void Flush(){
        if(v.Count==0)return;
        var mesh=new Mesh{name="Кисараги / "+batches};
        mesh.SetVertices(v);mesh.SetColors(col);mesh.SetTriangles(tri,0);
        mesh.UploadMeshData(true);
        var block=new GameObject(mesh.name);
        block.transform.SetParent(root,false);
        block.AddComponent<MeshFilter>().sharedMesh=mesh;
        block.AddComponent<MeshRenderer>().sharedMaterial=arc.paint;
        v.Clear();tri.Clear();col.Clear();batches++;
    }
    // A few loose receipts turn in the draught. The rest are fixed to the wet road.
    readonly List<Transform> paper=new List<Transform>();
    readonly List<Vector3> gutter=new List<Vector3>();
    void Drafts(){
        var mesh=new Mesh{vertices=new[]{P(-.082f,0,-.061f),P(.082f,.018f,-.061f),P(-.082f,.025f,.061f),P(.082f,0,.061f)},
            triangles=new[]{0,1,2,2,1,3},colors=new[]{Rice*.55f,Rice*.8f,Rice*.68f,Rice*.46f}};
        for(int i=0;i<placed.Count;i+=3){
            var leaf=new GameObject("Квитанция");
            leaf.transform.SetParent(root,false);
            leaf.AddComponent<MeshFilter>().sharedMesh=mesh;
            leaf.AddComponent<MeshRenderer>().sharedMaterial=arc.paint;
            paper.Add(leaf.transform);gutter.Add(placed[i]);
        }
    }
    public void Wind(float time){
        for(int i=0;i<paper.Count;i++){
            float phase=(time+i*4.77f)*(.58f+.09f*(i%4));
            float gust=Max(0,Sin(phase));
            float lift=gust*gust*gust;
            var t=paper[i];
            t.localPosition=gutter[i]+P(.98f*Cos(phase),.083f+lift*(.28f+.14f*Sin(5*phase)),.76f+.27f*Sin(phase));
            t.localRotation=Quaternion.Euler(lift*Sin(phase*6)*85,phase*80,lift*55);
        }
    }
    public static Street55 Build(Archive52 a){
        var street=new Street55(a);street.Dress();street.Drafts();return street;
    }
    void Dress(){
        Begin(P(-2.38f,0,-.76f),-29);Luggage(Rgb(0x9a5634),true);Parcel(-.58f,.26f,.32f);Spill(9);
        Begin(P(2.98f,0,1.18f),20);Parasol();Spill(5);
        Begin(P(-3.1f,0,5.25f),-6);Refuse(0,0,.56f);Refuse(-.27f,.32f,.45f);Spill(4);
        Begin(P(3.88f,0,-2.16f),28);Refuse(0,0,.68f);Refuse(.37f,-.26f,.56f);Parcel(-.63f,0,.48f);
        Flush();
        for(int i=1;i<Pages.Length;i++){
            Begin(Pages[i]+P(i==2?-.49f:.55f,0,.11f),12*i);
            Luggage(Rgb(0x894627),i!=3);Spill(6);
            if(i==2)Parcel(-.52f,.25f,.31f);
            Flush();
        }
        for(int ix=-4;ix<=4;ix++)for(int iz=-2;iz<=4;iz++){
            for(int k=0;k<4;k++){
                float x=ix*18+R(-6,6),z=iz*18+R(-6,6);
                if(Abs(x)>82||z< -30||z>81||Abs(x)<2.9f||Abs(z-23)<1.9f)continue;
                var origin=P(x,0,z);
                if(!Open(origin))continue;
                // Bias clusters towards kerbs and walls, with open sight lines between them.
                bool edge=false;
                foreach(var b in arc.outlines)if(b.SqrDistance(origin+Vector3.up*.65f)<10){edge=true;break;}
                if(!edge&&dice.Next(4)!=0)continue;
                Begin(origin,R(-180,180));
                switch(dice.Next(7)){
                    case 0:Luggage(Rgb(0x405655),false);break;
                    case 1:Parasol();break;
                    case 2:case 3:Refuse(0,0,R(.48f,.79f));Refuse(.38f,.04f,R(.32f,.53f));break;
                    case 4:Parcel(0,0,.41f);Parcel(.52f,.19f,.29f);break;
                    case 5:Parcel(0,0,.35f);Refuse(-.43f,.12f,.5f);break;
                }
                Spill(dice.Next(3,10));
            }
            Flush();
        }
        Debug.Log("Luggage / "+placed.Count+" clusters in "+batches+" static blocks");
    }
}
