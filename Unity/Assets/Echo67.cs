using UnityEngine;
using static UnityEngine.Mathf;

// echo50.gd. Each row captures the finished pose, including blended locomotion,
// wind and reload. Only upload to the GPU once, when the tape starts.
public partial class Night52 {
    const int Rows67=64;
    struct Frame67 {
        public float time;
        public Vector3 point;
        public Quaternion turn;
        public int prop;
        public Vector3 grip;
        public Quaternion angle;
    }
    readonly Frame67[] history67=new Frame67[Rows67];
    static readonly Color[] tones67={new Color(1,.52f,.39f),new Color(.5f,.93f,.81f),new Color(.61f,.75f,1)};
    static readonly float[] range67={3.7f,4,5.6f},damage67={72,28,16},stop67={.7f,1,3.5f},delay67={17,20,14};
    Texture2D reel67;
    int first67,count67,track67;
    float time67,burst67;
    Vector3 origin67;
    MeshRenderer image67;
    GameObject carried67;
    int item67;

    void ResetReel67(){
        first67=count67=0;sample=time67=burst67=echoLife=0;
        if(echo){echo.SetActive(false);Destroy(echo);echo=null;}
        image67=null;anchor=null;
    }
    void Capture67(){
        var layer=layers64[hero];
        if(layer==null)return;
        var points=layer.points;
        if(!reel67||reel67.width!=points.Length){
            if(reel67)Destroy(reel67);
            reel67=new Texture2D(points.Length,Rows67,TextureFormat.RGBAFloat,false,true){
                name="Last three seconds",filterMode=FilterMode.Point,wrapMode=TextureWrapMode.Clamp
            };
            first67=count67=0;
        }
        // Never interpolate across a warp or a reset of the character controller.
        if(count67>0&&(history67[(first67+count67-1)%Rows67].point-avatar.transform.position).sqrMagnitude>9)
            first67=count67=0;
        while(count67>0&&(count67==Rows67||time67-history67[first67].time>3.001f)){
            first67=(first67+1)%Rows67;count67--;
        }
        int slot=(first67+count67++)%Rows67;
        var frame=new Frame67{point=avatar.transform.position,turn=avatar.transform.rotation,time=time67};
        if(hero!=1&&weapon&&weapon.activeSelf){
            frame.prop=hero==2?3:shortGun?2:1;
            frame.grip=weapon.transform.localPosition;frame.angle=weapon.transform.localRotation;
        }
        history67[slot]=frame;
        reel67.SetPixels(0,slot,points.Length,1,points);
    }
    void StartReel67(){
        Capture67();
        track67=tape;
        echo=arc.cast[hero].Spawn("Эхо");
        image67=echo.GetComponent<MeshRenderer>();
        carried67=null;item67=0;
        echo.transform.SetPositionAndRotation(anchor??pos,rig.rotation);
        echo.transform.localScale=avatar.transform.lossyScale;
        BuildTrace67();
        if(count67>0)reel67.Apply(false,false);
        Replay67(0);Sound("fork");
    }
    void Replay67(float elapsed){
        if(count67==0)return;
        float t=history67[first67].time+elapsed;
        int a=first67,remaining=count67;
        while(remaining>1&&history67[(a+1)%Rows67].time<=t){a=(a+1)%Rows67;remaining--;}
        int b=remaining>1?(a+1)%Rows67:a;
        var x=history67[a];var y=history67[b];
        float f=InverseLerp(x.time,y.time,t);
        echo.transform.SetPositionAndRotation(anchor??Vector3.Lerp(x.point,y.point,f),Quaternion.Slerp(x.turn,y.turn,f));
        var block=Current(image67);
        block.SetTexture("_Frames",reel67);
        block.SetVector("_Pose",new Vector4(a,b,f,0));
        block.SetColor("_Tint",tones67[track67]*(hero==1?1.32f:1.75f));
        image67.SetPropertyBlock(block);
        Trail67(a,elapsed);
        if(item67!=x.prop){
            if(carried67){carried67.SetActive(false);Destroy(carried67);carried67=null;}
            item67=x.prop;
            if(item67!=0){
                carried67=Prop(item67);
                carried67.transform.SetParent(echo.transform,false);
                foreach(var part in carried67.GetComponentsInChildren<MeshRenderer>()){
                    var paint=Current(part);
                    paint.SetColor("_Tint",tones67[track67]*1.8f);
                    part.SetPropertyBlock(paint);
                }
            }
        }
        if(carried67){
            float g=x.prop==y.prop?f:0;
            carried67.transform.localPosition=Vector3.Lerp(x.grip,y.grip,g);
            carried67.transform.localRotation=g==0?x.angle:Quaternion.Slerp(x.angle,y.angle,g);
        }
    }
    void TickReel67(float dt){
        burst67=Max(0,burst67-dt);
        echoWait=Max(0,echoWait-dt);
        if(echoLife>0){
            if(stasis>0&&anchor!=null)return;
            echoIndex+=dt;echoLife=Max(0,4-echoIndex);
            Replay67(echoIndex);
            if(echoLife<=0)Burst();
        }else{
            // Recharge always exceeds the recorded interval. Safe to reuse the same rows.
            time67+=dt;sample-=dt;
            if(sample<=0){sample=.05f+Max(-.049f,sample);Capture67();}
        }
    }
    void Burst(){
        origin67=echo.transform.position;burst67=.32f;
        int n=0;
        foreach(var m in mobs){
            if(m.hp<=0||m.big||Vector3.Distance(origin67,m.pos)>range67[track67]||!Clear(origin67,m.pos))continue;
            Damage(m,damage67[track67],stop67[track67],source:origin67);n++;
        }
        if(track67==1)hp=Min(baseHealth,hp+Min(42,14*n));
        echoLife=0;echoWait=delay67[track67]-(wins>=2?3:0)-(n>=2?5:0);
        if(n>=2){souls+=25;Tell("Цепная реакция   ×"+n+"     /     +25 душ     /     откат −5 с");}
        else Tell(n==0?"Эхо рассеялось    /    Целей нет":"Эхо    /    Цель поражена");
        first67=count67=0;sample=time67=0;
        echo.SetActive(false);Destroy(echo);echo=null;image67=null;Sound("spark");
    }
    void DrawEcho67(){
        if(depot)return;
        var color=tones67[track67];
        float r=range67[track67];
        if(echoLife>0&&echo){
            Vector3 p=echo.transform.position+Vector3.up*.055f;
            float pulse=.5f+.5f*Cos(2*PI*echoLife);
            fx64.Loop(p,r,.044f,color,.32f+.3f*pulse,clock*.21f,48,.23f);
            fx64.Loop(p,r*Clamp01(echoLife/4),.021f,color,.46f,0,42);
            fx64.Glow(p,.79f,color,.22f);
            // Horizontal tracking bands follow the moving silhouette.
            for(int i=0;i<5;i++){
                float h=Repeat(clock*.61f+i*.2f,1);
                Vector3 c=p+Vector3.up*(1.68f*h)-fx64.forward*.24f;
                var edge=cam.transform.right*(.18f+.15f*Sin(PI*h));
                fx64.Line(c-edge,c+edge,.012f,color,.54f*Sin(PI*h));
            }
        }
        if(burst67<=0)return;
        float t=1-burst67/.32f;
        Vector3 at=origin67+Vector3.up*(.07f+.41f*t);
        fx64.Loop(at,r*(1+.42f*t),.11f*(1-t),color,1-t,0,48);
        fx64.Loop(at,r*Sqrt(t),.13f,color,1-t,0,42,.13f);
        fx64.Star(at+Vector3.up*.72f,1.26f*(1-t),color,1-t);
    }
}
