using UnityEngine;
using static UnityEngine.Mathf;

// District coordinates in Unity metres. Only the two hospital roads join
// the east bank. The depot is reached through the ticket gate.
public partial class Night52 {
    Vector3 safe62;
    bool valid62;
    static bool OnMap62(Vector3 p,bool station){
        if(!(p.y>=-.28f&&p.y<=8))return false;
        if(station)return Abs(p.x-80)<=8.15f&&Abs(p.z)<=13.8f;
        return (p.x>=-85.6f&&p.x<=46&&p.z>=-33.5f&&p.z<=54.5f)
            ||(Abs(p.x)<=21&&p.z>=54&&p.z<=61.55f)
            ||(p.x>=45&&p.x<=90&&p.z>=16.8f&&p.z<=85);
    }

    void BuildPassages62(){
        var ground=new GameObject("District / footprint").transform;
        void Box(float x0,float x1,float z0,float z1,float low=-1,float high=0,bool guard=false){
            var obj=new GameObject(guard?"Foot guard":"Ground");
            obj.transform.SetParent(ground,false);
            // The controller sees these stops; projectiles, sight and the
            // camera use the original height of the visible barrier on layer 0.
            if(guard)obj.layer=2;
            var box=obj.AddComponent<BoxCollider>();
            box.center=new Vector3((x0+x1)*.5f,(low+high)*.5f,(z0+z1)*.5f);
            box.size=new Vector3(x1-x0,high-low,z1-z0);
        }
        void Stop(float x0,float x1,float z0,float z1)=>Box(x0,x1,z0,z1,-1,9,true);
        // ruins28.gd. The central plank and the two transverse walks above
        // the cut have real tops. No continuous hidden plane over the void.
        Box(-85.6f,46,-33.5f,30);
        Box(-85.6f,46,37,54.5f);
        Box(-85.6f,-2.62f,30,37);Box(2.62f,46,30,37);
        Box(-.685f,.685f,30,37,-.12f,.075f);
        foreach(int sign in new[]{-1,1}){
            float a=sign<0?-2.62f:.685f,b=sign<0?-.685f:2.62f;
            Box(a,b,31.31f,32.73f,-.1f,.069f);
            Stop(a,b,30.03f,31.3f);Stop(a,b,32.74f,36.97f);
        }
        Box(-21,21,54.5f,61.55f);
        Box(46,90,16.8f,85);
        Box(71.85f,88.15f,-13.8f,13.8f);
        Stop(-86.1f,-85.6f,-34,55);Stop(-86,46.5f,-34,-33.5f);
        Stop(46,46.5f,-34,16.8f);Stop(46,90.5f,16.3f,16.8f);
        Stop(90,90.5f,16.3f,85.5f);Stop(45,90.5f,85,85.5f);
        Stop(44.5f,45,54.5f,85.5f);
        Stop(-86,-21,54.5f,55);Stop(21,45,54.5f,55);
        Stop(-21.5f,-21,54.5f,62);Stop(21,21.5f,54.5f,62);Stop(-21,21,61.55f,62);
        // Keep the canal closed at its railings even during a high vault.
        Stop(61.94f,68.06f,17,21);Stop(61.94f,68.06f,25,32);
        Stop(61.94f,68.06f,36.95f,40.5f);Stop(61.94f,68.06f,45.5f,55);
    }

    bool ClearBody62(Vector3 at){
        // Exclude the supporting floor and our own layer. Keep a little skin
        // inside the controller radius so brushing a wall remains a legal pose.
        return !Physics.CheckCapsule(at+Vector3.up*.29f,at+Vector3.up*1.41f,.194f,1,QueryTriggerInteraction.Ignore);
    }
    void KeepInside62(Vector3 previous){
        if(OnMap62(pos,depot)){
            if(!body.isGrounded)return;
            if(ClearBody62(pos)){
                safe62=pos;valid62=true;return;
            }
            // A corner can briefly touch the skin of the capsule. Only
            // recover a deep penetration, to avoid snapping on stairs.
            if(!valid62||!Physics.CheckCapsule(pos+Vector3.up*.39f,pos+Vector3.up*1.24f,.105f,1,QueryTriggerInteraction.Ignore))return;
        }
        var back=valid62&&OnMap62(safe62,depot)?safe62:OnMap62(previous,depot)?previous:
            depot?new Vector3(80,0,-9.3f):new Vector3(0,0,-4);
        body.enabled=false;
        rig.position=back+Vector3.up*.025f;
        body.enabled=true;
        travelVelocity=Vector3.zero;vertical=-1;fallTime=jumpQueue=edgeGrace=launchSpeed61=0;
        jumpOrigin=pos.y;
    }

