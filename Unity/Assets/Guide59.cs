using System.Collections.Generic;
using UnityEngine;
using static UnityEngine.Mathf;

public partial class Night52 {
    readonly List<Site> choices=new List<Site>(12);
    Site lockedSite;
    int Track=-1;
    float helpLeft;
    bool showRadar=true;
    string aimName;
    Vector3 aimAt;
    bool hasGoal;
    void BeginGuide(){
        choices.Clear();lockedSite=near=null;
        Track=-1;helpLeft=0;hasGoal=false;
    }
    void ChooseInteraction(int wheel){
        if(choices.Count==0||cameraOn||depot){near=lockedSite=null;return;}
        choices.Sort((a,b)=>(a.obj.transform.position-pos).sqrMagnitude.CompareTo((b.obj.transform.position-pos).sqrMagnitude));
        if(!choices.Contains(lockedSite))lockedSite=null;
        Site first=choices[0];
        if(lockedSite!=null)first=lockedSite;
        else if(near!=null&&choices.Contains(near)&&(near.obj.transform.position-pos).magnitude<(first.obj.transform.position-pos).magnitude+.1f)first=near;
        if(wheel!=0&&choices.Count>1){
            first=lockedSite=choices[(choices.IndexOf(first)+wheel+choices.Count)%choices.Count];Sound("click",.08f);
        }
        near=first;
    }
    void ActionPrompt(){
        if(near==null||near.done)return;
        bool several=choices.Count>1;
        float w=several?450:330,x=640-w*.5f;
        Panel(x,578,w,45,true);
        Heading("E",x+16,585,17,Gold);
        TextAt(Hint(near),x+47,585,17,Cream,265);
        if(several)TextAt("Колесо   "+(choices.IndexOf(near)+1)+" / "+choices.Count,x+316,586,15,Jade,125);
    }
    bool PointAt(int type,int id,string name){
        Site site=null;
        foreach(var s in nodes){
            if(s.type!=type||s.done||id>=0&&s.id!=id)continue;
            if(type==1&&!PhoneLive(s.id)||type==2&&id<0&&(s.id==2||(flags&(1<<s.id))!=0))continue;
            if(site==null||(s.p-pos).sqrMagnitude<(site.p-pos).sqrMagnitude)site=s;
        }
        if(site==null)return false;
        aimAt=site.p;aimName=name;return true;
    }
    bool GuideGoal(){
        switch(Track){
            case 4:return PointAt(1,-1,Callback?"Линия 00":"Телефон");
            case 5:
                for(int i=0;i<3;i++)if(!photos[i]){aimAt=angles[i];aimName="F    "+subject[i];return true;}
                return false;
            case 6:return PointAt(6,0,"Записка");
            case 7:
                if(Paper(3))return PointAt(12,6,"Последний журавль");
                for(int i=0;i<4;i++)if(!Paper(i)&&PointAt(12,i,"Письма Мио"))return true;
                return false;
            case 8:return PointAt(12,7,"Реле 01")||PointAt(12,8,"Реле 02")||PointAt(12,9,"Реле 03");
            case 9:return PointAt(9,-1,"История")||PointAt(10,-1,"Находка");
            case 10:case 11:
                int iJob=Track-10;
                if(errands[iJob]==3)return false;
                return errands[iJob]==1?PointAt(14,iJob,iJob==0?"Бинты":"Тетрадь"):PointAt(4,iJob+1,iJob==0?"Ая":"Исао");
            case 12:return courier!=4&&PointAt(4,courier%3,route[courier].Split('/')[0].Trim());
            case 13:return PointAt(7,-1,"Сигнал");
            case 14:return !bellRelic&&EastGoal();
            case 2:return (flags&4)==0&&PointAt(2,2,"Камера 12");
        }
        if((flags&3)!=3)return PointAt(2,-1,"Питание порта");
        if((flags&8)==0){aimAt=new Vector3(-66,0,12);aimName="Смотритель";return true;}
        if(kills<6){aimName="Зачистка   "+kills+" / 6";aimAt=pos;return true;}
        return PointAt(5,0,"Депо");
    }
    bool EastGoal(){aimAt=new Vector3(76,0,68);aimName="Утопленник";return true;}
    void TrackGoal(int index){
        Track=index;hasGoal=GuideGoal();
        if(!hasGoal){Track=-1;Tell("Цель выполнена");return;}
        SetPin(aimAt,aimName);helpLeft=5;showTasks=false;Sound("click");
    }
    void GuideTick(float dt){
        if(depot)return;
        helpLeft=Max(0,helpLeft-dt);
        if(Key(KeyCode.F4))showRadar=!showRadar;
        if(Key(KeyCode.F1)){
            if(Track<0)Track=0;
            TrackGoal(Track);
        }
        if(Track<0)return;
        if(!GuideGoal()){Track=-1;pinOn=hasGoal=false;return;}
        pinTitle=aimName;pinAt=Flat(aimAt);pinOn=(Flat(pos)-pinAt).sqrMagnitude>2.25f;
    }
    void GuideHud(){
        if(helpLeft<=0||depot||!hasGoal||signalTime>0||near!=null)return;
        string advice=Track==4&&Callback?"Включи эхо на 4 и ответь себе":Track==5?"Удерживай F и отпусти для снимка":Track==2?"Код указан в журналах двух смен":Track==0?Objective():"Подойди к метке и нажми E";
        Panel(357,494,566,52,true);
        Heading(aimName,375,506,17,Gold,178);TextAt(advice,565,507,16,White,345);
    }
}

