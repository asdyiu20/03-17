using System.Collections.Generic;
using UnityEngine;
using static UnityEngine.Mathf;

public partial class Night52 {
    sealed class Mob {
        public GameObject obj;
        public float mark,alert,hp,max,wind,delay,stun,hurt,dead;
        public int kind,hitClip=72;
        public float idle,stride,follow,walk,hitLevel=1.12f;
        public readonly Motion motion=new Motion();
        public Transform shadow;
        public Transform[] shoes;
        public int stepCue;
        public float bind64;
        public Vector3 impact65,bend65;
        public Recoil65 overlay65;
        public Duel duel;
        public Fall57 fall;
        public Vector3 pos=>obj.transform.position;
        public bool big=>kind>=3;
    }
    readonly List<Mob> mobs=new List<Mob>();
    static readonly Color Jade=new Color(.53f,.91f,.8f), Red=new Color(1,.34f,.23f), Gold=new Color(.96f,.75f,.39f);
    readonly Dictionary<Color,Material> signals = new Dictionary<Color,Material>();
    Material Signal(Color col){
        if(signals.TryGetValue(col,out var cached))return cached;
        var m=new Material(arc.paint);m.SetFloat("_Mode",5);m.SetColor("_Tint",col);signals.Add(col,m);return m;
    }
    GameObject Trace(Vector3 start,Vector3 end,Color c,float width=.04f,float duration=.14f,float radius=0){
        var o=new GameObject("Сигнал");
        var line=o.AddComponent<LineRenderer>();
        line.sharedMaterial=Signal(c);line.startWidth=line.endWidth=width;line.positionCount=radius>0?36:2;
        if(radius>0){
            line.loop=true;
            for(int j=0;j<36;j++)line.SetPosition(j,start+Vector3.up*.07f+Quaternion.Euler(0,10*j,0)*Vector3.forward*radius);
        }else{line.SetPosition(0,start);line.SetPosition(1,end);}
        if(duration>0)Destroy(o,duration);
        else temporary.Add(o);
        return o;
    }
    GameObject Ring(Vector3 p,float r,Color color,float duration=.35f)=>Trace(p,p,color,.055f,duration,r);
    Mob Spawn(int kind,Vector3 p){
        var o=arc.cast[kind+3].Spawn(new[]{"Бродяга","Бегун","Громила","Машинист","Смотритель","Утопленник"}[kind]);
        temporary.Add(o);o.transform.position=p;
        o.transform.localScale=Vector3.one*new[]{1,.96f,1.08f,1.48f,1.32f,1.33f}[kind];
        float lifePoints=new[]{62,46,136,2600,1690,1460}[kind];
        var m=new Mob{obj=o,kind=kind,hp=lifePoints,max=lifePoints,delay=.65f};
        m.idle=Repeat(p.x*3.71f+p.z*5.82f+kind*7,24);m.stride=m.idle;
        if(shade){
            m.shadow=Instantiate(shade,o.transform,false);
            m.shadow.localPosition=Vector3.up*.053f;
            m.shadow.localScale=new Vector3(1.38f,1,1.56f);
            m.shadow.GetComponent<MeshRenderer>().enabled=true;
            m.shoes=new Transform[2];
            for(int i=0;i<2;i++){
                m.shoes[i]=Instantiate(m.shadow,o.transform,false);
                m.shoes[i].gameObject.SetActive(false);
            }
        }
        if(m.big)m.duel=new Duel{home=p,limit=kind==3?1040:kind==4?650:560};
        mobs.Add(m);return m;
    }
    int Cap=>Min(6,3+(Level-1)/2);
    void Reinforce(Vector3 center,float radius,int type){
        if(mobs.FindAll(m=>!m.big&&m.hp>0).Count>=Cap)return;
        for(int i=0;i<20;i++){
            Vector3 p=Flat(center)+Quaternion.Euler(0,rng.Next(360),0)*Vector3.forward*radius;
            if(!OnMap62(p,depot))continue;
            if(Physics.CheckSphere(p+Vector3.up*.8f,.42f,solid62)||!Clear(center,p))continue;
            Spawn(type,p);return;
        }
    }
    bool Clear(Vector3 a,Vector3 b)=>!Physics.Linecast(a+Vector3.up,b+Vector3.up,1);
    Mob Closest(Vector3 at,float range,HashSet<Mob> skip=null){
        Mob selected=null;float score=range;
        foreach(var m in mobs){
            float d=Vector3.Distance(at,m.pos);
            if(m.hp<=0||d>=range||skip!=null&&skip.Contains(m)||!Clear(at,m.pos))continue;
            float rank=d-(skip!=null&&m.mark>0?16:0);if(rank>=score)continue;
            selected=m;score=rank;
        }
        return selected;
    }
    void Damage(Mob m,float power,float stun=0,int move=-1,bool head=false,float height=1.12f,bool continuous=false,Vector3? source=null){
        if(m==null||m.hp<=0)return;
        if(Visitor68&&m==driver68){
            outHit68=Min(450,outHit68+power);outMove68=move;head68=head;return;
        }
        m.alert=5;
        power*=OnAir(m);m.hp-=m.big?DuelHit(m,power,move,head):power;
        if(!continuous||m.hurt<=0||m.hp<=0){
            m.impact65=Flat(m.pos-(source??pos)).normalized;
            float side=Vector3.Dot(m.impact65,m.obj.transform.right);
            m.hitClip=Abs(side)>.12f?(side>0?72:96):(m.hitClip==72?96:72);
            m.hitLevel=head?1.54f:height;m.hurt=.4f;
            if(!m.big&&height<.68f&&!continuous)stun=Max(stun,.54f);
        }
        m.stun=Max(m.stun,m.big?0:stun);
        if(m.stun>0)m.wind=0;
        if(m.hp>0)return;
        if(m.big)m.duel.Clear();else if(m!=huntTarget)RememberArea(pos);
        if(carrying&&!m.big)charge=Min(38,charge+4);
        for(int j=0;j<3;j++)cd[j]=Max(0,cd[j]-powerRadio*.5f);
        if(m.kind!=3&&hp>0)AirKill();
        kills++;if(Paper(3))hp=Min(baseHealth,hp+6);if(Own(5)&&!m.big)souls+=3;souls+=new[]{18,21,30,500,260,225}[m.kind];
        m.dead=3.45f;
        m.fall=m.obj.AddComponent<Fall57>();
        if(m.shadow)m.shadow.gameObject.SetActive(false);
        if(m.shoes!=null)foreach(var foot in m.shoes)foot.gameObject.SetActive(false);
        var impulse=m.impact65;
        if(impulse.sqrMagnitude<.01f)impulse=-m.obj.transform.forward;
        if(Physics.SphereCast(m.pos+Vector3.up*.8f,.19f,impulse,out var obstacle,1.65f,1)
           &&!Physics.SphereCast(m.pos+Vector3.up*.8f,.19f,-impulse,out _,obstacle.distance+.25f,1))
            impulse=-impulse;
        m.fall.StartFall(arc,m.kind+3,impulse,BodyImpact,m.hitLevel,shade);
        if(m.kind==4){flags|=8;Tell(kills>=6?"Смотритель повержен. Путь к депо свободен.":"Смотритель повержен. Осталось врагов    /    "+(6-kills));}
        if(m.kind==5){bellRelic=true;Tell("Медный звон   /   +17% урона Машинисту");}
        if(m.kind==3){won=true;if(Duo68)result68=1;}
    }
    int Blast(Vector3 p,float radius,float power,float stun,bool ordinary=false){
        int count=0;Ring(p,radius,ordinary?Red:Jade);
        foreach(var m in mobs)if(m.hp>0&&(!ordinary||!m.big)&&Vector3.Distance(p,m.pos)<radius&&Clear(p,m.pos)){
            Damage(m,power,stun);count++;
        }
        return count;
    }
    void Hurt(float amount,Mob source=null,Vector3? impulse=null){
        if(safe>0||Duo68&&down68>0)return;
        if(blocked&&source!=null&&energy>=12){
            if(guard<.18f){Deflect59(source);return;}
            amount*=.24f;energy-=12;
        }
        amount=AirWound(amount);hp=Max(0,hp-Round(amount*(1-.03f*ranks[5])));safe=.43f;Sound("pain");
        shove65=Flat(impulse??(source!=null?pos-source.pos:-rig.forward)).normalized;
        power65=Clamp(amount/24f,.16f,1);flinch65=.34f;
        if(carrying)charge=Max(0,charge-3);
        if(depot&&gridReward==0&&!resuscitated&&hp<=baseHealth*.35f){
            resuscitated=true;hp=Min(baseHealth,hp+Ceil(.4f*baseHealth));safe=2;
            Sound("fork");Tell("Больница на связи    /    +40% ОЗ");
        }
        if(hp<=0&&charm59){charm59=false;hp=Ceil(baseHealth*.30f);energy=MaxEnergy;safe=2;Sound("fork");Tell("Омамори    /    Оберег разорван. Отходи!");}
        if(hp<=0&&chosen[2]==6&&!revived){
            revived=true;hp=Ceil(baseHealth*.45f);safe=2;Sound("fork");Tell("103.1 FM    /    Вторая жизнь");
        }
    }
    void Skill(int i){
        if(cd[i]>0)return;
        float tech=1+.12f*ranks[4];
        if(i==2){
            boost=Own(2)?6:5;cd[2]=18;
            if(hero==1){hp=Min(baseHealth,hp+30);ammo=MaxAmmo;reload=0;Emit64(Flash64.Surge,pos,Vector3.zero,.67f);}
        }else if(i==1){
            cd[1]=hero==2?9:8;
            if(hero==2){safe=.85f;energy=Min(MaxEnergy,energy+30);Ring(pos,1.5f,Jade);}
            else{
                if(hero==0)Blast(pos,6,Power*tech*1.6f,1.2f);
                else {
                    Emit64(Flash64.Circle,pos+Vector3.up*.067f,Vector3.zero,.64f);
                    foreach(var target in mobs){
                        if(target.hp<=0||(target.pos-pos).sqrMagnitude>36||!Clear(pos,target.pos))continue;
                        target.bind64=target.big?1.1f:3.8f;
                        target.stun=Max(target.stun,target.bind64);
                        Damage(target,Power*tech*.94f);
                        Emit64(Flash64.Seal,Focus64(),target.pos+Vector3.up,.29f);
                    }
                }
                if(hero==0&&turret)Blast(turret.transform.position,6,Power*tech*1.6f,1.2f);
            }
        }else if(hero==0){
            var p=Flat(pos)+rig.forward*1.4f+rig.right*.75f;
            if(!Clear(pos,p))p=Flat(pos);
            if(turret)Destroy(turret);
            Deploy64(p);cd[0]=12;
        }else if(hero==1){
            var skip=new HashSet<Mob>();var from=pos;
            for(int j=0;j<4;j++){
                var m=Closest(from,j==0?14:7,skip);if(m==null)break;
                Emit64(Flash64.Chain,j==0?Focus64():from+Vector3.up,m.pos+Vector3.up,.318f,1,.063f*j);
                skip.Add(m);from=m.pos;
                Damage(m,Power*tech*2.15f*Pow(.8f,j)*(m.mark>0?1.5f:1));m.mark=0;
            }
            if(skip.Count==0){Tell("Нет цели в пределах 14 м");return;}
            cd[0]=12;
        }else{
            if(!StartCut(0,true))return;cd[0]=6;
        }
        if(i==0&&Own(0))cd[0]-=2;if(i==1&&Own(4))cd[1]-=1;
        Sound(i==0?"fork":"spark");Tell(Moves[hero,i]);
    }
    Vector3 Skull63(Mob m){
        var frames=arc.cast[3+m.kind].skull;
        var pose=Current(m.obj.GetComponent<MeshRenderer>()).GetVector("_Pose");
        var p=Vector3.Lerp(frames[(int)pose.x],frames[(int)pose.y],pose.z);
        return m.obj.transform.TransformPoint(Recoil65.Bend(p,m.bend65,1,Recoil65.Ramp(1.44f,1.69f,1.633f)));
    }
    // street.gd: two hit regions, clipped against the nearest obstacle or actor.
    bool Contact63(Mob m,Ray ray,float limit,out float distance,out bool head){
        float scale=m.obj.transform.localScale.x;
        var center=Skull63(m);
        float width=m.big||m.kind==2?.305f:.26f;
        float top=Clamp((center.y-m.pos.y)/scale-.13f,1.20f,1.51f);
        var torso=new Bounds(m.pos+Vector3.up*((top+.04f)*.5f*scale),new Vector3(2*width,top-.04f,2*width)*scale);
        var skull=new Bounds(center,new Vector3(.336f,.36f,.336f)*scale);
        distance=limit;head=false;
        if(torso.IntersectRay(ray,out float body)&&body>=0&&body<limit)distance=body;
        if(skull.IntersectRay(ray,out float face)&&face>=0&&face<distance){
            distance=face;head=true;
        }
        return distance<limit;
    }
    void Shoot(){
        if(hero==2){ThrowStars();return;}
        if(hero!=2&&ammo<=0){Reload();return;}
        bool beam=hero==1,wide=shortGun&&hero!=2;
        fire=(wide?.56f:beam?.08f:.27f)*(boost>0?.62f:1);raise=.46f;
        ammo=Max(0,ammo-(beam&&!wide?3:1));
        if(wide&&beam){Fan59();return;}
        if(hero==0){
            rig.rotation=Quaternion.Euler(0,yaw,0);
            if(weapon.transform.forward.y<-.58f){
                var palm=weapon.transform.TransformPoint(0,-.021f,-.014f);
                weapon.transform.rotation=cam.transform.rotation;
                weapon.transform.position+=palm-weapon.transform.TransformPoint(0,-.021f,-.014f);
            }
        }
        Vector3 origin=beam?Focus64():weapon.transform.TransformPoint(shortGun?
            new Vector3(0,.048f,.39f):new Vector3(0,.07f,.213f));
        var ray=cam.ViewportPointToRay(new Vector3(.5f,.5f,0));
        float distance=wide?11:beam?15:32;
        if(Physics.Raycast(ray,out var wall,distance,1))distance=wall.distance;
        Vector3 end=ray.GetPoint(distance);
        // A shoulder camera may see around a post while the hand is still behind it.
        Vector3 shoulder=pos+Vector3.up*1.29f;
        bool obstructed=Physics.Linecast(shoulder,origin,out var handWall,1,QueryTriggerInteraction.Ignore);
        if(obstructed){
            wall=handWall;end=wall.point;origin=Vector3.MoveTowards(end,shoulder,.072f);
        }
        Mob best=null;bool head=false;
        foreach(var m in mobs){
            if(obstructed)break;
            if(m.hp<=0)continue;
            var center=m.pos+Vector3.up*(m.big?1.28f:.93f);
            if(Vector3.Dot(Flat(ray.direction),Flat(m.pos-pos))<=0)continue;
            if(!wide){
                if(!Contact63(m,ray,distance,out float hit,out bool skull))continue;
                best=m;distance=hit;head=skull;end=ray.GetPoint(hit);
                continue;
            }
            float t=Vector3.Dot(center-ray.origin,ray.direction);
            if(t<=0||t>distance||Physics.Linecast(origin,center,1))continue;
            var delta=center-ray.GetPoint(t);delta.y*=.56f;
            if(delta.magnitude>.65f+.2f*t)continue;
            Damage(m,Power*(beam?1.3f:2.6f));
        }
        if(!obstructed&&Physics.Linecast(origin,end,out var cover,1,QueryTriggerInteraction.Ignore)){
            wall=cover;end=cover.point;best=null;
        }
        if(best==null&&wall.collider!=null&&!depot)Glass(wall.point);
        if(best!=null){
            float height=Clamp((end.y-best.pos.y)/best.obj.transform.localScale.y,.1f,1.7f);
            if(beam)best.mark=6;
            Damage(best,Power*(beam?.271f*(boost>0?2:1)*(best.big?1.24f:1):1)*(head?1.65f:1),0,-1,head,height,beam);
        }
        if(hero==0)kick=1;
        if(hero==0)Shot64(origin,end,wide,false,best!=null||wall.collider!=null);
        else{
            if(!depot)debris66?.Shot(origin,end);
            Emit64(Flash64.Beam,origin,end,.117f,obstructed?0:1);
        }
        Sound(beam?"spark":wide?"blast":"gun",beam?.08f:.38f);
    }
    void Cut(float reach,float power){
        if(energy<9)return;
        if(hero!=2)melee=.74f;
        rig.rotation=Quaternion.Euler(0,yaw,0);combo=(combo+1)%3;energy-=9;slash=.43f;fire=hero!=2?.74f:boost>0?.27f:.46f;
        foreach(var m in mobs)if((m.pos-pos).magnitude<reach&&Vector3.Dot(Flat(cam.transform.forward).normalized,Flat(m.pos-pos).normalized)>.18f&&Clear(pos,m.pos))Damage(m,power,.19f,hero==2?combo:3);
        Sound("bash",.3f);
    }
    void Combat(float dt){
        if(turret)Sentry64(dt);
        for(int i=mobs.Count-1;i>=0;i--){
            var m=mobs[i];
            if(m.hp<=0){
                m.fall.Tick(dt);
                if((m.dead-=dt)<=0){temporary.Remove(m.obj);Destroy(m.obj);mobs.RemoveAt(i);}continue;
            }
            m.mark=Max(0,m.mark-dt);m.hurt-=dt;
            Tint(m.obj,stasis>0||m.stun>0?Jade:Color.Lerp(Color.white,Red,Clamp01(m.hurt*6-1.42f)));
            if(stasis>0)continue;
            m.bind64=Max(0,m.bind64-dt);
            if((m.stun-=dt)>0){
                if(!m.big)SurvivorPose(m,dt,false);
                continue;
            }
            var target=echo&&echoLife>0&&!m.big&&(echo.transform.position-m.pos).magnitude<14&&Clear(m.pos,echo.transform.position)?echo.transform.position:pos;
            if(!depot&&!m.big&&m.wind<=0&&target==pos)target=Lure(m.pos,target);
            var delta=Flat(target-m.pos);var d=delta.magnitude;
            if(m.big){DuelStep(m,dt);continue;}
            if(!m.big&&m!=huntTarget&&d>32){temporary.Remove(m.obj);Destroy(m.obj);mobs.RemoveAt(i);continue;}
            if(Unaware(m,d,dt,target))continue;
            if(d>.15f)m.obj.transform.forward=delta.normalized;
            float radius=1.55f;
            Vector3 start=m.pos;
            m.delay-=dt;
            if(m.wind>0){
                m.wind-=dt;
                if(m.wind<=0){
                    if(Flat(pos-m.pos).magnitude<radius&&pos.y<.56f&&Clear(pos,m.pos))Hurt(12,m);
                    m.delay=1.13f;m.follow=.34f;
                }
            }else if(d<radius*.85f&&m.delay<=0&&target==pos){
                m.wind=.46f;Voice59(m.pos,m.kind==2?"mask":"cry",.17f);
            }else if(d>.94f){
                var dir=delta.normalized;float speed=m.kind==1?4.15f:m.kind==2?1.46f:2.15f;
                var next=Slide62(m.pos,m.pos+Flat(dir)*speed*dt,.22f);
                m.obj.transform.position=next;
            }
            Travel63(m,dt,start);
        }
    }
}

