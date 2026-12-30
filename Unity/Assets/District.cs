using System.Collections.Generic;
using UnityEngine;
using static UnityEngine.Mathf;

public partial class Night52 {
    sealed class Site {
        public int type,id;
        public Vector3 p;
        public GameObject obj,ring;
        public float fuse=-1;
        public bool done;
    }
    readonly List<Site> nodes=new List<Site>();
    readonly HashSet<int> looted=new HashSet<int>();
    readonly string[] actions={"Забрать","Снять трубку","Подать питание","Отключить","Поговорить","Войти в депо","Прочитать записку"};
    bool west,east,read;
    Site near;
    float sample;
    void Populate(){
        west=east=cameraOn=false;read=(pagesFound&1)!=0;courier=0;near=null;
        for(int i=0;i<5;i++)for(int j=0;j<arc.stops[i].Length;j++){
            if(i==0&&looted.Contains(j))continue;
            AddSite(i,j,arc.stops[i][j]);
        }
        AddSite(5,0,new Vector3(0,0,60));
        for(int j=0;j<Street55.Pages.Length;j++)if((pagesFound&(1<<j))==0)AddSite(6,j,Street55.Pages[j]);
    }
    GameObject Detail(Transform parent,Vector3 offset,Vector3 scale,Color color){
        var o=GameObject.CreatePrimitive(PrimitiveType.Cube);
        o.layer=2;
        var box=o.GetComponent<Collider>();box.enabled=false;Destroy(box);
        o.transform.SetParent(parent,false);o.transform.localScale=scale;o.transform.localPosition=offset;
        o.GetComponent<Renderer>().sharedMaterial=Signal(color);return o;
    }
    void SiteProp(Site s,Vector3 p){
        var root=s.obj=new GameObject(actions[s.type]);root.transform.position=p;
        void Part(float x,float y,float z,float w,float h,float d,Color c)=>Detail(root.transform,new Vector3(x,y,z),new Vector3(w,h,d),c);
        var metal=new Color(.18f,.24f,.27f);
        switch(s.type){
        case 0:
            Part(0,.255f,0,.79f,.39f,.48f,metal);Part(0,.47f,0,.83f,.09f,.52f,Ink);
            foreach(float x in new[]{-.29f,.29f})Part(x,.29f,0,.055f,.45f,.535f,Gold);
            Part(0,.42f,0,.13f,.145f,.56f,Jade);break;
        case 1:
            Part(0,.95f,0,.30f,.11f,.29f,Ink);
            Part(0,1.26f,0,.38f,.51f,.28f,new Color(.12f,.29f,.22f));
            foreach(int side in new[]{-1,1}){
                Part(0,1.36f,.15f*side,.22f,.09f,.02f,Jade);
                Part(-.18f,1.23f,.16f*side,.062f,.32f,.065f,Ink);
                for(int j=0;j<3;j++)Part(0,1.27f-j*.06f,.15f*side,.18f,.026f,.024f,Cream);
            }
            break;
        case 2:case 3:
            Part(0,.53f,0,.56f,.98f,.3f,metal);
            Part(0,1.04f,0,.62f,.08f,.36f,s.type==2?Jade:Gold);
            foreach(int side in new[]{-1,1}){
                Part(0,.69f,.155f*side,.46f,.48f,.026f,Ink);
                Part(0,.78f,.18f*side,.29f,.068f,.03f,s.type==2?Jade:Gold);
                Part(0,.57f,.19f*side,.21f,.09f,.1f,Red);
                for(int j=0;j<3;j++)Part(0,.16f+j*.07f,.16f*side,.35f,.036f,.02f,Ink);
            }
            break;
        case 5:Part(0,2.45f,0,2,.19f,.32f,Ink);Part(0,2.34f,0,1.6f,.035f,.34f,Jade);break;
        case 6:
            Part(0,.07f,0,.42f,.018f,.32f,Cream);
            for(int j=0;j<4;j++)Part(-.02f,.082f,.08f-j*.044f,.30f-j*.019f,.004f,.01f,Ink);
            Part(.14f,.083f,-.11f,.065f,.005f,.053f,Red);root.transform.rotation=Quaternion.Euler(0,23,0);break;
        }
    }
    void AddSite(int type,int id,Vector3 p){
        var s=new Site{type=type,id=id,p=Flat(p)};
        if(type>=9)StoryMarker(s,p);
        else if(type==4){
            s.obj=arc.cast[9+id%3].Spawn("Житель");s.obj.transform.position=p;
        }else{
            SiteProp(s,type==3?s.p+Vector3.left*2.35f:s.p);
            if(type==3){
                s.ring=Ring(s.p,1.95f,Red,0);
                for(int k=0;k<8;k++){
                    var pin=GameObject.CreatePrimitive(PrimitiveType.Cube);
                    pin.name="Сигнальный столбик";
                    pin.layer=2;
                    pin.GetComponent<Collider>().enabled=false;
                    Destroy(pin.GetComponent<Collider>());
                    pin.transform.SetParent(s.ring.transform,false);
                    pin.transform.position=s.p+Quaternion.Euler(0,45*k,0)*Vector3.forward*1.95f+Vector3.up*.29f;
                    pin.transform.localScale=new Vector3(.078f,.58f,.078f);
                    pin.GetComponent<Renderer>().sharedMaterial=Signal(Red);
                }
            }
        }
        nodes.Add(s);temporary.Add(s.obj);
    }
    void Finish(Site site){
        site.done=true;site.obj.SetActive(false);if(site.ring)site.ring.SetActive(false);
        if(near==site)near=null;
    }
    bool Reach(Site s){
        if(s.type==1&&!PhoneLive(s.id))return false;
        if(s.type==16)return (pos-s.p).sqrMagnitude<2.69f&&!Physics.Linecast(pos+Vector3.up,s.p+Vector3.up*.41f+Vector3.forward*.42f,1);
        if(s.type==15||s.type==13||s.type==14)return (pos-s.p).sqrMagnitude<4&&!Physics.Linecast(pos+Vector3.up*1.22f,s.p+Vector3.up*1.22f,1);
        if(s.type==12)return (s.p-pos).magnitude<1.86f&&Clear(pos,s.p);
        if(s.type>=9)return StoryReach(s);
        if(pos.y>2.65f)return false;
        Vector3 p=Flat(s.obj.transform.position);
        if(Flat(pos-p).magnitude>(s.type==3?1.65f:2.2f))return false;
        // A switch inside a cabinet can have that cabinet as its last hit.
        Vector3 goal=p+Vector3.up;
        return !Physics.Linecast(pos+Vector3.up,goal,out var hit,1)
               || ((s.type==1||s.type==2||s.type==5)&&hit.collider.bounds.Contains(goal));
    }
    void Interact(){
        if(near==null||near.done||!Reach(near))return;
        var s=near;
        if(s.type==16){meds++;Sound("click");Finish(s);Tell("Полевая аптечка    +1    /    H");return;}
        if(s.type==15){portStock|=1<<s.id;souls+=24;meds++;Sound("click");Finish(s);Tell("Портовый резерв   /   +1 аптечка   •   +24 души");return;}
        if(s.type==14){TakeErrand(s);return;}
        if(s.type==13){BeginRadio(s);return;}
        if(s.type==12){ReadPaper(s);return;}
        if(s.type>=9){TakeStory(s);return;}
        if(s.type==8){OpenText(-1,rumours[s.id]);return;}
        if(s.type==7){Respond(calls[s.id]);return;}
        switch(s.type){
            case 0:
                looted.Add(s.id);Tell(arc.rewards[s.id]);
                int add=new[]{25,0,0,0,0,15,0,0,20,0,0,0,0,0,20,0,0}[s.id];
                baseHealth+=add;hp=s.id==0?baseHealth:hp+add;
                if(looted.Count==3){charm59=true;Tell(arc.rewards[s.id]+"    /    Омамори    •    защита от смерти");}
                damage+=s.id==1?8:s.id==7?4:s.id==15?6:0;
                souls+=new[]{0,0,55,36,36,0,75,0,0,85,90,50,50,70,0,0,95}[s.id];break;
            case 1:Call03(s);return;
            case 2:Terminal(s);return;
            case 3:if(s.fuse>=0)return;souls+=35;Tell("Цепь разомкнута   /   +35 душ");break;
            case 4:
                if(Closest(s.p,6)!=null){Tell("Сначала отгони тех, кто за мной.");return;}
                Talk(s);return;
            case 5:
                if(kills<6||(flags&8)==0){Tell(Objective());return;}
                foreach(var m in mobs)Destroy(m.obj);
                mobs.Clear();foreach(var site in nodes)Finish(site);
                population.gameObject.SetActive(false);focusCall=null;
                if(echo)Destroy(echo);if(turret)Destroy(turret);
                carrying=false;battery.SetActive(false);zone.SetActive(false);if(plane)plane.SetActive(false);echoLife=0;near=lockedSite=null;choices.Clear();ClearStars();depot=true;Warp(new Vector3(80,0,-9.3f));Spawn(3,new Vector3(80,0,5));Tell("Машинист   /   Перепрыгивай ударную волну");return;
            case 6:pagesFound|=1<<s.id;read=(pagesFound&1)!=0;OpenText(s.id);break;
        }
        Sound("click");Finish(s);
    }
    string Objective(){
        if(depot)return "Машинист";
        if((flags&3)!=3)return "Запитай узлы западного порта   "+((flags&3)==0?"0":"1")+" / 2";
        if((flags&8)==0)return "Одолей Смотрителя у причала";
        if(kills<6)return "Зачисти путь к депо   "+kills+" / 6";
        return "Войди в северное депо";
    }
    void Arm(Site s){s.fuse=3.25f;Tell("Разряд за огнями безопасен    /    Врагам 110 урона, тебе 18");Reinforce(s.p,6.4f,1);Sound("alarm",.16f);}
    void PlayEcho(){
        if(echoLife>0){Burst();return;}
        if(echoWait>0)return;
        echoLife=4;echoIndex=0;anchor=null;
        foreach(var s in nodes)if(s.type==3&&!s.done&&Vector3.Distance(pos,s.p)<4.5f&&Clear(pos,s.p)){
            if(s.fuse<0)Arm(s);anchor=s.p;break;
        }
        recording=record.Count>0?record.ToArray():new[]{pos};
        echo=arc.cast[hero].Spawn("Эхо");echo.transform.position=anchor??recording[0];
        echo.transform.rotation=rig.rotation;Tint(echo,new Color(.25f,1.6f,1.6f));Sound("fork");
    }
    void Burst(){
        int n=Blast(echo.transform.position,new[]{3.7f,4,5.6f}[tape],new[]{72,28,16}[tape],new[]{.7f,1,3.5f}[tape]);
        if(tape==1)hp=Min(baseHealth,hp+Min(42,14*n));
        echoLife=0;echoWait=new[]{17,20,14}[tape]-(wins>=2?3:0)-(n>=2?5:0);
        if(n>=2)souls+=25;
        Destroy(echo);Sound("spark");
    }
    void UpdateWorld(float dt){
        if(depot)return;
        Grid(dt);Traffic(dt);jam-=dt;
        if(flight>0&&plane){
            flight-=dt;plane.transform.position+=Vector3.right*(11*dt);
            if(flight<=0)plane.SetActive(false);
        }
        if((sample-=dt)<=0){sample=.05f;record.Add(pos);if(record.Count>60)record.RemoveAt(0);}
        echoWait=Max(0,echoWait-dt);
        if(echoLife>0&&(stasis<=0||anchor==null)){
            echoIndex+=dt*20;echoLife-=dt;
            echo.transform.position=anchor??recording[Min(recording.Length-1,(int)echoIndex)];
            Pose(echo,anchor==null?32:0,clock*24,32);
            if(echoLife<=0)Burst();
        }
        if(!east&&Vector3.Distance(pos,new Vector3(76,0,68))<16){east=true;Spawn(5,new Vector3(76,0,68));Tell("Вода пошла вспять. Утопленник рядом.");}
        Neighbourhood(dt);
        Patrols(dt);
        choices.Clear();
        foreach(var s in nodes){
            if(s.done)continue;
            if(s.type==12&&(s.id==4||s.id==5))s.obj.SetActive(torch&&(pos-s.p).sqrMagnitude<36);
            if(s.type==8&&Closest(s.p,7.4f)!=null)continue;
            if(s.type==7){
                var c=calls[s.id];
                if(c.walker!=null&&c.walker.danger)continue;
                if(c.started&&(c.kind!=Errand.Power||c.progress<3))continue;
            }
            if(s.type==3){
                var dist=Flat(pos-s.p).magnitude;
                if(s.fuse<0&&dist<=1.95f&&pos.y<.36f)Arm(s);
                if(s.fuse>=0){
                    if(stasis<=0)s.fuse-=dt;
                    s.ring.GetComponent<LineRenderer>().sharedMaterial=Signal(Repeat(s.fuse,.42f)<.21f?Gold:Red);
                    if(s.fuse<=0){
                        if(Blast(s.p,1.95f,110,2,true)>0){wins++;souls+=90;Tell(wins==2?"Контактор   /   Откат эха −3 с":"Засада   /   +90 душ");}
                        if(dist<=1.95f&&pos.y<.36f)Hurt(18);
                        Finish(s);Sound("spark");
                    }
                    continue;
                }
            }
            if(Reach(s))choices.Add(s);
        }
        ChooseInteraction(0);
    }
}