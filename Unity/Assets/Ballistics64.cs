using UnityEngine;
using static UnityEngine.Mathf;

// ballistics23.gd: visual fragments share the same stroke batch as spell VFX.
// They never use gameplay RNG and cannot push the player's controller.
public partial class Night52 {
    void Shot64(Vector3 p,Vector3 goal,bool heavy,bool auto,bool hit){
        if(!depot)debris66?.Shot(p,goal);
        var dir=(goal-p).normalized;var right=Vector3.Cross(Vector3.up,dir).normalized;
        float size=heavy?1.38f:auto?.71f:1;
        Emit64(Flash64.Shot,p,dir,.062f,size);
        if(!heavy)Emit64(Flash64.Brass,p-dir*.145f+right*.04f,right*(1.35f+.92f*Noise64())+
            Vector3.up*(1.12f+.75f*Noise64())-dir*.58f,4.2f);
        for(int i=0;i<(auto?1:3);i++)Emit64(Flash64.Smoke,p+dir*.09f,
            dir*(.31f+.91f*Noise64())+Vector3.up*.29f+right*(Noise64()-.5f)*.38f,.34f+.2f*Noise64(),size);
        if(!hit)return;
        bool metal=auto;
        if(!depot&&!auto)foreach(var car in arc.cars){
            var v=Quaternion.Inverse(car.turn)*(goal-car.point);
            if(Abs(v.x)>1.17f||Abs(v.z)>2.28f||v.y>1.53f)continue;
            if(v.y>.89f&&car.hit)return;
            metal=true;break;
        }
        for(int i=0;i<(metal?7:4);i++){
            bool bright=metal||i==0&&goal.y>.04f;
            Vector3 launch=new Vector3(2*Noise64()-1,.15f+1.2f*Noise64(),2*Noise64()-1)-dir*.77f;
            Emit64(Flash64.Spark,goal-dir*.051f,launch*(bright?2.34f:1.03f),bright?.09f+Noise64()*.13f:.31f,bright?1:0);
        }
    }
    void DrawShot64(ref Stroke64 f,float dt){
        float t=f.age/f.life,k=1-t;
        var s=fx64;Vector3 Y=Vector3.up;
        if(f.type==Flash64.Shot){
            float radius=f.size*(.148f+.05f*Sin(PI*t))*k;
            s.Glow(f.a,radius*1.83f,hot64,.61f*k);
            for(int i=0;i<5;i++){
                float angle=f.seed+1.25664f*i;
                var dir=s.right*Cos(angle)+s.up*Sin(angle);
                s.Line(f.a,f.a+radius*(f.b*1.34f+dir*(i%2==0?.79f:.45f)),radius*.34f,gold64,.93f*k,.02f);
            }
            s.Glow(f.a-f.b*.015f,radius*.61f,Cream,1);
            return;
        }
        if(f.type==Flash64.Steel){
            for(int j=0;j<9;j++){
                float a=j*2.39f+f.seed;
                var d=(s.right*Cos(a)+s.up*Sin(a))*(.21f+.12f*(j%3));
                var p=f.a+d*Sqrt(t)-Y*t*t*.16f;
                s.Line(p,p+k*.39f*d,.022f*k,gold64,k,.03f);
            }
            s.Glow(f.a,.3f*k,gold64,k);return;
        }
        if(f.type==Flash64.Smoke){
            f.b=Vector3.Lerp(f.b,new Vector3(.11f,.38f,0),1-Exp(-dt*5.7f));f.a+=f.b*dt;
            s.Glow(f.a,.063f*f.size*(1+3.7f*t),new Color(.61f,.69f,.76f),.28f*k);
            return;
        }
        bool shell=f.type==Flash64.Brass;
        if(f.bounce<4){
            f.b.y-=12.5f*dt;
            Vector3 next=f.a+f.b*dt;
            if(shell&&Physics.Linecast(f.a,next,out var hit,1,QueryTriggerInteraction.Ignore)){
                next=hit.point+hit.normal*.014f;
                f.b=Vector3.ProjectOnPlane(f.b,hit.normal)*.69f-Vector3.Project(f.b,hit.normal)*.38f;
                if(++f.bounce>=4||hit.normal.y>.65f&&f.b.y<.34f)f.bounce=4;
            }else if(next.y<.029f){
                next.y=.029f;
                if(!shell)f.age=f.life;
                else{
                    f.b=Vector3.Scale(f.b,new Vector3(.69f,-.38f,.69f));
                    if(++f.bounce>=4||f.b.y<.34f)f.bounce=4;
                }
            }
            f.a=next;
        }
        if(shell){
            float angle=f.bounce<4?f.age*15+f.seed:0;
            var rod=.023f*(s.right*Cos(angle)+s.up*Sin(angle));
            s.Line(f.a-rod,f.a+rod,.016f,new Color(.72f,.49f,.24f),Min(1,k*9));
            s.Line(f.a+rod*.49f,f.a+rod,.018f,gold64,Min(1,k*9));
        }else if(f.size>0)s.Line(f.a,f.a-.06f*f.b.normalized,.013f,gold64,k,.08f);
        else s.Star(f.a,.012f,new Color(.65f,.61f,.55f),k);
    }

    // blade29.gd: only draw the edge's actual path during the active part of the cut.
    struct Edge64 { public Vector3 inner,tip;public float time; }
    readonly Edge64[] edges64=new Edge64[32];
    int edge64,count64;bool bladePrev64;
    void Slash64(){
        float t=1-slash/Max(.01f,cutDuration);
        if(hero!=2||!weapon||slash<=0||t<.22f||t>.75f||cameraOn){bladePrev64=false;return;}
        if(!bladePrev64)count64=0;
        bladePrev64=true;
        var blade=weapon.transform;
        var newest=new Edge64{inner=blade.TransformPoint(0,0,.42f),tip=blade.TransformPoint(0,.084f,1.13f),time=clock};
        edge64=(edge64+1)%edges64.Length;edges64[edge64]=newest;
        count64=Min(count64+1,edges64.Length);
        Color color=riposte?gold64:new Color(1,.15f,.11f);
        for(int j=1;j<count64;j++){
            var prev=edges64[(edge64-j+edges64.Length)%edges64.Length];
            float alpha=Clamp01(1-(clock-prev.time)/.084f);
            if(alpha<=0)break;
            fx64.Quad(newest.inner,prev.inner,prev.tip,newest.tip,color,0,.45f*alpha);
            fx64.Line(prev.tip,newest.tip,.017f,color,.85f*alpha);
            newest=prev;
        }
    }
}