// survivor.gd / tick. Preserve each actor's time across idle, approach and hit
// reactions. A swing has a contact frame and a recovery, even when it misses.
public partial class Night52 {
    void Travel63(Mob m,float dt,Vector3 start){
        float meters=Flat(m.pos-start).magnitude;
        float span=Archive52.StrideLength63(m.kind)*m.obj.transform.localScale.x;
        float advance=24*meters/span;
        int before=FloorToInt((m.stride-7)/12),after=FloorToInt((m.stride+advance-7)/12);
        m.stride=Repeat(m.stride+advance,24);
        SurvivorPose(m,dt,meters>.0001f);
        if(before!=after&&m.walk>.5f&&m.hurt<=0&&m.follow<=0&&m.wind<=0&&m.stun<=0)
            Step63(m,after&1);
    }
    void SurvivorPose(Mob m,float dt,bool moving){
        m.idle=Repeat(m.idle+dt*(m.kind==1?14:m.kind==2?8:10),24);
        m.walk=MoveTowards(m.walk,moving&&m.wind<=0&&m.stun<=0?1:0,6.7f*dt);
        m.follow=m.stun>0?0:Max(0,m.follow-dt);
        int clip=m.walk>.24f?24:0;
        float frame=clip==24?m.stride:m.idle;
        if(m.wind>0||m.follow>0){
            clip=48;
            frame=m.wind>0?15.6f*Clamp01(1-m.wind/.46f):23-7.4f*m.follow/.34f;
        }
        if(m.stun>0||m.hurt>0&&m.wind<=0&&m.follow<=0){
            float t=m.hurt>0?Clamp01(1-m.hurt/.4f):.31f+.025f*Sin(m.idle);
            clip=m.hitClip;frame=t*23;
            if(m.hitLevel<.68f){
                clip=120;
                frame=7.3f*SmoothStep(0,1,InverseLerp(0,.31f,t))*(1-SmoothStep(0,1,InverseLerp(.36f,1,t)));
            }
        }
        var sample=m.motion.Sample(clip,frame,24,dt,clip>=48?.05f:.11f);
        Express65(m,sample,Vector3.zero);
        FootShade63(m,clip==24&&sample.x>=24&&sample.x<48&&sample.y>=24&&sample.y<48);
    }
}
