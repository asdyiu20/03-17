using UnityEngine;
using System.Collections.Generic;
using static UnityEngine.Mathf;

public partial class Night52 {
    enum Act { Train, Rush, Slam, Wave, Bell }
    enum State { Hunt, Warning, Strike, Recover, Broken }
    sealed class Duel {
        public State state;
        public Act move;
        public Vector3 home,target,origin;
        public int pressure,phase=1,serial,reads,last=-1;
        public float breath,left,total,armour,limit,protect,cool,missed,repeat,dir,radius;
        public bool hit,follow,retaliate;
        public readonly List<Vector3> lanes=new List<Vector3>();
        public readonly List<GameObject> markers=new List<GameObject>();
        public readonly List<Transform> trains=new List<Transform>();
        public void Clear(){
            foreach(var o in markers)if(o)Object.Destroy(o);
            markers.Clear();lanes.Clear();trains.Clear();
        }
    }
    bool bellRelic;
    static readonly Act[][] Patterns={
        new[]{Act.Train,Act.Rush,Act.Wave,Act.Slam,Act.Train,Act.Wave},
        new[]{Act.Rush,Act.Slam,Act.Rush,Act.Wave},
        new[]{Act.Bell,Act.Wave,Act.Rush,Act.Bell,Act.Rush}};
    static readonly string[] Warnings={"Поезд    /    Сойди с путей","Таран    /    Шаг в сторону","Удар    /    Выйди из круга","Волна    /    Прыгай","Водоворот    /    Выйди из круга"};
    void BossBar(){
        foreach(var m in mobs){
            if(!m.big||m.hp<=0||(pos-m.pos).sqrMagnitude>20*20||m.duel.missed>0)continue;
            Duel d=m.duel;
            string label=d.state==State.Broken?"Стойкость сломлена    ×1,68":d.state==State.Recover?"Контратака    ×1,38":
                d.state==State.Hunt?(d.reads>0?"Смени приём":"Фаза "+d.phase):Warnings[(int)d.move];
            Panel(447,29,387,78,true);
            TextAt(m.obj.name+"     /     "+CeilToInt(m.hp)+" ОЗ",462,33,16,Cream,346);
            RectInk(463,62,352,4,Tile);RectInk(463,62,352*m.hp/m.max,4,Red);
            RectInk(463,69,352*Clamp01(d.armour/d.limit),2,Jade);
            TextAt(label,463,75,15,d.state==State.Warning?Gold:Jade,352);break;
        }
    }
    float DuelHit(Mob m,float power,int move,bool head){
        var d=m.duel;
        if(d.missed>1.5f||d.protect>1.67f)return 0;
        bool open=d.state==State.Broken||d.state==State.Recover;
        if(move>=0){
            if(open||move==4){d.pressure=0;if(move==4)d.retaliate=false;}
            else{
                d.pressure=d.breath>0?d.pressure+1:1;d.breath=1.05f;
                if(d.pressure>=4){d.retaliate=true;d.cool=0;m.delay=0;power*=.52f;}
            }
            d.reads=!open&&move==d.last&&d.repeat>0&&move!=4?d.reads+1:0;
            d.last=move;d.repeat=1.48f;
            if(d.reads>0)power*=d.reads==1?.43f:.19f;
            if(d.reads>=2){m.delay=0;d.retaliate=true;}
        }
        if(d.protect>0)power*=.28f;
        else if(open)power*=d.state==State.Recover?1.38f:1.68f;
        else{
            if(d.phase>1)power*=.86f;
            if(d.cool<=0&&d.state!=State.Strike&&!d.retaliate){
                d.armour+=power*(m.kind==3&&gridReward==1?1.5f:1)*(relays==7?1.2f:1)*(1+.065f*ranks[3])*(head?1.35f:1);
                if(d.armour>=d.limit){
                    d.armour=0;d.cool=5.4f;d.state=State.Broken;d.left=m.kind==3?1.28f:1.48f;
                    d.Clear();m.stun=0;m.wind=0;Sound("break");
                }
            }
            if(!head&&m.kind==3)power*=.81f;
            if(!head&&m.kind==4&&Vector3.Dot(m.obj.transform.forward,(pos-m.pos).normalized)>.18f)power*=.49f;
        }
        if(m.kind==3){
            if(bellRelic)power*=1.17f;
            if(d.phase<3){
                float stop=Round(m.max*(d.phase==1?.66f:.33f));
                if(m.hp-power<=stop){
                    power=m.hp-stop;d.phase++;d.protect=1.68f;d.cool=1.69f;d.armour=0;
                    d.retaliate=false;ArmDuel(m,Act.Train);Voice59(m.pos,"cry",.4f);
                }
            }
        }else if(d.phase==1&&m.hp-power<m.max*.52f){d.phase=2;Voice59(m.pos,"cry",.4f);}
        return power;
    }
    GameObject MarkDuel(Mob m,Vector3 start,Vector3 end,float width,Color c,float radius=0){
        var o=Trace(start,end,c,width,0,radius);
        temporary.Remove(o);m.duel.markers.Add(o);
        o.transform.SetParent(m.obj.transform,true);
        return o;
    }
    void PathWarn(Mob m,Vector3 a,Vector3 b,float width,Color c){
        var across=Vector3.Cross((b-a).normalized,Vector3.up)*width;
        a.y=b.y=.084f;
        foreach(int sign in new[]{-1,1})MarkDuel(m,a+sign*across,b+sign*across,.062f,c);
        for(int i=0;i<8;i++){
            Vector3 p=Vector3.Lerp(a,b,i/7f);
            MarkDuel(m,p-across,p+across,.03f,c);
        }
    }
    Transform Carriage(Mob m){
        var t=new GameObject("Последний рейс").transform;
        t.SetParent(m.obj.transform,true);m.duel.markers.Add(t.gameObject);
        GameObject Plate(float x,float y,float z,float w,float h,float depth,Color c)=>Detail(t,new Vector3(x,y,z),new Vector3(w,h,depth),c);
        var rust=new Color(.42f,.17f,.11f);
        Plate(0,1.32f,-1.34f,2.4f,2.04f,2.68f,rust);
        Plate(0,1.62f,0,2.32f,1.06f,.04f,Ink);
        Plate(0,1.21f,.03f,.63f,1.86f,.05f,Ink);
        Plate(0,1.64f,.06f,.54f,.77f,.04f,rust);
        Plate(0,1.12f,.09f,2.45f,.08f,.04f,Red);
        foreach(int s in new[]{-1,1}){
            Plate(.83f*s,.78f,.06f,.33f,.21f,.09f,Cream);
            Plate(.57f*s,2.25f,.03f,.27f,.068f,.04f,Gold);
            Plate(1.21f*s,1.12f,-1.4f,.03f,.071f,2.92f,Red);
        }
        Plate(0,1.63f,-2.70f,2.32f,.92f,.04f,Ink);
        Plate(0,1.23f,-2.73f,.57f,1.78f,.04f,rust);
        Plate(0,1.12f,-2.76f,2.45f,.08f,.04f,Red);
        foreach(int s in new[]{-1,1}){
            Plate(.83f*s,.78f,-2.74f,.25f,.18f,.08f,Red);
            Plate(1.21f*s,1.68f,-1.34f,.03f,.76f,2.38f,Ink);
            Plate(1.23f*s,1.68f,-1.34f,.03f,.76f,.095f,rust);
        }
        var rim=new Color(.69f,.49f,.31f);
        var metal=new Color(.235f,.225f,.221f);
        Plate(0,2.4f,-1.34f,2.29f,.12f,2.83f,metal);
        Plate(0,.27f,-1.34f,2.18f,.18f,2.77f,Ink);
        foreach(int side in new[]{-1,1}){
            float z=-1.34f+side*1.438f;
            Plate(0,2.25f,z,.8f,.17f,.035f,Ink);
            Plate(0,1.66f,z,.47f,.79f,.038f,Ink);
            Plate(0,.49f,z,2.37f,.042f,.05f,rim);
            Plate(0,.28f,z,.62f,.22f,.13f,metal);
            for(int j=0;j<7;j++)Plate(-.25f+.08f*j,2.25f,z+side*.022f,.04f,j%2==0?.09f:.057f,.02f,Gold);
            foreach(int r in new[]{-1,1}){
                Plate(r*.32f,1.24f,z,.026f,1.86f,.04f,rim);
                Plate(r*1.18f,1.34f,z,.028f,1.92f,.04f,metal);
                Plate(r*.77f,2.09f,z,.79f,.047f,.039f,rim);
                Plate(r*.79f,1.47f,z,.52f,.019f,.04f,metal).transform.localRotation=Quaternion.Euler(0,0,r*23);
                Plate(r*.84f,.22f,-1.34f,.23f,.4f,2.26f,Ink);
            }
        }
        t.gameObject.SetActive(false);return t;
    }
    void ArmDuel(Mob m,Act act,bool follow=false){
        var d=m.duel;bool fast=d.phase>1;
        d.Clear();d.follow=follow;d.hit=false;d.move=act;d.state=State.Warning;
        d.origin=Flat(m.pos);d.target=Flat(pos);
        var dir=(d.target-d.origin).normalized;
        if(dir.sqrMagnitude<.1f)dir=Vector3.forward;
        m.obj.transform.forward=dir;
        Color tint=m.kind==5?Jade:Gold;
        switch(act){
            case Act.Train:
                d.left=fast?1.09f:1.36f;d.dir=pos.z>0?-1:1;
                float x=Clamp(pos.x,73.75f,86.25f);
                for(int j=0;j<d.phase;j++){
                    float lane=x+(x>80?-1:1)*j*4.05f;
                    if(Abs(lane-80)>6.56f)continue;
                    var point=new Vector3(lane,0,0);
                    d.lanes.Add(point);d.trains.Add(Carriage(m));
                    PathWarn(m,point-Vector3.forward*13.4f,point+Vector3.forward*13.4f,1.33f,Red);
                }
                break;
            case Act.Rush:
                float span=Min(14.7f,(pos-m.pos).magnitude+2.1f);
                if(Physics.SphereCast(m.pos+Vector3.up,.34f,dir,out var wall,span,1))span=Max(0,wall.distance-.05f);
                d.target=d.origin+dir*span;
                if(m.kind!=3)while((d.target-d.home).magnitude>(m.kind==5?12:17)&&span>.25f){span-=.25f;d.target=d.origin+dir*span;}
                if(span<1.6f){ArmDuel(m,Act.Slam,follow);return;}
                d.left=fast?.84f:1.08f;PathWarn(m,d.origin,d.target,1.18f,tint);break;
            case Act.Bell:
                d.left=fast?1.05f:1.24f;d.radius=2.36f;
                d.lanes.Add(d.target);
                if(fast)foreach(int side in new[]{-1,1})d.lanes.Add(d.target+Vector3.Cross(dir,Vector3.up)*(4.15f*side));
                foreach(var p in d.lanes)MarkDuel(m,p,p,.075f,Jade,d.radius);
                break;
            case Act.Slam:
                d.left=fast?.65f:.84f;d.radius=m.kind==3?3.78f:3.26f;
                MarkDuel(m,d.origin,d.origin,.085f,Red,d.radius);break;
            case Act.Wave:
                d.left=.81f;d.radius=m.kind==3?11.4f:9.5f;
                MarkDuel(m,d.origin,d.origin,.09f,tint,1.17f);break;
        }
        if(follow)d.left=.65f;
        d.total=d.left;Voice59(m.pos,act==Act.Bell?"fork":"mask",.3f);
    }
    static readonly float[] spans={.69f,.75f,.32f,1.27f,.39f};
    void DuelStep(Mob m,float dt){
        Duel d=m.duel;
        d.breath-=dt;d.cool-=dt;d.protect-=dt;d.repeat-=dt;
        if(d.repeat<=0){d.reads=0;d.retaliate=false;}
        Vector3 p=Flat(pos),to=p-Flat(m.pos);
        float dist=to.magnitude;
        if(m.kind!=3&&((p-d.home).magnitude>(m.kind==5?17:20)||!Clear(m.pos,pos))){
            d.Clear();d.state=State.Hunt;d.missed+=dt;m.delay=.75f;
            if(d.missed>2){m.hp=Min(m.max,m.hp+m.max*.055f*dt);d.armour=0;}
            bool walk=(d.home-m.pos).sqrMagnitude>.02f;
            if(walk)m.obj.transform.forward=(d.home-m.pos).normalized;
            m.obj.transform.position=Vector3.MoveTowards(m.pos,d.home,3.3f*dt);
            Pose(m.obj,walk?24:0,clock*(walk?28:10),24);return;
        }
        d.missed=0;d.left-=dt;
        if(d.state==State.Hunt){
            if(dist>.08f)m.obj.transform.forward=Vector3.RotateTowards(m.obj.transform.forward,to.normalized,6.8f*dt,1);
            if((m.delay-=dt)<=0){
                var pattern=Patterns[m.kind-3];var action=pattern[d.serial++%pattern.Length];
                if(action==Act.Train&&dist<3)action=Act.Slam;
                if(d.retaliate)action=dist<3.6f?Act.Slam:Act.Rush;
                if(action==Act.Slam&&dist>4)action=Act.Rush;
                if(action==Act.Rush&&dist<2.8f)action=Act.Slam;
                ArmDuel(m,action);
            }else if(dist>1.95f&&!Physics.SphereCast(m.pos+Vector3.up,.32f,to.normalized,out _,dt*5,1)){
                float speed=(m.kind==3?3.47f:m.kind==5?4.38f:2.81f)+.29f*(d.phase-1);
                m.obj.transform.position+=to.normalized*speed*dt;
            }
            Pose(m.obj,dist>1.95f?24:0,clock*22,24);return;
        }
        if(d.state==State.Warning){
            Pose(m.obj,48,Clamp01(1-d.left/d.total)*11,24);
            if(d.left>0)return;
            d.state=State.Strike;d.left=d.total=spans[(int)d.move];Voice59(m.pos,m.kind==5?"seal":"bash",.38f);
        }
        if(d.state==State.Strike){
            float u=Clamp01(1-d.left/d.total);
            float hit=0;
            if(d.move==Act.Train){
                float z=Lerp(-13.4f,13.4f,u)*d.dir;
                for(int j=0;j<d.lanes.Count;j++){
                    var t=d.trains[j];t.gameObject.SetActive(true);
                    t.SetPositionAndRotation(d.lanes[j]+Vector3.forward*z,Quaternion.Euler(0,d.dir>0?0:180,0));
                    if(Abs(p.x-t.position.x)<1.33f&&Abs(p.z-z)<1.46f)hit=48;
                }
            }else if(d.move==Act.Rush){
                m.obj.transform.position=Vector3.MoveTowards(m.pos,d.target,dt*(m.kind==5?22:20));
                if((p-m.pos).magnitude<1.18f)hit=m.kind==3?46:39;
                if((d.target-m.pos).sqrMagnitude<.002f)d.left=0;
            }else if(d.move==Act.Wave){
                float radius=Lerp(1.17f,d.radius,u);
                var ring=d.markers[0].GetComponent<LineRenderer>();
                for(int j=0;j<36;j++)ring.SetPosition(j,d.origin+Vector3.up*.12f+Quaternion.Euler(0,10*j,0)*Vector3.forward*radius);
                if(Abs(dist-radius)<.47f&&pos.y<=.36f)hit=37;
            }else if(u==0){
                if(d.move==Act.Slam&&dist<d.radius)hit=(m.kind==3?57:43)+(d.phase>1?8:0);
                if(d.move==Act.Bell)foreach(var lane in d.lanes)if((p-lane).magnitude<d.radius)hit=34;
            }
            if(hit>0&&!d.hit&&Clear(m.pos,pos)){d.hit=true;Hurt(hit,d.move==Act.Rush?m:null);}
            Pose(m.obj,48,11+u*12,24);
            if(d.left>0||d.state!=State.Strike)return;
            d.Clear();
            if(!d.follow&&d.phase>1&&d.move==Act.Rush){ArmDuel(m,(p-m.pos).magnitude<4.1f?Act.Slam:Act.Wave,true);return;}
            if(!d.follow&&(d.retaliate||d.phase>1)&&d.move==Act.Slam){d.retaliate=false;ArmDuel(m,Act.Wave,true);return;}
            d.state=State.Recover;d.left=(d.move==Act.Rush?1.24f:.64f)*(d.phase>1?.82f:1);
            return;
        }
        Pose(m.obj,72,Min(22,9+4*Sin(clock*5)),24);
        if(d.left<=0){d.state=State.Hunt;m.delay=d.phase==1?.42f:d.phase==2?.24f:.16f;}
    }
}