public partial class Night52 {
    int zoom59;
    bool bookHeld;
    Vector2 mapCenter;
    float Scale59=>zoom59==0?3.48f:zoom59==1?6.6f:11.2f;
    void Pan59(float dt){
        if(Key(KeyCode.F4))showRadar=!showRadar;
        if(Key(KeyCode.Tab))showTasks=!showTasks;
        if(showTasks)return;
        float wheel=Input.mouseScrollDelta.y;
        int direction=wheel>0||Key(KeyCode.Equals)||Key(KeyCode.KeypadPlus)?1:wheel<0||Key(KeyCode.Minus)||Key(KeyCode.KeypadMinus)?-1:0;
        if(zoom59==0||Key(KeyCode.Space))mapCenter=new Vector2(pos.x,pos.z);
        zoom59=Clamp(zoom59+direction,0,2);
        var move=new Vector2(Input.GetAxisRaw("Horizontal"),Input.GetAxisRaw("Vertical"));
        mapCenter+=move.normalized*dt*365/Scale59;
        mapCenter.x=Clamp(mapCenter.x,-88,91);mapCenter.y=Clamp(mapCenter.y,-34,86);
    }
    void VenueLabels(float left,float bottom,float factor){
        bool details=Input.GetKey(KeyCode.LeftShift)||Input.GetKey(KeyCode.RightShift);
        void SignAt(Vector3 p,string label,Color col,int side){
            float x=left+p.x*factor,y=bottom-p.z*factor;
            float offset=side==0?0:side*(zoom59==0?62:42);
            float width=Min(138,16+label.Length*8.2f);
            float cx=x+offset+side*width*.5f;
            if(side!=0)RectInk(Min(x,x+offset),y,Abs(offset),1,col);
            CutPanel(cx-width*.5f,y-11,width,22,Ink);
            TextAt(label,cx-width*.5f+6,y-11,13,col,width-10);
        }
        if(!details){
            SignAt(new Vector3(-65,0,35),"ЗАПАДНЫЙ ПОРТ",Muted,0);
            SignAt(new Vector3(69,0,57),"ВОСТОЧНЫЙ КАНАЛ",Muted,0);
            SignAt(new Vector3(40,0,33),"БОЛЬНИЦА",Jade,0);
            SignAt(new Vector3(0,0,-29),"ЮЖНЫЙ ХРАМ",Muted,0);
            SignAt(new Vector3(-34,0,31),"РЫНОК",Muted,0);
        }
        SignAt(new Vector3(-11,0,23),"АПТЕКА",Jade,-1);
        if(details||zoom59==2)for(int j=0;j<shops.Length;j++){
            SignAt(shops[j],Venues[j],Own(j)?Jade:Cream,shops[j].x<0?-1:1);
        }
    }
    void AddFirstAid(){
        Vector3[] places={new Vector3(12.29f,.806f,-25.25f),new Vector3(-13,.226f,-24.3f),new Vector3(42,.226f,18.45f)};
        foreach(var p in places){
            var root=new GameObject("Полевая аптечка");var t=root.transform;t.position=p;
            Detail(t,Vector3.zero,new Vector3(.53f,.37f,.31f),Red);
            Detail(t,Vector3.up*.21f,new Vector3(.22f,.067f,.046f),Ink);
            Detail(t,Vector3.zero,new Vector3(.24f,.066f,.32f),Cream);
            Detail(t,Vector3.zero,new Vector3(.066f,.24f,.32f),Cream);
            nodes.Add(new Site{type=16,p=p,obj=root});temporary.Add(root);
        }
    }
}

