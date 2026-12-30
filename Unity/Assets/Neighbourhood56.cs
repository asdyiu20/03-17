using UnityEngine;
using System.Collections.Generic;
using static UnityEngine.Mathf;

// Street encounters have their own RNG. Footsteps and shots do not reroll a district.
public partial class Night52 {
    enum Errand { Rescue,Radio,Medicine,Power,Relay }
    sealed class Resident {
        public Site site;
        public Vector3 a,b,goal;
        public Motion motion=new Motion();
        public float wait,pace,phase,idle,panic,thanks,scan;
        public bool danger,helped,leaving,atB;
    }
    sealed class Incident {
        public Errand kind;
        public int id;
        public Site site;
        public Resident walker;
        public bool seen,started;
        public float left=35,progress;
        public int gate;
        public Vector3[] path;
    }
    readonly List<Resident> people=new List<Resident>();
    readonly List<Incident> calls=new List<Incident>();
    readonly System.Random nights=new System.Random();
    static readonly Vector3[] corners={
        new Vector3(17,0,37),new Vector3(-17,0,16),new Vector3(36,0,39),
        new Vector3(-34,0,34),new Vector3(53,0,43),new Vector3(0,0,-19),
        new Vector3(17,0,14),new Vector3(-54,0,46)};
    static readonly string[] incidentNames={"Нужна помощь","Последняя частота","Холодовая цепь","Резервная линия","Эстафета"};
    readonly int[] shuffle=new int[corners.Length];
    int resolved,helpedCount,completedCalls;
    Incident focusCall;
    Transform population;
    Vector3 Lane(Vector3 start,Vector3 direction,float length){
        if(Physics.SphereCast(start+Vector3.up*.62f,.34f,direction,out var wall,length,1))
            length=Max(0,wall.distance-.22f);
        return start+direction*length;
    }
    Resident Citizen(Site site,bool local){
        var at=site.p;
        var r=new Resident{site=site,goal=at,pace=1.04f+.13f*(people.Count%4),
            wait=(float)nights.NextDouble()*.96f,idle=nights.Next(24)};
        float longest=-1;
        float range=local?2.45f:4.7f;
        for(int i=0;i<8;i++){
            Vector3 direction=Quaternion.Euler(0,22.5f*i,0)*Vector3.right;
            Vector3 a=Lane(at,direction,range),b=Lane(at,-direction,range);
            float score=(a-b).sqrMagnitude+(float)nights.NextDouble()*3;
            if(score>longest){longest=score;r.a=a;r.b=b;}
        }
        r.atB=nights.Next(2)==0;r.goal=r.atB?r.b:r.a;
        site.obj.transform.SetParent(population,true);
        site.obj.transform.position=at+Vector3.up*.056f;
        var ground=Instantiate(shade.gameObject,site.obj.transform,false);
        ground.transform.localPosition=Vector3.up*.005f;
        ground.transform.localScale=new Vector3(.73f,1,.65f);
        ground.SetActive(true);
        people.Add(r);
        return r;
    }
    static readonly Vector3[] routes56={
        new Vector3(3.73f,0,2.52f),new Vector3(-13,0,24),new Vector3(34,0,22),new Vector3(-51,0,8)};
    static readonly string[] rumours={
        "Тору   /   Пустишь эхо у красных столбиков — разряд придётся по ним. Сам отойди.",
        "Мики   /   Если на ящике с лекарствами ещё есть лёд, у тебя полминуты.",
        "Кэн   /   Мне трижды звонили из пустых будок. Ответишь во всех трёх — время дрогнет.",
        "Саюри   /   Смотритель ждёт, когда зажгутся оба щитка. Потом выходит на причал."
    };
    void Passersby(){
        for(int i=0;i<routes56.Length;i++){
            var s=new Site{type=8,id=i,p=routes56[i],obj=arc.cast[9+(i+2)%3].Spawn("Прохожий")};
            nodes.Add(s);
            var r=Citizen(s,false);
            Tint(s.obj,i%2==0?new Color(.83f,.92f,1.08f):new Color(1.05f,.85f,.81f));
            if(i==0){
                r.a=Lane(s.p,Vector3.back,.46f);r.b=Lane(s.p,Vector3.forward,5.25f);
                r.atB=true;r.goal=r.b;r.wait=.02f;
            }
        }
    }
    void Residents(bool fresh){
        people.Clear();calls.Clear();focusCall=null;
        if(fresh){
            resolved=helpedCount=completedCalls=0;
            for(int i=0;i<shuffle.Length;i++){
                int j=nights.Next(i+1);shuffle[i]=shuffle[j];shuffle[j]=i;
            }
        }
        population=new GameObject("Пассажиры ночной линии").transform;
        temporary.Add(population.gameObject);
        if(!shade)ContactShadow();
        foreach(var s in nodes)if(s.type==4)Citizen(s,true);
        Passersby();
        // Keep one visible crossing near the starting point. Other calls move between districts.
        NewCall(Errand.Rescue,new Vector3(-1.27f,0,5.73f),0);
        NewCall(Errand.Relay,new Vector3(0,0,16),1);
        for(int i=0;i<7;i++){
            var kind=i==0?Errand.Radio:i==1?Errand.Medicine:i==2?Errand.Power:Errand.Rescue;
            NewCall(kind,corners[shuffle[i]],2+i);
        }
        Debug.Log("Signal / "+people.Count+" residents, "+calls.Count+" calls, radio "+shuffle[0]);
    }
    void NewCall(Errand kind,Vector3 posn,int id){
        if((resolved&(1<<id))!=0)return;
        var s=new Site{p=posn,type=7,id=calls.Count};
        var c=new Incident{kind=kind,id=id,site=s};
        calls.Add(c);nodes.Add(s);
        if(kind==Errand.Rescue){
            s.obj=arc.cast[9+(id+1)%3].Spawn("Пассажир");
            c.walker=Citizen(s,false);
            if(id==0){
                c.walker.a=Lane(posn,Vector3.left,2);c.walker.b=Lane(posn,Vector3.right,5);
                c.walker.goal=c.walker.b;c.walker.atB=true;c.walker.wait=.03f;
            }
            return;
        }
        s.obj=new GameObject(incidentNames[(int)kind]);
        s.obj.transform.SetParent(population,false);s.obj.transform.position=s.p;
        void Part(float x,float y,float z,float w,float h,float d,Color tint)=>Detail(s.obj.transform,new Vector3(x,y,z),new Vector3(w,h,d),tint);
        if(kind==Errand.Relay){
            c.path=new Vector3[5];int sign=nights.Next(2)==0?1:-1;
            var previous=s.p;
            for(int k=0;k<5;k++){
                float z=23+8*k;
                var direct=new Vector3(0,0,z);
                foreach(float offset in new[]{sign*1.35f,sign*.71f,0f,-sign*.71f,-sign*1.35f}){
                    var point=new Vector3(offset,0,z);
                    if(!Physics.SphereCast(previous+Vector3.up*.64f,.29f,(point-previous).normalized,out var _,Vector3.Distance(previous,point),1)){
                        direct=point;break;
                    }
                }
                c.path[k]=direct;previous=direct;sign=-sign;
            }
            for(int side=-1;side<=1;side+=2){
                Part(side*.96f,.62f,0,.065f,1.12f,.09f,Ink);
                Part(side*.96f,1.08f,0,.071f,.39f,.104f,Gold);
                Part(side*.96f,.12f,0,.25f,.148f,.27f,Ink);
            }
            for(int j=-3;j<=3;j++)Part(j*.249f,.084f,0,.175f,.016f,.085f,Jade);
        }else if(kind==Errand.Medicine){
            Part(0,.248f,0,.63f,.36f,.42f,new Color(.63f,.65f,.61f));Part(0,.46f,0,.68f,.087f,.45f,Jade);
            Part(0,.258f,0,.21f,.065f,.43f,Red);Part(0,.258f,0,.065f,.21f,.439f,Red);
            Part(0,.54f,0,.22f,.08f,.041f,Ink);
        }else{
            bool radio=kind==Errand.Radio;
            Part(0,.392f,0,.83f,.65f,.45f,radio?Tile:new Color(.46f,.28f,.128f));
            Part(0,.76f,0,.91f,.11f,.52f,Ink);
            for(int j=0;j<5;j++)Part(-.159f,.28f+.061f*j,0,.30f,.032f,.477f,Ink);
            Part(.218f,.514f,0,.204f,.106f,.49f,radio?Jade:Gold);
            if(radio){
                Part(-.25f,1.362f,0,.026f,1.16f,.026f,Muted);
                Part(-.25f,1.94f,0,.056f,.083f,.056f,Red);
                Part(.09f,.938f,0,.41f,.254f,.25f,Tile);
                Part(.09f,.94f,0,.305f,.074f,.261f,Gold);
            }else{
                Part(.24f,1.034f,0,.111f,.48f,.11f,Tile);
                Part(.24f,1.32f,0,.17f,.12f,.17f,Red);
            }
        }
        s.ring=Ring(s.p,kind==Errand.Relay?.93f:.66f,Gold,0);
    }
    void Turn(Transform person,Vector3 direction,float dt){
        if(direction.sqrMagnitude>.001f)
            person.rotation=Quaternion.RotateTowards(person.rotation,Quaternion.LookRotation(direction),dt*317);
    }
    void ResidentTick(Resident r,float dt){
        var site=r.site;
        var t=site.obj.transform;
        var current=site.p;
        var delta=Flat(pos-current);
        if(!site.obj.activeSelf)return;
        if(delta.sqrMagnitude>40*40){if(r.helped)site.obj.SetActive(false);return;}
        if((r.scan-=dt)<=0&&!r.helped){
            r.scan=.18f;
            var threat=Closest(current,7.4f);
            r.danger=threat!=null;
            if(r.danger){
                r.panic=2.3f;
                float Cover(Vector3 p)=>Flat(p-threat.pos).magnitude+(Clear(threat.pos,p)?0:8);
                r.goal=Cover(r.a)>Cover(r.b)?r.a:r.b;
            }
        }
        r.idle+=dt*(5.2f+.18f*site.id);
        int clip=Civilian56.Idle;
        float phase=r.idle;
        bool rush=false,move=false;
        if(r.helped){
            if(r.thanks>0){r.thanks-=dt;clip=Civilian56.Nod;phase=Clamp((1.12f-r.thanks)*21,0,23);}
            else{
                if(!r.leaving){
                    r.leaving=true;
                    float far=-1;
                    for(int i=0;i<12;i++){
                        var end=Lane(current,Quaternion.Euler(0,i*30,0)*Vector3.forward,15);
                        float score=(end-current).magnitude+Flat(end-pos).magnitude;
                        if(score>far){far=score;r.goal=end;}
                    }
                }
                rush=move=(r.goal-current).sqrMagnitude>.02f;
                if(delta.sqrMagnitude>14*14&&!move){site.obj.SetActive(false);return;}
                if(!move){clip=Civilian56.Look;phase=r.idle;}
            }
        }else if(r.danger||r.panic>0){
            r.panic=Max(0,r.panic-dt);
            rush=move=(r.goal-current).sqrMagnitude>.032f;
            if(!move)clip=Civilian56.Hide;
        }else if(delta.sqrMagnitude<2.35f*2.35f&&Clear(current,pos)){
            Turn(t,delta,dt);
        }else if(site.type==7&&delta.sqrMagnitude<9*9&&Repeat(r.idle,25)<8&&Clear(current,pos)){
            Turn(t,delta,dt);clip=Civilian56.Wave;phase=r.idle*3;
        }else if((r.wait-=dt)>0){
            clip=Civilian56.Look;
        }else if((current-r.goal).sqrMagnitude<.02f){
            r.atB=!r.atB;r.goal=r.atB?r.b:r.a;r.wait=1.3f+(float)nights.NextDouble()*2.9f;
        }else move=true;
        if(move){
            var dir=(r.goal-current).normalized;Turn(t,dir,dt);
            float speed=(rush?3.63f:r.pace)*Clamp01(Vector3.Dot(t.forward,dir)*1.24f);
            var to=Vector3.MoveTowards(current,r.goal,speed*dt);
            float travel=(to-current).magnitude;
            if(travel>.0001f){
                site.p=to;t.position=to+Vector3.up*.056f;
                clip=rush?Civilian56.Run:Civilian56.Walk;
                r.phase=Repeat(r.phase+travel/(rush?Civilian56.Escape:Civilian56.Pace),1);
                phase=r.phase*24;
            }
        }
        ApplyPose(site.obj,r.motion.Sample(clip,phase,24,dt,rush?.119f:.22f));
    }
    bool Unsafe(Incident c)=>Closest(c.site.p,7.4f)!=null;
    string Hint(Site s){
        if(s.type==1&&Callback)return Together?"Ответить себе":"Линия 00";
        if(s.type==2)return s.id==2?"Осмотреть камеру 12":(flags&(1<<s.id))!=0?"Читать журнал":"Подать питание";
        if(s.type==16)return "Забрать аптечку";
        if(s.type==15)return "Портовый резерв";
        if(s.type==14)return s.id==0?"Забрать бинты":"Забрать тетрадь";
        if(s.type==13)return "Настроить приёмник";
        if(s.type==12)return s.id>=7?(jam>0?"Помехи":"Поймай импульс"):s.id==6&&Paper(3)?"Привязать журавля":paperNames[s.id];
        if(s.type==9)return "Прочитать записку";
        if(s.type==10)return Clues[s.id];
        if(s.type==11)return "Обыскать багаж";
        if(s.type==8)return "Спросить о районе";
        if(s.type!=7)return actions[s.type];
        var c=calls[s.id];
        switch(c.kind){
            case Errand.Rescue:return Unsafe(c)?"Отгони врагов":"Показать выход";
            case Errand.Medicine:return "Взять лекарства";
            case Errand.Radio:return "Передать координаты";
            case Errand.Power:return !c.started?"Снять блокировку":Unsafe(c)?"Зачисти улицу":"Запустить генератор";
            default:return "Старт   /   5 ворот";
        }
    }
    void Reward(Incident c,int amount,int kits=0){
        if(c.site.done)return;
        resolved|=1<<c.id;completedCalls++;souls+=amount;meds+=kits;
        if(c.walker!=null){
            c.site.done=true;c.walker.helped=true;c.walker.thanks=1.12f;helpedCount++;
        }else Finish(c.site);
        if(c.kind==Errand.Power)hp=Min(baseHealth,hp+35);
        if(near==c.site)near=null;
        if(focusCall==c)focusCall=null;
        Sound("seal",.27f);
        Tell((c.walker!=null?"Пассажир спасён":incidentNames[(int)c.kind])+"    /    +"+amount+" душ"+(kits>0?"   •   аптечка":c.kind==Errand.Power?"   •   +35 ОЗ":""));
    }
    void Gate(Incident c,Vector3 point){
        c.site.p=point;c.site.obj.transform.position=point;
        // Ring() uses absolute coordinates with a zero transform.
        c.site.ring.transform.position=point-new Vector3(0,0,16);
        c.site.ring.GetComponent<LineRenderer>().useWorldSpace=false;
    }
    void Respond(Incident c){
        if(c.site.done)return;
        switch(c.kind){
            case Errand.Rescue:
                if(Unsafe(c)){Tell("Сначала отгони врагов от прохожего.");return;}
                Reward(c,55,1);return;
            case Errand.Medicine:Reward(c,25,1);return;
            case Errand.Relay:
                if(c.started)return;
                c.started=true;c.gate=0;c.left=15;energy=MaxEnergy;
                Gate(c,c.path[0]);Sound("click");near=null;return;
            case Errand.Power:
                if(c.started){
                    if(c.progress>=3&&!Unsafe(c))Reward(c,60);
                    else Tell("Дождись запуска и зачисти улицу.");
                    return;
                }
                break;
            case Errand.Radio:if(c.started)return;break;
        }
        // Only a deliberate noisy interaction can break the peace in a cleared block.
        c.started=true;c.progress=0;near=null;Sound(c.kind==Errand.Power?"alarm":"phone",.19f);
        Reinforce(c.site.p,8.5f,0);spawnIn=Max(spawnIn,13);
    }
    void StepCall(Incident c,float dt){
        if(c.site.done)return;
        float d=Flat(pos-c.site.p).magnitude;
        bool visible=d<14&&Clear(pos,c.site.p);
        if(!c.seen&&visible){
            c.seen=true;
            if(c.kind!=Errand.Rescue)Sound("click",.135f);
        }
        if(!c.seen)return;
        if(c.kind==Errand.Relay&&c.started){
            c.left-=dt;
            if(c.left<=0){
                c.started=false;Gate(c,new Vector3(0,0,16));Tell("Время вышло. У старта можно попробовать ещё раз.");return;
            }
            if(d<=1.05f&&Clear(pos,c.site.p)){
                if(++c.gate==5){Reward(c,c.left>=4?110:80);return;}
                Gate(c,c.path[c.gate]);Sound("spark",.17f);
            }
        }
        if(c.kind==Errand.Medicine&&(c.left-=dt)<=0){
            Finish(c.site);resolved|=1<<c.id;
            if(d<15)Tell("Лёд растаял. Лекарства испортились.");
            return;
        }
        if(c.started&&c.kind==Errand.Radio){
            c.progress=Max(0,c.progress+(visible&&d<4?dt:-dt*.5f));
            if(c.progress>=6){Reward(c,70);return;}
        }
        if(c.started&&c.kind==Errand.Power)c.progress=Min(3,c.progress+dt);
        if(focusCall!=null&&focusCall.started&&focusCall.kind==Errand.Relay)return;
        if((visible&&d<10)||(c.started&&c.kind==Errand.Relay)){
            if(focusCall==null||c.started||!focusCall.started&&d<Flat(pos-focusCall.site.p).magnitude)
                focusCall=c;
        }
    }
    void Neighbourhood(float dt){
        focusCall=null;
        foreach(var r in people)ResidentTick(r,dt);
        foreach(var c in calls)StepCall(c,dt);
    }
    void DrawCall(){
        var c=focusCall;
        if(depot||c==null||c.site.done||Hunting||near!=null&&near!=c.site)return;
        float d=Flat(pos-c.site.p).magnitude;
        string label=incidentNames[(int)c.kind],text="";
        float meter=0;
        if(c.kind==Errand.Rescue){
            if(Unsafe(c))text="Отгони врагов";
            else if(d>2.2f)text="Покажи путь из квартала";
            else return;
        }else if(c.kind==Errand.Relay){
            text=c.started?"Ворота "+(c.gate+1)+" / 5    •    "+c.left.ToString("F1")+" с":"Пять ворот за 15 секунд";
            if(c.started)meter=c.left/15;
        }else if(c.kind==Errand.Medicine){
            text="Забери лекарства    •    "+CeilToInt(c.left)+" с";meter=c.left/35;
        }else if(c.kind==Errand.Radio){
            text=c.started?(d<4&&Clear(pos,c.site.p)?"Держись рядом   "+FloorToInt(c.progress/6*100)+"%":"Вернись в радиус 4 м"):"Нужен оператор";meter=c.progress/6;
        }else{
            text=c.started?(c.progress<3?"Разогрев":Unsafe(c)?"Отгони врагов":"Можно запустить"):"Будет шумно";meter=c.progress/3;
        }
        Panel(379,27,522,54,true);
        TextAt(label+"   /   "+text+"   •   "+CeilToInt(d)+" м",396,40,17,Cream,488);
        if(meter>0)RectInk(384,77,505*Clamp01(meter),3,Jade);
        var point=cam.WorldToViewportPoint(c.site.p+Vector3.up*(c.walker!=null?2.16f:1.55f));
        if(point.z>0&&point.x>.08f&&point.x<.92f&&point.y<.85f){
            float scale=GUI.matrix.m00;
            float x=640+(point.x-.5f)*Screen.width/scale,y=360-(point.y-.5f)*Screen.height/scale;
            RectInk(x-5,y-5,10,10,Ink);RectInk(x-3,y-3,6,6,Jade);
        }
    }
}
