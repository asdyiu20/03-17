using UnityEngine;
using System.Collections.Generic;
using static UnityEngine.Mathf;

// Ten links, fifteen particles. The normal VAT stays shared. Only a falling
// instance gets a one-row pose texture, freed when the body is removed.
public sealed class Fall57: MonoBehaviour {
    const float step=1f/90;
    static readonly float[] radius={.142f,.145f,.154f,.106f,.106f,.087f,.087f,.075f,.075f,.108f,.108f,.079f,.079f,.058f,.058f};
    static readonly float[] inv={.41f,.4f,.7f,.76f,.76f,.97f,.97f,1.3f,1.3f,.7f,.7f,1,1,1.45f,1.45f};
    static readonly int[] ends={0,1,1,2,3,5,4,6,5,7,6,8,9,11,10,12,11,13,12,14,0,3,0,4,3,4,9,10,9,1,10,1,0,9,0,10,3,9,4,10,3,10,4,9,1,3,1,4,9,2,10,2};
    readonly Vector3[] bind=new Vector3[15],p=new Vector3[15],prev=new Vector3[15];
    readonly Matrix4x4[] links=new Matrix4x4[10];
    readonly List<Bounds> walls=new List<Bounds>();
    struct Rod {public int a,b;public float min,max;}
    readonly List<Rod> rods=new List<Rod>();
    Texture2D track;
    Renderer draw;
    Vector4[] weights;
    Vector3[] from;
    Color[] pixels;
    float size,age,rest;
    bool player,faceDown;
    readonly Transform[] shadows=new Transform[3];
    System.Action<Vector3> impact;
    void Tie(int a,int b,float min=1,float max=1){
        float len=(p[a]-p[b]).magnitude;
        rods.Add(new Rod{a=a,b=b,min=len*min,max=len*max});
    }
    static Vector3 XYZ(Color c)=>new Vector3(c.r,c.g,c.b);
    public void StartFall(Archive52 arc,int id,Vector3 velocity,System.Action<Vector3> contact=null,float hitHeight=1.12f,Transform stamp=null){
        if(stamp)for(int j=0;j<3;j++){
            shadows[j]=Instantiate(stamp,transform,false);
            shadows[j].GetComponent<MeshRenderer>().enabled=true;
            shadows[j].gameObject.SetActive(true);
        }
        impact=contact;
        faceDown=Vector3.Dot(velocity.normalized,transform.forward)>.1f;
        player=id<3;
        draw=GetComponent<MeshRenderer>();var block=new MaterialPropertyBlock();draw.GetPropertyBlock(block);
        var pose=block.GetVector("_Pose");
        var data=(Texture2D)arc.cast[id].mat.GetTexture("_Frames");
        int width=data.width;
        from=new Vector3[width];pixels=new Color[width];weights=arc.cast[id].weights??new Vector4[width];
        for(int i=0;i<width;i++){
            from[i]=Vector3.Lerp(XYZ(data.GetPixel(i,(int)pose.x)),XYZ(data.GetPixel(i,(int)pose.y)),pose.z);
            if(player){
                Vector3 a=XYZ(data.GetPixel(i,0));
                float arm=InverseLerp(.125f,.19f,Abs(a.x))*InverseLerp(.62f,.80f,a.y)*(1-InverseLerp(1.25f,1.43f,a.y));
                if(a.z<-.105f&&a.y>.78f)arm=0;
                weights[i]=new Vector4(a.x,a.y,a.z,arm);
            }
        }
        track=new Texture2D(width,1,TextureFormat.RGBAFloat,false,true){filterMode=FilterMode.Point};
        block.SetTexture("_Frames",track);block.SetVector("_Pose",Vector4.zero);block.SetColor("_Tint",Color.white*.87f);
        draw.SetPropertyBlock(block);
        draw.localBounds=new Bounds(Vector3.zero,Vector3.one*10);
        float y=player?.836f:.903f,neck=player?1.35f:1.46f,elbow=id==1?.157f:.205f;
        bind[0]=Vector3.up*y;bind[1]=Vector3.up*neck;bind[2]=new Vector3(0,neck+.205f,.03f);
        for(int s=0;s<2;s++){
            int side=2*s-1;
            bind[3+s]=new Vector3(side*.105f,y,0);
            bind[5+s]=player?new Vector3(side*.119f,.454f,.037f):new Vector3(side*.105f,.483f,.025f);
            bind[7+s]=player?new Vector3(side*.135f,.083f,-.006f):new Vector3(side*.105f,.108f,0);
            bind[9+s]=player?new Vector3(side*.165f,1.305f,0):new Vector3(side*.226f,1.355f,0);
            bind[11+s]=player?new Vector3(side*elbow,1.022f,.008f):new Vector3(side*.226f,1.057f,0);
            bind[13+s]=player?new Vector3(side*(elbow+.008f),.765f,.064f):new Vector3(side*.226f,.81f,.032f);
        }
        size=transform.lossyScale.x;
        for(int i=0;i<15;i++){
            p[i]=transform.TransformPoint(bind[i]);
            float h=bind[i].y;
            var speed=velocity.normalized*(.26f+.89f*h+Max(0,1-Abs(hitHeight-h)*3.1f)*.86f);
            if(h>.5f)speed+=Vector3.up*.2f;
            if(i>=11)speed+=transform.right*(i%2==0?1.34f:-1.08f)+velocity.normalized*(i%2==0?.48f:-.76f);
            if(i==5||i==6)speed+=transform.forward*.85f;
            if(i==7||i==8)speed-=velocity.normalized*.75f;
            prev[i]=p[i]-speed*step;
        }
        for(int j=0;j<ends.Length;j+=2)Tie(ends[j],ends[j+1]);
        Tie(0,2,.924f,1);
        for(int s=0;s<2;s++){
            Tie(3+s,7+s,.8f,1.004f);Tie(9+s,13+s,.35f,1.005f);
            Tie(1,5+s,.74f,1.015f);Tie(1,7+s,.69f,1.015f);
            Tie(0,11+s,.56f,1.89f);Tie(2,11+s,.58f,1.37f);
        }
        Tie(5,6,.72f,2.88f);Tie(7,8,.54f,3.54f);Tie(11,12,.64f,2.14f);
        foreach(var b in arc.outlines)if(b.SqrDistance(transform.position)<21)walls.Add(b);
        Skin();
    }
    void Solve(){
        for(int i=0;i<15;i++){
            var old=p[i];p[i]+=(old-prev[i])*.994f-Vector3.up*(13.8f*step*step);prev[i]=old;
        }
        for(int j=0;j<5;j++){
            var right=(p[4]-p[3]).normalized;var front=Vector3.Cross(right,p[1]-p[0]).normalized;
            for(int s=0;s<2;s++){
                var bend=p[5+s]-(p[3+s]+p[7+s])*.5f;
                float k=Vector3.Dot(bend,right);
                var push=right*(k-Clamp(k,-.042f*size,.042f*size))+front*Min(0,Vector3.Dot(bend,front)+.018f*size);
                p[5+s]-=push*.43f;p[7+s]+=push*.64f;
                // Keep each ankle on its own side in the rotating pelvis frame.
                var outwards=right*(2*s-1);
                float reach=Vector3.Dot(p[7+s]-p[3+s],outwards);
                if(reach<-.028f*size)p[7+s]+=outwards*((-.028f*size-reach)*.65f);
            }
            foreach(var r in rods){
                var d=p[r.b]-p[r.a];float len=d.magnitude;
                if(len<.00001f)continue;
                var fix=d*((len-Clamp(len,r.min,r.max))/(len*(inv[r.a]+inv[r.b])));
                p[r.a]+=fix*inv[r.a];p[r.b]-=fix*inv[r.b];
            }
            for(int i=0;i<15;i++){
                float r=(radius[i]+(i<2?.016f:0))*size;
                if(faceDown&&(i==7||i==8))r+=.087f*size*SmoothStep(0,1,InverseLerp(.22f,.6f,age));
                float ground=r+.024f;
                foreach(var wall in walls){
                    var a=wall.min;var b=wall.max;var v=p[i];
                    if(v.y>b.y+r||v.y<a.y-r||v.x<a.x-r||v.x>b.x+r||v.z<a.z-r||v.z>b.z+r)continue;
                    if(prev[i].y>=b.y-.026f){ground=Max(ground,b.y+r);continue;}
                    var offset=v-wall.center;
                    float x=wall.extents.x+r-Abs(offset.x),z=wall.extents.z+r-Abs(offset.z);
                    // Do not turn a penetration correction into a launch impulse.
                    if(x<z){p[i].x+=x*Sign(offset.x);prev[i].x=p[i].x;}
                    else{p[i].z+=z*Sign(offset.z);prev[i].z=p[i].z;}
                }
                if(p[i].y<ground){
                    p[i].y=ground;prev[i]=Vector3.Lerp(p[i],prev[i],.62f);prev[i].y=ground;
                    if(i==1&&impact!=null){impact(p[i]);impact=null;}
                }
            }
        }
    }
    void Shadow(int index,Vector3 at,float radius){
        var patch=shadows[index];
        if(!patch)return;
        float y=Physics.Raycast(at+Vector3.up*.04f,Vector3.down,out var hit,1.35f,1)?hit.point.y:0;
        float opacity=1-SmoothStep(0,1,InverseLerp(.17f,1.22f,at.y-y));
        patch.position=new Vector3(at.x,y+.049f+.002f*index,at.z);
        patch.rotation=Quaternion.identity;
        patch.localScale=new Vector3(1,1,1.44f)*(opacity*radius/.38f);
    }
    void Skin(){
        Shadow(0,Vector3.Lerp(p[0],p[1],.46f),.44f);
        Shadow(1,(p[5]+p[6])*.5f,.38f);
        Shadow(2,p[2],.26f);
        var up=(p[1]-p[0]).normalized;
        var front=Vector3.Cross(p[10]-p[9],up);
        var torso=front.sqrMagnitude>.00001f?Quaternion.LookRotation(front,up):transform.rotation;
        var local=transform.worldToLocalMatrix;
        for(int j=0;j<10;j++){
            int a=ends[j*2],b=ends[j*2+1];
            var q=Quaternion.FromToRotation(torso*(bind[b]-bind[a]),p[b]-p[a])*torso;
            links[j]=local*Matrix4x4.TRS(p[a]-q*(bind[a]*size),q,Vector3.one*size);
        }
        float blend=SmoothStep(0,1,Clamp01(age/.195f));
        for(int j=0;j<weights.Length;j++){
            Vector3 a=weights[j],outcome;
            if(player){
                int s=a.x>0?1:0;
                var arm=Vector3.Lerp(links[8+s].MultiplyPoint3x4(a),links[6+s].MultiplyPoint3x4(a),InverseLerp(.94f,1.12f,a.y));
                var leg=Vector3.Lerp(links[4+s].MultiplyPoint3x4(a),links[2+s].MultiplyPoint3x4(a),InverseLerp(.365f,.552f,a.y));
                var body=Vector3.Lerp(leg,links[0].MultiplyPoint3x4(a),Max(InverseLerp(.656f,.886f,a.y),InverseLerp(.105f,.175f,-a.z)*InverseLerp(.67f,.92f,a.y)));
                outcome=Vector3.Lerp(Vector3.Lerp(body,links[1].MultiplyPoint3x4(a),InverseLerp(1.34f,1.49f,a.y)),arm,weights[j].w);
            }else outcome=links[(int)weights[j].w].MultiplyPoint3x4(a);
            var point=Vector3.Lerp(from[j],outcome,blend);
            pixels[j]=new Color(point.x,point.y,point.z,1);
        }
        track.SetPixels(pixels);track.Apply(false,false);
    }
    public void Tick(float dt){
        if(age>=2.55f||!track)return;
        rest+=Min(.075f,dt);
        if(rest<step)return;
        while(rest>=step){rest-=step;age+=step;Solve();}
        Skin();
    }
    public bool Settled=>age>1.5f&&p[1].y<.85f&&!float.IsNaN(p[2].x);
    public void ResetBody(){
        if(draw){draw.SetPropertyBlock(null);draw.ResetLocalBounds();}
        Destroy(this);
    }
    void OnDestroy(){
        foreach(var patch in shadows)if(patch)Destroy(patch.gameObject);
        if(track)Destroy(track);
    }
}