public partial class Night52 {
    bool coach=true;
    int seenLesson;
    Rect enemyFrame;
    bool StageLesson(){
        if(!coach||(seenLesson&(1<<hero))!=0||kills!=0||mobs.Count!=0||flags!=0||Indoors(pos)||pos.y>.4f||Abs(pos.x)>20)return false;
        foreach(float reach in new[]{11f,12.5f,10.6f})foreach(float turn in new[]{8f,0f,-9f,18f,-18f}){
            var v=Flat(pos)+Quaternion.Euler(0,yaw+turn,0)*Vector3.forward*reach;
            if(Abs(v.x)>20||v.z< -29||v.z>51||Physics.CheckSphere(v+Vector3.up,.46f,1)||!Clear(pos,v))continue;
            var at=cam.WorldToViewportPoint(v+Vector3.up*1.18f);
            if(at.z<=0||at.x<.11f||at.x>.89f||at.y<.24f||at.y>.86f||Physics.Linecast(cam.transform.position,v+Vector3.up*1.18f,1))continue;
            Spawn(0,v);spawnIn=4.8f;return true;
        }
        return false;
    }
    void FirstContact(){
        if(page!=Page.Play||depot||Hunting||mapHeld||cameraOn||!coach||(seenLesson&(1<<hero))!=0||hp<=0||carrying)return;
        foreach(var m in mobs){
            if(m.big||m.hp<=0||(m.pos-pos).sqrMagnitude>256)continue;
            var chest=m.pos+Vector3.up*1.18f;
            Vector3 at=cam.WorldToViewportPoint(chest);
            if(at.z<=0||at.x<.05f||at.x>.95f||at.y<.21f||at.y>.9f||Physics.Linecast(cam.transform.position,chest,1)||!Clear(pos,m.pos))continue;
            float k=Min(Screen.width/1280f,Screen.height/720f);
            float x=640+(at.x-.5f)*Screen.width/k,y=360-(at.y-.5f)*Screen.height/k;
            float h=Clamp(24+(cam.WorldToViewportPoint(m.pos+Vector3.up*1.9f).y-cam.WorldToViewportPoint(m.pos).y)*Screen.height/k,68,380);
            float w=Clamp(h*.52f,54,198);
            enemyFrame=new Rect(x-w/2,Clamp(y-.4f*h,45,675-h),w,h);
            seenLesson|=1<<hero;OpenText(-6);return;
        }
    }
    void LessonCard(){
        Rect r=enemyFrame;
        float x=r.center.x>640?63:708;
        RectInk(r.x,r.y,r.width,2,Gold);RectInk(r.x,r.yMax,r.width,2,Gold);
        for(int i=0;i<2;i++){
            RectInk(r.x+i*(r.width-2),r.y,2,14,Gold);
            RectInk(r.x+i*(r.width-2),r.yMax-14,2,14,Gold);
        }
        Panel(x,165,510,385);
        Heading(Names[hero].ToUpper()+"    /    ПЕРВЫЙ КОНТАКТ",x+28,190,20,Accent,450);
        string[] labels=hero==2?new[]{"ПКМ","ЛКМ","V"}:new[]{"ПКМ","ЛКМ",hero==0?"R":"Tab"};
        string[] lines=hero==2?new[]{"Нажми перед ударом для парирования.","Серия ударов. После блока жми для ответа.","Раскол пробивает стойкость."}:
            hero==1?new[]{"Удерживай, чтобы прицелиться.",shortGun?"Веер помечает врагов в радиусе 9 м.":"Веди луч за целью. Z замкнёт цепь.","Сменить луч на веер и обратно."}:
            new[]{"Удерживай, чтобы прицелиться.",shortGun?"Обрез сильнее на ближней дистанции.":"Стреляй в голову для усиленного урона.","Перезаряжайся в укрытии."};
        for(int i=0;i<3;i++){
            int y=267+i*52;
            CutPanel(x+27,y,61,33,Tile);Heading(labels[i],x+37,y+3,16,Gold,46);
            TextAt(lines[i],x+102,y+3,17,White,379);
        }
        if(Button("Enter    Продолжить",x+28,444,235,true))CloseText();
        if(Button("K    Без подсказок",x+275,444,207)){coach=false;CloseText();}
        TextAt("Время остановлено    •    ПКМ    Вернуться в бой",x+28,507,14,Muted,455);
    }
}
