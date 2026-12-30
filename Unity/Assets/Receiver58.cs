using UnityEngine;
using static UnityEngine.Mathf;

public partial class Night52 {
    static readonly string[] bands={"88.3","94.7","103.1"};
    readonly Color[] bandInk={new Color(1,.51f,.36f),Jade,Gold};
    static readonly string[] tracks58={"В упор","Без помех","Петля","Переливание","Под напряжением","Бронеплёнка","Вторая жизнь","Обрыв связи","Перегрузка"};
    static readonly string[] words58={
        "Урон выше на 25%, если до цели не больше четырёх метров.",
        "Через 6 секунд без ранений урон возрастает на 18%.",
        "Убийство сокращает перезарядку Z, X и C на 2,5 секунды.",
        "Восстанавливай 8 ОЗ за каждого убитого врага.",
        "При выносливости выше 70% наносишь на 20% больше урона.",
        "Пока здоровья меньше половины, получаешь на 30% меньше урона.",
        "Один раз за забег вернись с 45% здоровья и защитой на две секунды.",
        "Урон выше на 50%, если у противника осталась треть здоровья или меньше.",
        "Наносишь на 35% больше урона, но получаешь на 20% больше."};
    readonly int[] chosen={-1,-1,-1};
    readonly bool[] unlocked=new bool[3];
    int band58,cursor58,chain,bestChain;
    bool revived,chainAward;
    float clean,chainTime,loopTime;
    Page beforeAir;
    int Pending(){
        for(int i=0;i<3;i++)if(unlocked[i]&&chosen[i]<0)return i;
        return -1;
    }
    void ResetReceiver(){
        for(int i=0;i<3;i++){chosen[i]=-1;unlocked[i]=false;}
        pinOn=false;errands[0]=errands[1]=0;clean=loopTime=chainTime=0;chain=bestChain=0;chainAward=revived=false;
    }
    void RadioTime(float dt){
        if(pinOn&&(Flat(pos)-pinAt).sqrMagnitude<2.25f)pinOn=false;
        loopTime+=dt;clean+=dt;chainTime=Max(0,chainTime-dt);
        if(chainTime<=0)chain=0;
        int n=completedCalls+(courier==4?1:0)+FinishedErrands();
        for(int i=0;i<3;i++){
            if(unlocked[i]||!(i==0?kills>=3:i==1?n>=1:n>=3||bellRelic||relays==7))continue;
            unlocked[i]=true;

            Sound("fork",.11f);
        }
    }
    float OnAir(Mob target){
        float power=1;
        if(chosen[0]==0&&(target.pos-pos).sqrMagnitude<=16)power+=.25f;
        if(chosen[0]==1&&clean>=6)power+=.18f;
        if(chosen[1]==4&&energy>MaxEnergy*.7f)power+=.2f;
        if(chosen[2]==7&&target.hp*3<=target.max)power+=.5f;
        if(chosen[2]==8)power+=.35f;
        return power;
    }
    float AirWound(float amount){
        clean=chainTime=0;chain=0;
        if(chosen[1]==5&&hp*2<baseHealth)amount*=.7f;
        return chosen[2]==8?amount*1.2f:amount;
    }
    void AirKill(){
        if(chosen[0]==2)for(int j=0;j<3;j++)cd[j]=Max(0,cd[j]-2.5f);
        if(chosen[1]==3)hp=Min(baseHealth,hp+8);
        chain++;bestChain=Max(bestChain,chain);chainTime=12;
        if(chain%3==0)souls+=18;
        if(!chainAward&&chain>=6){chainAward=true;meds++;Sound("fork");Tell("Чистая серия    /    +1 аптечка");}
    }
    void OpenAir(){
        beforeAir=page;band58=Max(0,Pending());cursor58=0;Menu(Page.Air);
    }
    void CommitAir(){
        if(chosen[band58]>=0||!unlocked[band58])return;
        int id=3*band58+cursor58;chosen[band58]=id;
        Tell(bands[band58]+" FM    /    "+tracks58[id]);Sound("click");
        if(Pending()<0)Menu(beforeAir);
        else{band58=Pending();cursor58=0;}
    }
    void KeysAir(){
        if(Key(KeyCode.Escape)||Key(KeyCode.O)){Menu(beforeAir);return;}
        if(Key(KeyCode.Tab)){band58=(band58+1)%3;cursor58=0;}
        if(Key(KeyCode.LeftArrow)||Key(KeyCode.A))cursor58=(cursor58+2)%3;
        if(Key(KeyCode.RightArrow)||Key(KeyCode.D))cursor58=(cursor58+1)%3;
        for(int j=0;j<3;j++)if(Key((KeyCode)((int)KeyCode.Alpha1+j)))cursor58=j;
        if(Key(KeyCode.Return)||Key(KeyCode.KeypadEnter))CommitAir();
    }
    void Meter(float x,float y,float h,Color c){
        for(int j=0;j<4;j++)RectInk(x+j*6,y+h*(3-j)*.25f,4,h*(j+1)*.25f,c);
    }
    void RadioPage(){
        Backdrop();
        Panel(97,61,1086,597);
        Color ink=bandInk[band58];
        Meter(136,91,23,ink);Heading("НОЧНОЙ ЭФИР",177,80,30,White);
        TextAt("КИСАРАГИ    /    03:17   AM",652,94,15,Muted,303);
        if(Button("Esc    Назад",985,81,161,false,41))Menu(beforeAir);
        for(int j=0;j<3;j++){
            float x=136+341*j;
            if(Button("0"+(j+1)+"       "+bands[j]+"  FM     /     "+(j==0?"Бой":j==1?"Город":"Глубокий эфир"),x,158,326,band58==j)){
                band58=j;cursor58=0;ink=bandInk[j];
            }
        }
        for(int j=0;j<151;j++){
            float a=flashes==0?0:Real*2;
            float peak=Pow(.5f+.5f*Cos(.142f*j+a),4);
            float amp=3+23*peak*(.63f+.37f*Sin(j*93.7f));
            RectInk(136+j*6.67f,239-amp*.5f,3,amp,j/51==band58?ink:Tile);
        }
        Shine(294+band58*342,239,183,ink,.68f);
        bool open=unlocked[band58]&&chosen[band58]<0;
        for(int j=0;j<3;j++){
            int id=band58*3+j;float x=136+j*341;
            bool sel=chosen[band58]==id||open&&j==cursor58;
            var r=new Rect(x,278,326,225);
            CutPanel(x,278,326,225,sel?Tile:Ink);
            RectInk(x+11,278,304,2,sel?ink:Hot(r)&&open?Cream:Tile);
            TextAt("0"+(j+1)+"    /    "+(chosen[band58]==id?"В ЭФИРЕ":unlocked[band58]?"ЗАПИСЬ":"НЕТ СИГНАЛА"),x+19,301,14,sel?ink:Muted);
            Heading(tracks58[id],x+19,344,23,sel?ink:White,286);
            type.fontSize=18;type.wordWrap=true;type.normal.textColor=Muted;
            GUI.Label(new Rect(x+19,396,286,95),words58[id],type);type.wordWrap=false;
            if(Click(r)&&open)cursor58=j;
            if(sel)Sweep(r,Repeat(Real*.29f,1),.59f);
        }
        string status=chosen[band58]>=0?"Запись выбрана до конца забега.":open?"Выбери одну запись на эту частоту до конца забега.":
            band58==0?"Убей трёх врагов.":band58==1?"Выполни поручение или закрой сигнал.":"Закрой три сигнала, включи три реле или победи Утопленника.";
        TextAt(status,136,536,17,Cream,694);
        TextAt("Tab    Частота      /      1 – 3    Запись",136,585,15,Muted,640);
        if(open&&Button("Enter     Включить",853,554,287,true,55))CommitAir();
    }
}
