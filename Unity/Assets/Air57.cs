using UnityEngine;
using static UnityEngine.Mathf;

public partial class Night52 {
    static readonly Vector3[] receivers={new Vector3(1.75f,0,-.9f),new Vector3(-1.9f,0,18),new Vector3(34,0,26)};
    static readonly string[] station={"Перекрёсток","Эстакада","Больница"};
    static readonly float[] margin={.14f,.11f,.09f},scanRate={.56f,.74f,.92f};
    static readonly int[] price={0,40,120,80};
    int usedRadios,powerRadio,round;
    float needle,targetHz,settleHz;
    Site radioSet;
    void Tune(){
        targetHz=.27f+.46f*(float)rng.NextDouble();
        needle=targetHz>.5f?0:1;settleHz=.32f;Sound("fork",.2f);
    }
    void BeginRadio(Site site){
        radioSet=site;round=0;OpenText(-4);Tune();
    }
    void Broadcast(float dt){
        settleHz-=dt;
        if(settleHz<=0)needle+=dt*scanRate[round];
        bool sell=Key(KeyCode.Escape)||Input.GetMouseButtonDown(1);
        bool hit=settleHz<=0&&(Key(KeyCode.E)||Key(KeyCode.Return)||Key(KeyCode.Space)||Input.GetMouseButtonDown(0));
        if(!sell&&!hit)return;
        ResolveSignal(sell);
    }
    void ResolveSignal(bool sell){
        if(sell&&round==0){CloseText();return;}
        if(!sell){
            if(Abs(PingPong(needle,1)-targetHz)<=margin[round]){
                if(++round<3){Tune();return;}
                powerRadio++;
            }else if(round==0){Tune();return;}
        }
        int cash=sell||round==3?price[round]:0;
        souls+=cash;usedRadios|=1<<radioSet.id;Finish(radioSet);CloseText();
        Tell(round==3?"+80 душ    /    За убийство −"+(.5f*powerRadio).ToString("F1")+" с отката умений":
            cash>0?"Запись продана   /   +"+cash+" душ":"Сигнал потерян. Награда сгорела.");
        Sound(cash>0?"fork":"click");
    }
    void Frequency(){
        RectInk(0,0,1280,720,new Color(.016f,.035f,.055f,.57f));Panel(239,149,802,422);
        Heading("НОЧНОЙ ЭФИР     /     "+station[radioSet.id],273,174,23,Cream);
        TextAt("0"+(round+1)+"   /   03",906,176,19,Gold);
        TextAt(round==2?"Последняя частота    •    +80 душ и ускорение умений":"Поймай сигнал в зелёной зоне",282,253,21,White);
        RectInk(284,312,708,88,Ink);
        RectInk(284+708*(targetHz-margin[round]),315,1416*margin[round],81,new Color(.106f,.49f,.41f));
        for(int i=0;i<101;i++)RectInk(284+i*7.08f,324,1,i%10==0?47:i%5==0?32:17,Muted);
        float at=284+708*PingPong(needle,1);
        RectInk(at-2,305,4,103,Gold);RectInk(at-6,304,12,8,Cream);
        TextAt("Е   /   ЛКМ     Настроить",281,438,20,Jade);
        TextAt(round==0?"Esc    Выйти без потерь":"Esc    Продать запись за "+price[round]+" душ",617,438,20,Gold,370);
        TextAt(round==0?"Первая попытка бесплатна.":"Промах сотрёт запись.",281,502,16,Muted);
    }
    static readonly Vector3 batteryAt=new Vector3(-1.6f,0,6);
    static readonly Vector3[] feed={new Vector3(36,0,22),new Vector3(-36,0,25)};
    static readonly float[][] pulses={new[]{2.65f},new[]{1.8f,4.2f}};
    int circuit,gridReward=-1,passed;
    bool carrying,resuscitated,jammed;
    float charge,plug,pulseDelay,retryGrid;
    GameObject battery,zone;
    float Gap=>passed>=pulses[circuit].Length?10:pulses[circuit][passed]-plug;
    bool Pickup=>gridReward<0&&!carrying&&retryGrid<=0&&!Hunting&&(pos-batteryAt).sqrMagnitude<9.92f&&Clear(pos,batteryAt);
    void Airwaves(bool fresh){
        if(fresh){usedRadios=powerRadio=0;}
        gridReward=-1;carrying=resuscitated=false;charge=plug=pulseDelay=retryGrid=0;
        for(int i=0;i<3;i++){
            if((usedRadios&(1<<i))!=0)continue;
            var t=new GameObject("Приёмник").transform;t.position=receivers[i];
            nodes.Add(new Site{p=t.position,id=i,type=13,obj=t.gameObject});temporary.Add(t.gameObject);
            void Part(float x,float y,float w,float h,float depth,Color c)=>Detail(t,new Vector3(x,y,0),new Vector3(w,h,depth),c);
            Part(0,.35f,.58f,.7f,.39f,Tile);Part(0,.72f,.61f,.04f,.41f,Gold);
            Part(0,.91f,.55f,.35f,.29f,Orange);Part(-.2f,1.34f,.021f,.58f,.021f,Muted);
            Part(-.2f,1.64f,.06f,.06f,.06f,Gold);
            Part(0,1.172f,.26f,.021f,.037f,Ink);
            foreach(float side in new[]{-.12f,.12f})Part(side,1.13f,.022f,.095f,.037f,Ink);
            for(int j=0;j<5;j++)Part(-.093f,.8f+.048f*j,.257f,.025f,.31f,Ink);
            Part(.14f,.865f,.08f,.08f,.32f,Ink);Part(.14f,.985f,.16f,.035f,.32f,Cream);
            for(int j=0;j<3;j++)Part(0,.22f+.04f*j,.405f,.02f,.42f,Ink);
        }
        battery=new GameObject("Аварийный аккумулятор");temporary.Add(battery);
        Detail(battery.transform,Vector3.zero,new Vector3(.38f,.28f,.24f),Gold);
        Detail(battery.transform,Vector3.up*.218f,new Vector3(.23f,.028f,.052f),Ink);
        for(int i=0;i<4;i++)Detail(battery.transform,Vector3.right*(-.105f+.07f*i),new Vector3(.046f,.108f,.275f),Jade);
        zone=Ring(feed[0],2.65f,Jade,0);zone.SetActive(false);
    }
    void Carry(int path){
        if(!carrying)charge=38;
        carrying=true;circuit=path;passed=0;plug=0;jammed=false;
        var line=zone.GetComponent<LineRenderer>();
        line.sharedMaterial=Signal(path==0?Jade:Gold);
        for(int i=0;i<36;i++)line.SetPosition(i,feed[path]+Vector3.up*.083f+Quaternion.Euler(0,10*i,0)*Vector3.forward*2.65f);
        zone.SetActive(true);Sound("fork");
    }
    void Grid(float dt){
        retryGrid-=dt;pulseDelay-=dt;
        if(Pickup||carrying){
            if(Key(KeyCode.Alpha1)&&(!carrying||circuit!=0))Carry(0);
            if(Key(KeyCode.Alpha2)&&(!carrying||circuit!=1))Carry(1);
        }
        battery.SetActive(retryGrid<=0&&gridReward<0);
        battery.transform.position=(carrying?pos-rig.right*.36f-rig.forward*.23f+Vector3.up*1.1f:batteryAt+Vector3.up*.87f)+Vector3.up*(.06f*Sin(clock*3));
        battery.transform.rotation=Quaternion.Euler(0,clock*74,0);
        if(!carrying)return;
        charge-=dt;
        if(Key(KeyCode.P)&&pulseDelay<=0&&charge>6){
            charge-=6;pulseDelay=2.5f;Ring(pos,6,Jade);Sound("fork");
            foreach(var m in mobs)if(!m.big&&(m.pos-pos).sqrMagnitude<36&&Clear(pos,m.pos)){m.stun=2.4f;m.wind=0;}
        }
        jammed=false;
        if(Flat(pos-feed[circuit]).sqrMagnitude<2.65f*2.65f&&pos.y<1.8f){
            foreach(var m in mobs)if(m.hp>0&&m.stun<=0&&(m.pos-feed[circuit]).sqrMagnitude<9)jammed=true;
            if(!jammed&&charge>0){
                float old=Gap;plug+=dt;
                if(old>1.2f&&Gap<=1.2f)Sound("seal",.15f);
                if(Gap<=0){
                    passed++;charge=Clamp(charge+(pos.y>.36f?2:-5),0,38);Sound(pos.y>.36f?"fork":"spark");
                }
            }
        }else plug=Max(0,plug-dt*.8f);
        if(charge<=0){
            retryGrid=9;carrying=false;zone.SetActive(false);Tell("Заряд иссяк. Через 9 с забери батарею у перехода.");
        }else if(plug>=5){
            gridReward=circuit;carrying=false;souls+=90;if(circuit==0)meds+=2;
            Sound("fork");Tell(circuit==0?"Палата снова дышит    /    +90 душ и 2 аптечки":"Стрелки переведены    /    +90 душ, пробой в депо ×1,5");
        }
    }
    void FeedHint(){
        if(depot||Hunting||near!=null)return;
        if(Pickup){
            Panel(399,578,484,45,true);TextAt("Аккумулятор     /     1   Больница     2   Пути",415,585,17,Gold,446);
        }else if(carrying){
            int d=CeilToInt((pos-feed[circuit]).magnitude);
            Panel(413,38,454,76,true);
            TextAt((circuit==0?"Больница":"Диспетчерская")+"   /   "+d+" м     •     "+CeilToInt(charge)+" с",429,43,17,Gold);
            TextAt(jammed?"Отгони врагов":Gap<1.2f?"Перепрыгни импульс   /   "+Gap.ToString("F1")+" с":"Удерживай круг 5 с    •    P   Разряд за 6 с",429,71,16,Cream);
            RectInk(429,102,417*Clamp01(plug/5),4,Jade);
        }
    }
}
