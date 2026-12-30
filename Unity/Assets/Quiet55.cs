using System.Collections.Generic;
using UnityEngine;
using static UnityEngine.Mathf;

public partial class Night52 {
    // Stamp cleared neighbourhoods in world space. No grid boundary to farm by
    // taking one step back and forth. Only play time counts, never menu time.
    struct Visit { public Vector3 point; public float until; }
    readonly List<Visit> visited=new List<Visit>();
    void RememberArea(Vector3 at){
        visited.Add(new Visit{point=Flat(at),until=clock+75});
    }
    void Patrols(float dt){
        if(stasis>0||Hunting||(spawnIn-=dt)>0)return;
        spawnIn=2;
        Vector3 here=Flat(pos);
        bool quiet=false;
        for(int i=visited.Count-1;i>=0;i--){
            float dist=(here-visited[i].point).sqrMagnitude;
            if(dist<18*18){quiet=true;continue;}
            if(clock>=visited[i].until)visited.RemoveAt(i);
        }
        if(quiet||Indoors(pos)||StageLesson())return;
        foreach(var m in mobs)if(m.hp>0&&(m.pos-here).sqrMagnitude<15*15)return;
        // A patrol waits at the next intersection. Don't generate groups in
        // small rooms or fill up the cleared block behind the player.
        int wanted=Level>=5?3:2;
        int start=mobs.Count;
        for(int i=0;i<24&&mobs.Count-start<wanted;i++){
            int side=i%2==0?1:-1;
            var at=here+Quaternion.Euler(0,yaw+side*(i/2)*7,0)*Vector3.forward*(i%2==0?15.6f:13.6f);
            if(at.x< -83||at.x>88||at.z< -31||at.z>83||at.x>67&&at.z<17)continue;
            if(Physics.CheckSphere(at+Vector3.up*.72f,.42f,1)||!Clear(pos,at))continue;
            bool reserved=false;
            foreach(var s in nodes)if(!s.done&&s.type>=4&&s.type!=8&&(at-s.p).sqrMagnitude<5*5)reserved=true;
            foreach(var v in visited)if((at-v.point).sqrMagnitude<12*12)reserved=true;
            if(reserved||mobs.Exists(m=>m.hp>0&&(m.pos-at).sqrMagnitude<3*3))continue;
            if(mobs.FindAll(m=>!m.big&&m.hp>0).Count>=Cap)break;
            Spawn(rng.Next(3),at);
        }
        if(mobs.Count>start){RememberArea(here);spawnIn=10;}
    }
    bool Unaware(Mob m,float distance,float dt,Vector3 target){
        if(m.big||m==huntTarget||target!=pos)return false;
        if(m.hurt>0)m.alert=5;
        if(distance<(m.alert>0?16:9)&&Clear(m.pos,pos))m.alert=3;
        else m.alert=Max(0,m.alert-dt);
        if(m.alert>0)return false;
        m.wind=0;Pose(m.obj,0,clock*9,24);return true;
    }
    static readonly string[] Titles={"У перехода","Багажная бирка № 17","Дежурный по станции","Обратная сторона билета"};
    static readonly string[][] Lines={
        new[]{"Если читаешь это, я на причале.","Оба зелёных щитка в западном порту обесточены.","Включи их по очереди. И не стой под фонарём.","Смотритель видит свет из своей будки."},
        new[]{"Мама повязала на ручку красную ленту.","Говорит, на вокзале все чемоданы одинаковые.","В окне электрички я увидела наш. С такой же лентой.","А этот всё ещё стоит рядом со мной."},
        new[]{"03:12   Девочка попросила вернуть ей чемодан.","03:15   Выдал по бирке. Номер семнадцать.","03:17   Поезд ушёл.","03:12   Девочка попросила вернуть ей чемодан."},
        new[]{"Я больше не сяду в этот поезд.","Сняла красную ленту и привязала её к перилам.","Если завтра на ручке снова будет лента,","значит, я всё-таки села."}
    };
    int pagesFound,sheet;
    string conversation;
    Page previous;
    void OpenText(int id,string line=null){
        previous=page;Time.timeScale=0;sheet=id;conversation=line;Menu(Page.Read);
    }
    void CloseText(){
        Time.timeScale=1;Menu(previous);
        if(previous==Page.Play){
            safe=Max(safe,1.35f);spawnIn=Max(spawnIn,8);
            foreach(var m in mobs)if(!m.big&&m!=huntTarget&&m.wind>0){m.wind=0;m.delay=Max(m.delay,1.2f);}
        }
    }
    void DrawText(){
        RectInk(0,0,1280,720,new Color(.016f,.035f,.055f,.67f));
        Panel(255,123,770,458);
        Heading(sheet==-3?"КИСАРАГИ    /    ПИСЬМА МИО":conversation==null?"КИСАРАГИ    /    НАЙДЕННЫЕ ЗАПИСКИ":"КИСАРАГИ    /    РАЗГОВОР",295,148,18,Accent);
        TextAt("ПАУЗА    II",885,148,16,Jade);
        Heading(sheet==-3?"Письма Мио":conversation==null?Titles[sheet]:"На линии",295,218,29,White);
        if(conversation==null){
            for(int j=0;j<Lines[sheet].Length;j++)TextAt(Lines[sheet][j],296,289+42*j,20,White,687);
        }else{
            int sep=conversation.IndexOf("   /   ");
            if(sep>0){TextAt(conversation.Substring(0,sep),296,291,22,Gold);
                type.wordWrap=true;type.fontSize=21;type.normal.textColor=White;
                GUI.Label(new Rect(296,339,684,122),conversation.Substring(sep+7),type);type.wordWrap=false;}
            else TextAt(conversation,296,300,21,White,684);
        }
        RectInk(296,469,680,1,Tile);
        TextAt(previous==Page.Bag?"Инвентарь":"Время остановлено",296,507,16,Muted);
        if(Button("E   /   Закрыть",748,491,230,true))CloseText();
    }
    void Journal(){
        int n=0;
        for(int j=0;j<Titles.Length;j++){
            if((pagesFound&(1<<j))==0)continue;
            if(Button(Titles[j],655,517+n*27,397,false,25))OpenText(j);
            n++;
        }
    }
}