    Vector3 CameraStop62(Vector3 pivot,Vector3 desired){
        var delta=desired-pivot;
        float len=delta.magnitude;
        if(len<.001f)return pivot;
        var axis=delta/len;
        const float radius=.175f;
        if(Physics.SphereCast(pivot,radius,axis,out var hit,len,1,QueryTriggerInteraction.Ignore))
            len=Max(0,hit.distance-.035f);
        // An oriented view can cut across an inside corner of the district.
        // Test the whole boom, including the lateral shoulder offset.
        for(int i=1;i<=16;i++){
            float d=len*i/16f;
            var p=pivot+axis*d;
            if(p.y<.24f||!OnMap62(p,depot)){
                len=len*(i-1)/16f;break;
            }
        }
        var ray=new Ray(pivot,axis);
        arc.ClipProps62(ray,ref len);
        // Cast misses when its origin is already in the collider. Pull back
        // to the first free near plane instead of revealing the room behind it.
        while(len>.04f&&Physics.CheckSphere(pivot+axis*len,.107f,1,QueryTriggerInteraction.Ignore))
            len=Max(0,len-.12f);
        return pivot+axis*len;
    }
}

public sealed partial class Archive52 {
    readonly System.Collections.Generic.Dictionary<Vector2Int,System.Collections.Generic.List<Bounds>> props62=
        new System.Collections.Generic.Dictionary<Vector2Int,System.Collections.Generic.List<Bounds>>();
    static Vector2Int Cell62(Vector3 point)=>new Vector2Int(FloorToInt(point.x/6),FloorToInt(point.z/6));
    void KeepProp62(Vector3 p,Vector3 x,Vector3 y,Vector3 z){
        Vector3 size=new Vector3(Abs(x.x)+Abs(y.x)+Abs(z.x),Abs(x.y)+Abs(y.y)+Abs(z.y),Abs(x.z)+Abs(y.z)+Abs(z.z));
        if(p.y-size.y*.5f>7.5f||p.y+size.y*.5f<.41f)return;
        float w=Abs(p.x);
        bool interior=w>=6.33f&&w<=15.65f&&(Abs(p.z+13)<4.7f||Abs(p.z+4)<4.7f||Abs(p.z-14)<4.7f||Abs(p.z-23)<4.7f||Abs(p.z-41)<4.7f);
        bool banner=Abs(p.z+18.42f)<.26f&&w<10&&size.y>1.5f;
        bool awning=p.y>2.42f&&size.x*size.z>1.2f&&size.y>.065f;
        if(!banner&&!awning&&!(interior&&size.y>.08f&&Max(size.x,size.z)>.18f))return;
        if(size.x>40||size.z>40)return;
        var box=new Bounds(p,size+Vector3.one*.27f);
        var lo=Cell62(box.min);var hi=Cell62(box.max);
        for(int a=lo.x;a<=hi.x;a++)for(int b=lo.y;b<=hi.y;b++){
            var key=new Vector2Int(a,b);
            if(!props62.TryGetValue(key,out var list))props62[key]=list=new System.Collections.Generic.List<Bounds>();
            list.Add(box);
        }
    }
    public void ClipProps62(Ray ray,ref float len){
        var end=ray.GetPoint(len);
        var lo=Cell62(Vector3.Min(end,ray.origin));var hi=Cell62(Vector3.Max(end,ray.origin));
        for(int a=lo.x;a<=hi.x;a++)for(int b=lo.y;b<=hi.y;b++){
            if(!props62.TryGetValue(new Vector2Int(a,b),out var list))continue;
            foreach(var box in list){
                if(!box.Contains(ray.origin)&&box.IntersectRay(ray,out float d)&&d>=0&&d<len)len=Max(0,d-.02f);
            }
        }
    }
}
