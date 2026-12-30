using UnityEngine;
using static UnityEngine.Mathf;

public partial class Night52 {
    readonly string[] phoneName={"Перекрёсток","Крытый рынок","Больничный двор"};
    readonly string[] line03={
        "«Ты тоже слышишь поезд? Дозвонись до рынка и больницы. Только не называй своё имя».",
        "«Ставни закрыты. Снаружи стучит мой сын. Он уже час как дома со мной».",
        "«У нас в приёмном покое сорок три человека. У всех на браслетах написано твоё имя»."};
    readonly string[] line00={
        "«Я проверила часы на каждой платформе. Все встали в 03:17. Одни идут дальше. Они у тебя на руке».",
        "«Я слышу, как ты дышишь. Скажи, почему в трубке стало тихо за секунду до того, как ты замолчала?»",
        "«В вагоне никого. На стекле след от клинка. Изнутри. Когда двери откроются, не убирай меч»."};
    bool selfAnswered,extraFrame;
    int portStock;
    GameObject callbackLamp;
    Site firstPhone,locker;
    bool Callback=>phones==7&&!selfAnswered;
    int FrameCount=>phones!=7||freezeSpent?0:extraFrame?2:1;
    bool Together=>echoLife>0&&echo&&(echo.transform.position-firstPhone.p).sqrMagnitude<2.34f*2.34f;
    bool PhoneLive(int n)=>n==0?(phones==0||Callback):(phones&1)!=0&&(phones&(1<<n))==0;
    void UseFrame(){
        if(FrameCount==0||stasis>0)return;
        stasis=4;freezeSpent=!extraFrame;extraFrame=false;Sound("seal");
    }
    void InitPort(bool fresh){
        if(fresh)portStock=0;
        selfAnswered=extraFrame=false;
        firstPhone=nodes.Find(s=>s.type==1&&s.id==0);
        locker=nodes.Find(s=>s.type==2&&s.id==2);
        callbackLamp=Detail(firstPhone.obj.transform,Vector3.up*1.72f,new Vector3(.34f,.15f,.27f),Gold);
        callbackLamp.SetActive(false);
        for(int i=0;i<6;i++){
            if((portStock&(1<<i))!=0)continue;
            var at=new Vector3(-81+11.92f*(i%3),0,i<3?49.17f:-27.17f);
            var root=new GameObject("Портовый резерв");root.transform.position=at;
            var t=root.transform;
            Detail(t,Vector3.up*.56f,new Vector3(.15f,1.12f,.1f),Tile);
            Detail(t,Vector3.up*1.16f,new Vector3(.66f,.62f,.22f),Ink);
            Detail(t,Vector3.up*1.16f,new Vector3(.5f,.45f,.25f),Orange);
            Detail(t,Vector3.up*1.16f,new Vector3(.31f,.09f,.28f),Cream);
            Detail(t,Vector3.up*1.16f,new Vector3(.09f,.31f,.28f),Cream);
            nodes.Add(new Site{type=15,id=i,p=at,obj=root});temporary.Add(root);
        }
    }
    void Call03(Site s){
        if(!PhoneLive(s.id))return;
        Sound("phone");
        if(Callback){
            if(!Together){
                OpenText(-1,"Линия 00   /   «Мне нужны оба голоса. Останься у будки на три секунды. Включи эхо на 4 и сними трубку, пока вы обе здесь».");return;
            }
            selfAnswered=true;callbackLamp.SetActive(false);
            extraFrame=!freezeSpent;freezeSpent=false;
            OpenText(-1,"Линия 00    •    "+Names[hero]+"   /   "+line00[hero]+"    +1 заряд стоп-кадра.");
            Sound("fork");near=null;return;
        }
        phones|=1<<s.id;
        string hint=phones==7?"    Q останавливает время на 4 с. На перекрёстке снова звонит телефон.":"";
        OpenText(-1,"Линия 03    •    "+phoneName[s.id]+"   /   "+line03[s.id]+hint);
        if(Callback){callbackLamp.SetActive(true);SetPin(firstPhone.p,"Линия 00");}
        near=null;
    }
    void Terminal(Site s){
        if(s.id==2){
            if((flags&4)!=0){OpenText(-1,"Камера 12   /   Внутри остался только пустой конверт.");return;}
            if((flags&3)!=3){OpenText(-1,"Бюро находок   /   Сначала север, затем юг. Две половины кода записаны в журналах на щитках по обе стороны порта.");return;}
            OpenText(-5);return;
        }
        if((flags&(1<<s.id))==0){
            flags|=1<<s.id;souls+=55;Sound("click");
            if((flags&3)==3&&!west){
                west=true;Spawn(4,new Vector3(-66,0,12));Tell("Смотритель вышел на причал.");
            }
        }
        OpenText(-1,s.id==0?
            "01    •    Северная смена   /   «Снял первую часть кода с бирки. 17. Остальное знает южная смена. В камере 12 лежит то, что мы не успели вывезти».": 
            "02    •    Южная смена   /   «Хвост кода — 04. Если услышишь сирену, уходи с жёлтой полосы. Смотритель больше не узнаёт своих».");
    }
    void LockerAnswer(int n){
        if(page!=Page.Read||sheet!=-5||!Reach(locker)||(flags&7)!=3)return;
        sheet=-1;
        if(n!=1){conversation="Замок закрыт   /   Код не подошёл. Сверь журналы смен и попробуй ещё раз.";Sound("click");return;}
        flags|=4;souls+=90;meds+=2;Sound("fork");
        conversation="Камера 12    •    +90 душ    •    +2 аптечки   /   На обороте снимка написано «Мы встретились в порту в 03:17. Поезд к тому времени уже час как ушёл».";
    }
    void LockerScreen(){
        Backdrop();Panel(265,161,750,398);
        Stamp(303,187,Accent);Heading("БЮРО НАХОДОК    /    КАМЕРА 12",349,186,20,Cream);
        Heading("Север  →  Юг",304,266,30,Gold);
        TextAt("Введи код из двух журналов смены.",304,324,20,White);
        for(int i=0;i<3;i++){
            if(Button(new[]{"1     0417","2     1704","3     0317"}[i],304+226*i,386,208,false,58))LockerAnswer(i);
        }
        if(Button("Esc    Отойти",304,477,210,false,43))CloseText();
    }
}

