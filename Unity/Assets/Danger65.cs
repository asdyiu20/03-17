using UnityEngine;
using static UnityEngine.Mathf;

// warning25.gdshader, tessellated into the existing translucent combat batch.
// Charge and discharge follow simulation time, including stasis and pause.
public partial class Night52 {
    static readonly Color ember65=new Color(1,.86f,.59f);
    void Lane65(Vector3 a,Vector3 b,float width,Color ink,float u,bool strike){
        a.y=b.y=.084f;
        float len=(b-a).magnitude;
        if(len<.08f)return;
        var f=(b-a)/len;var r=Vector3.Cross(Vector3.up,f)*width;
        var edge=Color.Lerp(ink,ember65,strike?.7f:.34f);
        float fade=strike?1-u:1;
        fx64.Quad(a-r,a+r,b+r,b-r,ink,strike?.24f*fade:.174f+.016f*Cos(21*clock));
        if(!strike)fx64.Quad(a-u*r,a+u*r,b+u*r,b-u*r,ink,.105f);
        for(int s=-1;s<=1;s+=2){
            var v=s*r;
            fx64.Quad(a+v,a+v*.939f,b+v*.939f,b+v,edge,.86f*fade);
            for(float z=.55f;z<len-.32f;z+=1.38f){
                var p=a+z*f+v*.92f;var q=p-v*.32f+f*.23f;
                fx64.Quad(p,p+.135f*f,q+.135f*f,q,edge,.67f*fade);
            }
        }
        var front=a+f*len*u;
        fx64.Quad(front-r,front+r,front+r-f*.64f,front-r-f*.64f,edge,.68f*fade,0);
        fx64.Quad(front-r,front+r,front+r-f*.069f,front-r-f*.069f,ember65,.92f*fade);
    }
    void Disc65(Vector3 p,float r,Color ink,float u,bool strike,bool small=false){
        p.y+=.087f;
        float fade=(strike?1-u:1)*(small?.66f:1);
        var edge=Color.Lerp(ink,ember65,strike?.7f:.34f);
        int n=small?24:48;
        float inside=(strike?.46f:.174f+.016f*Cos(21*clock))*fade;
        var a=Vector3.right*r;
        for(int i=1;i<=n;i++){
            float k=i*(2*PI/n);
            var b=new Vector3(Cos(k)*r,0,Sin(k)*r);
            fx64.Quad(p,p,p+a,p+b,ink,inside);
            if(!strike)fx64.Quad(p,p,p+a*u,p+b*u,ink,.105f*fade);
            a=b;
        }
        fx64.Loop(p,r*.984f,.032f*r,edge,.9f*fade,0,n);
        fx64.Loop(p,r*.91f,.13f*r,edge,.61f*fade,0,n,.71f);
        if(u>.025f)fx64.Loop(p,r*u,.038f*r,edge,.88f*fade,0,n);
    }
    void Warnings65(){
        foreach(var m in mobs){
            if(m.hp<=0||!m.obj)continue;
            if(!m.big){
                if(m.wind>0)Disc65(m.pos,1.55f,Red,Clamp01(1-m.wind/.46f),false,true);
                continue;
            }
            var d=m.duel;
            if(d==null||d.missed>0||d.state!=State.Warning&&d.state!=State.Strike)continue;
            bool strike=d.state==State.Strike;
            float u=Clamp01(1-d.left/Max(.001f,d.total));
            Color tone=m.kind==5?Jade:Gold;
            switch(d.move){
                case Act.Train:
                    var dz=Vector3.forward*(d.dir*13.4f);
                    for(int i=0;i<d.lanes.Count;i++){
                        var p=d.lanes[i];
                        Lane65(p-dz,p+dz,1.33f,Red,u,strike);
                        if(strike)Headlamps65(d.trains[i]);
                    }
                    break;
                case Act.Rush: Lane65(d.origin,d.target,1.18f,tone,u,strike);break;
                case Act.Bell: foreach(var p in d.lanes)Disc65(p,d.radius,Jade,u,strike);break;
                case Act.Slam: Disc65(d.origin,d.radius,Red,u,strike);break;
                case Act.Wave:
                    if(!strike){Disc65(d.origin,1.17f,tone,u,false);break;}
                    var c=d.origin+Vector3.up*.113f;float r=Lerp(1.17f,d.radius,u);
                    fx64.Loop(c,r,.94f,tone,.26f,0,84);
                    fx64.Loop(c,r,.098f,ember65,.91f,0,84);
                    fx64.Loop(c+Vector3.up*.112f,r-.13f,.073f,tone,.53f,u,84,.19f);
                    break;
            }
        }
    }
}