public partial class Night52 {
    void CheckPort59(){
        void Verify(bool value,string label){if(!value)throw new System.Exception("Port59 / "+label);}
        void Approach(Site s){
            for(int j=0;j<16;j++){
                var spot=Flat(s.p)+Quaternion.Euler(0,22.5f*j,0)*Vector3.forward*1.41f;
                if(Physics.CheckSphere(spot+Vector3.up,.28f,1))continue;
                Warp(spot);Physics.SyncTransforms();
                if(Reach(s)){near=s;return;}
            }
            foreach(var b in arc.outlines)if(b.SqrDistance(s.p)<1)Debug.Log("Blocked by "+b);
            throw new System.Exception("No approach "+s.type+" "+s.id+" "+s.p);
        }
        Begin(true);
        foreach(var s in nodes)if(s.type==16){Approach(s);Interact();Interact();}
        Verify(meds==5,"first aid");meds=2;
        foreach(var s in nodes)if(s.type==15){Approach(s);Interact();Interact();}
        Verify(meds==8&&souls==144&&portStock==63,"port reserve");
        Begin(false);
        Verify(!nodes.Exists(s=>s.type==15),"stock after death");
        Begin(true);
        foreach(var s in nodes)if(s.type==2&&s.id!=2){
            Approach(s);Interact();Verify(page==Page.Read,"switch");CloseText();
            int paid=souls;Interact();CloseText();Verify(souls==paid,"switch paid twice");
        }
        Verify((flags&3)==3&&west&&mobs.FindAll(m=>m.kind==4).Count==1,"watchman");
        Approach(locker);Interact();LockerAnswer(0);CloseText();
        Verify((flags&4)==0,"wrong passcode");
        int bank=souls;Interact();LockerAnswer(1);LockerAnswer(1);CloseText();
        Verify((flags&4)!=0&&souls==bank+90&&meds==4,"locker");
        Begin(true);
        Verify(!PhoneLive(1)&&!PhoneLive(2),"locked lines");
        for(int i=0;i<3;i++){var s=nodes.Find(w=>w.type==1&&w.id==i);Approach(s);Interact();Verify(page==Page.Read,"call");CloseText();}
        Approach(firstPhone);Interact();CloseText();Verify(Callback,"early call");
        PlayEcho();Interact();CloseText();Verify(FrameCount==2&&!Callback,"line 00");
        UseFrame();UseFrame();Verify(FrameCount==1&&stasis==4,"freeze spam");
        stasis=0;UseFrame();Verify(FrameCount==0,"freeze 2");
        Begin(true);
        near=firstPhone;choices.Add(firstPhone);choices.Add(locker);ChooseInteraction(1);
        Verify(near==locker,"cycle");choices.Remove(locker);ChooseInteraction(0);Verify(near==firstPhone,"focus left");
        TrackGoal(4);Verify(pinOn&&pinAt==firstPhone.p,"phone map");
        souls=165;hp=10;energy=10;
        Verify(Upgrade59(0)&&Upgrade59(1)&&Upgrade59(2)&&!Upgrade59(3),"stat prices");
        Verify(hp==125&&energy==115&&Power==37,"stats");
        charm59=true;safe=0;Hurt(300);Verify(!charm59&&hp==38&&safe>0,"omamori");
        ammo=3;Swap59();ammo=1;fire=0;Swap59();Verify(ammo==3,"magazine");
        int before=souls;
        for(int i=0;i<4;i++)StorePhoto(i%3,new Texture2D(8,8));
        Verify(fullRoll&&souls==before+90,"photo roll reward");
        Debug.Log("FILM OK / 3 shots and one retake, +90 once");
        Debug.Log("PORT OK / 6 reserves, locker, 3 calls, echo, double freeze, focus, upgrades, charm, magazine");
        Begin(true);coach=true;seenLesson=0;
        cam.transform.SetPositionAndRotation(pos+new Vector3(0,1.32f,-2),Quaternion.identity);
        Spawn(0,pos+Vector3.forward*3);FirstContact();
        Verify(page==Page.Read&&sheet==-6&&Time.timeScale==0,"first encounter");
        CloseText();FirstContact();
        Verify(page==Page.Play&&Time.timeScale==1,"first encounter resume");coach=false;
        Debug.Log("CONTACT OK / pause and resume once");
        Select(2);Begin(true);
        cam.transform.SetPositionAndRotation(pos+new Vector3(0,1.32f,-2),Quaternion.identity);
        var target=Spawn(2,pos+Vector3.forward*1.84f);
        ThrowStars();ThrowStars();Verify(stars.Count==3,"shuriken volley");
        for(int i=0;i<18;i++)StarsTick(.05f);
        Verify(stars.Count==0&&target.hp<target.max,"projectiles");
        Begin(true);target=Spawn(2,pos+Vector3.forward*1.6f);
        guard=.11f;blocked=true;energy=65;Hurt(30,target);
        Verify(hp==100&&energy==80&&counterDelay>0&&target.hp==target.max,"deflect");
        Verify(StartCut(0)&&riposte,"riposte");
        CutTime(.1f);Verify(target.hp==target.max,"premature contact");
        slash=.19f;CutTime(.03f);Verify(target.hp<target.max-50,"contact");
        float after=target.hp;CutTime(.1f);Verify(target.hp==after,"repeat contact");
        Select(1);Begin(true);
        var other=Spawn(2,pos+Vector3.forward*1.45f);
        target=Spawn(2,pos+Vector3.forward*4);target.mark=6;
        Skill(0);
        Verify(target.mark==0&&target.max-target.hp>other.max-other.hp,"overload");
        Select(0);Begin(true);
        Debug.Log("BLADE OK / three projectiles, parry, delayed riposte, marked chain");
    }
}
