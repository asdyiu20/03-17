using UnityEngine;
using static UnityEngine.Mathf;

public partial class Night52 {
    static readonly string[] statHint={
        "Максимум здоровья", "Запас выносливости", "Урон оружия", "Сила удара", "Мощность техники", "Снижение урона"};
    string DistrictName(){
        if(depot)return "Депо";
        int room=Venue(pos);if(room>=0)return Venues[room];
        if(pos.x< -47)return "Западный порт";
        if(pos.x< -20)return "Рынок";
        if(pos.x>50)return "Восточный канал";
        if(pos.x>20)return "Больница";
        return pos.z>32?"Станция 03":pos.z>12?"Эстакада":pos.z< -16?"Южный храм":"Перекрёсток";
    }
    void Ticket(){
        Backdrop();
        bool settings=page==Page.Options,ending=page==Page.End;
        string title=settings?"Настройки":ending?"Итог рейса":page==Page.Pause?"Пауза":page==Page.Bag?"Инвентарь":page==Page.Stats?"Развитие":"Кассеты";
        var old=GUI.matrix;
        float slide=flashes==0?0:Pow(1-Clamp01((Real-switched)*6),3);
        GUI.matrix=old*Matrix4x4.Translate(new Vector3(-slide*13,0,0));
        RectInk(93,68,263,588,new Color(.076f,.127f,.165f,.992f),edge58);
        TexturePanel(new Rect(101,75,247,574),.67f);
        Stamp(118,94,Accent);Heading("ЛИНИЯ  03    /    "+title.ToUpper(),156,96,16,Cream,183);
        var photo=new Rect(118,148,212,306);
        GUI.DrawTexture(photo,passes[hero],ScaleMode.ScaleAndCrop);
        for(int s=0;s<2;s++){
            RectInk(118+s*195,148,17,2,Accent);RectInk(118+s*210,148,2,16,Accent);
        }
        Sweep(photo,Repeat(.23f+Real*.16f,1),.7f);
        RectInk(118,453,212,4,Accent);
        Heading(Names[hero].ToUpper(),116,469,32,Cream,220);
        TextAt(Roles[hero]+"    /    Ур. "+Level,118,517,17,Accent,211);
        BarCode(119,568,210,25,Muted);
        TextAt("KSR   03     •     17 – 0"+(hero+1),119,605,13,Muted);
        GUI.matrix=old*Matrix4x4.Translate(new Vector3(slide*16,0,0));
        RectInk(357,68,830,588,new Color(.032f,.070f,.097f,.989f),edge58);
        RectInk(357,86,826,53,new Color(.058f,.102f,.136f,.75f));
        TexturePanel(new Rect(361,75,818,569),.54f);
        for(int j=0;j<29;j++)Dot(356,91+j*19.4f,8,new Color(.01f,.018f,.028f,.91f));
        RectInk(105,68,1069,2,Accent);Shine(170+Repeat(Real*.091f,1)*927,69,199,Accent,.97f);
        Heading("КИСАРАГИ    /    "+(settings&&fromStart?"ЛИНИЯ 03":DistrictName().ToUpper()),394,99,19,Accent,443);
        int tick=(int)loopTime;
        TextAt(settings&&fromStart?"НАСТРОЙКА СИГНАЛА":"В ПЕТЛЕ     "+(tick/60).ToString("00")+"  :  "+(tick%60).ToString("00"),952,101,15,Muted,191);
        if(ending)FinalCard();
        else if(settings)OptionsCard();
        else if(page==Page.Pause)PauseCard();
        else{
            if(Tab58("I    Инвентарь",394,Page.Bag))Menu(Page.Bag);
            if(Tab58("L    Развитие",584,Page.Stats))Menu(Page.Stats);
            if(Tab58("T    Кассеты",774,Page.Tapes))Menu(Page.Tapes);
            if(Tab58("Esc    В город",964,Page.Play))Menu(Page.Play);
            if(page==Page.Bag)BagCard();
            else if(page==Page.Stats)StatsCard();
            else if(page==Page.Tapes)DeckCard();
        }
        GUI.matrix=old;
    }
    bool Tab58(string label,int x,Page id){
        Rect r=new Rect(x,153,180,48);
        Color c=page==id?Accent:Hot(r)?White:Muted;
        Heading(label,x+5,162,17,c,170);
        RectInk(x,195,180,id==page?3:1,id==page?c:Tile);
        return Click(r);
    }
    void Values58(float y){
        void Print(int i,string key,string v){
            float x=394+189*i;
            TextAt(key,x,y,14,Muted);Heading(v,x-1,y+22,30,i==0?Gold:Cream,173);
        }
        Print(0,"ДУШИ",souls.ToString());Print(1,"УБИЙСТВА",kills.ToString());
        Print(2,"ТАЙНИКИ",looted.Count+" / 17");Print(3,"АПТЕЧКИ",meds.ToString());
        RectInk(394,y+77,750,1,Tile);
    }
    void PauseCard(){
        Values58(156);
        string now=carrying?"Последний ток":Hunting?"Перехват":"Чистая серия";
        string info=carrying?(circuit==0?"Больница":"Диспетчерская")+"    /    "+CeilToInt(charge)+" с":
            Hunting?"Цель   "+Min(3,huntStage+1)+" / 3":"Серия   "+chain+"    /    Рекорд   "+bestChain;
        Heading(now,394,246,21,Cream);TextAt(info,883,249,16,Accent,258);
        for(int i=0;i<6;i++)RectInk(394+126*i,286,119,6,(carrying?plug*6/5:Hunting?huntStage*2:chain)>i?Accent:Tile);
        TextAt(carrying?"Держись в круге 5 секунд. P оглушает врагов.":Hunting?(decision>0?"P   Забрать "+pot[huntStage]+" душ":"Убей отмеченную цель до конца отсчёта."):
            "12 секунд на следующего врага. Каждое третье убийство даёт 18 душ.",394,301,16,Muted,744);
        RectInk(394,341,749,1,Tile);
        for(int i=0;i<3;i++){
            int x=394+i*252;Color tone=unlocked[i]?bandInk[i]:Muted;
            Meter(x,362,14,unlocked[i]?tone:Tile);
            Heading(bands[i]+" FM",x+33,356,15,tone);
            TextAt(chosen[i]>=0?tracks58[chosen[i]]:unlocked[i]?"Доступна запись":"Нет сигнала",x,384,17,tone,225);
        }
        RectInk(394,428,749,1,Tile);
        if(Button("Esc     Продолжить",394,449,368,true))Menu(Page.Play);
        if(Button("O     Ночной эфир"+(Pending()>=0?"    •    Новое":""),777,449,368))OpenAir();
        if(Button("L     Развитие",394,507,368))Menu(Page.Stats);
        if(Button("I     Инвентарь",777,507,368))Menu(Page.Bag);
        if(Button("F2     Настройки",394,565,368)){fromStart=false;Menu(Page.Options);}
        if(Button(returnConfirm?"Подтвердить сброс забега":"Меню     /     Сменить героиню",777,565,368)){
            if(returnConfirm)Main();else returnConfirm=true;
        }
    }
    void FinalCard(){
        Heading(won?"ПОЕЗД ОСТАНОВЛЕН":"ПЕТЛЯ ЗАМКНУЛАСЬ",393,182,40,White,726);
        Values58(262);
        TextAt("Спасено жителей   "+helpedCount+"    /    Сигналы   "+completedCalls+"    /    Засады   "+wins,394,378,20,Jade,722);
        TextAt("Лучшая серия   "+bestChain,394,430,18,Gold);
        if(Button(won?"Новая игра":"К переходу   /   сохранить уровень",394,531,380,true))Begin(won);
        if(Button("К выбору героини",790,531,350))Main();
    }
    bool videoSettings59;
    void OptionsCard(){
        if(Button("Звук и мышь",394,163,366,!videoSettings59,42))videoSettings59=false;
        if(Button("Изображение",777,163,366,videoSettings59,42))videoSettings59=true;
        if(videoSettings59){
            TextAt("ВИДЕОСИГНАЛ",394,248,15,Muted);
            for(int j=0;j<3;j++){
                if(Button(j==0?"Чистый":j==1?"Мягкий":"ЭЛТ   /   432 строки",394+j*252,291,238,video.preset==j))video.preset=j;
            }
            if(Button(reflectWet?"Отражения    /    Вкл":"Отражения    /    Выкл",394,375,368))reflectWet=!reflectWet;
            if(Button(flashes==1?"F8    Помехи меню    /    Вкл":"F8    Помехи меню    /    Выкл",777,375,368))flashes=1-flashes;
            if(Button(coach?"Обучение    /    Вкл":"Обучение    /    Выкл",777,442,368))coach=!coach;
            if(Button(showRadar?"F4    Мини-карта    /    Вкл":"F4    Мини-карта    /    Выкл",394,442,368))showRadar=!showRadar;
        }else{
            float Fader(string label,int line,float value,bool mouse=false){
                int y=229+line*54;
                TextAt(label,394,y,17,Cream,199);
                Rect r=new Rect(606,y-4,442,33);
                int ctrl=GUIUtility.GetControlID(FocusType.Passive);
                var e=Event.current;
                if(e.type==EventType.MouseDown&&e.button==0&&r.Contains(e.mousePosition)){GUIUtility.hotControl=ctrl;e.Use();}
                float low=mouse?.25f:0,high=mouse?2f:1;
                if(GUIUtility.hotControl==ctrl){
                    value=Round(100*Lerp(low,high,InverseLerp(r.x,r.xMax,e.mousePosition.x)))*.01f;
                    if(e.rawType==EventType.MouseUp)GUIUtility.hotControl=0;
                }
                float ratio=InverseLerp(low,high,value);
                for(int j=0;j<55;j++){
                    int h=j%5==0?21:11;
                    RectInk(607+8*j,y+14-h/2,5,h,j<ratio*55?Accent:Tile);
                }
                RectInk(604+442*ratio,y-1,5,30,White);
                Heading(RoundToInt(value*100)+"%",1083,y,17,Accent,73);
                return value;
            }
            volume=Fader("Общая громкость",0,volume);
            mechanics=Fader("Выстрелы и механика",1,mechanics);
            steps=Fader("Шаги",2,steps);
            foes=Fader("Противники",3,foes);
            shower=Fader("Дождь",4,shower);
            sensitivity=Fader("Чувствительность",5,sensitivity,true);
        }
        if(Button("Esc     Назад",394,565,242,true))Menu(fromStart?Page.Select:Page.Pause);
        if(Button("Сбросить настройки",857,565,285)){
            volume=.48f;mechanics=.62f;steps=.55f;foes=.58f;shower=.56f;sensitivity=1;
            showRadar=coach=true;flashes=1;reflectWet=false;video.preset=2;
        }
    }
    void BagCard(){
        string weaponName=hero==2?"Катана   /   Сюрикены":hero==1?(shortGun?"Веер":"Луч"):(shortGun?"Обрез":"Пистолет");
        Heading(weaponName,394,218,25,Cream,360);
        TextAt("ОЗ    "+CeilToInt(hp)+"  /  "+baseHealth,794,226,17,Jade);
        TextAt("ДУШИ    "+souls,970,226,17,Gold,169);
        for(int j=0;j<3;j++){
            float x=394+252*j;TextAt("ZXC"[j].ToString(),x,271,17,Accent);TextAt(Moves[hero,j],x+30,271,17,White,186);
        }
        RectInk(394,311,749,1,Tile);
        TextAt("Тайники    "+looted.Count+" / 17      •      Стоп-кадр    "+(FrameCount>0?"×"+FrameCount:"нет заряда")+"      •      Засады    "+wins+(charm59?"      •      Омамори":""),394,325,17,Cream,748);
        TextAt(route[courier],394,360,16,Muted,740);
        if(Button("Аптечка   ×"+meds,394,405,235,hp<baseHealth&&meds>0))Heal();
        if(hero!=2&&Button("Сменить оружие",647,405,235))Swap59();
        if(Button("N    Истории",899,405,245))OpenText(-2);
        Heading("ФОТОПЛЁНКА",394,478,14,Muted);
        for(int j=0;j<3;j++){
            float x=394+j*116;
            RectInk(x,511,110,78,Ink);
            for(int i=0;i<8;i++){RectInk(x+4+i*13,514,7,5,Tile);RectInk(x+4+i*13,581,7,5,Tile);}
            if(photos[j])GUI.DrawTexture(new Rect(x+3,521,104,57),photos[j],ScaleMode.ScaleAndCrop);
            else TextAt("0"+(j+1),x+41,536,17,Muted);
        }
        if(pagesFound==0)TextAt("Найденные записки появятся здесь",765,513,16,Muted,359);
        int row=0;
        for(int j=0;j<Titles.Length;j++)if((pagesFound&(1<<j))!=0){
            if(Button(Titles[j],765,474+row*36,379,false,32))OpenText(j);
            row++;
        }
    }
    void StatsCard(){
        Heading("УРОВЕНЬ   "+Level,394,213,22,White);
        Heading("ДУШИ    "+souls,924,213,21,Gold,219);
        for(int i=0;i<6;i++){
            int y=265+55*i,cost=55+35*ranks[i];
            bool full=ranks[i]>=10,available=!full&&souls>=cost;
            TextAt(statHint[i]+new[]{"   +25","   +15","   +5","   +32%","   +12%","   +3%"}[i],394,y+5,16,Cream,208);
            for(int k=0;k<10;k++)RectInk(620+k*18,y+12,14,14,k<ranks[i]?Accent:Tile);
            TextAt(ranks[i]+" / 10",825,y+5,17,Muted);
            if(Button(full?"МАКС":(available?"+     ":"")+cost+" душ",915,y-2,228,available,41)&&available){
                Upgrade59(i);
            }
        }
        TextAt("Повышение уровня полностью восстанавливает здоровье и выносливость.",395,601,15,Muted,741);
    }
    void DeckCard(){
        TextAt("4    Повторить последние 3 секунды     /     Ещё раз 4 — разряд",393,219,18,Cream,741);
        for(int i=0;i<3;i++){
            float x=394+i*253;bool on=i==tape;
            Color c=on?tones67[i]:Color.Lerp(tones67[i],Muted,.45f);
            CutPanel(x,282,239,151,on?Tile:Ink);
            RectInk(x+11,297,217,96,new Color(.02f,.045f,.06f));
            RectInk(x+11,297,217,26,c);
            Heading("0"+(i+1)+"    /    "+(i==0?"ПЕРЕГРУЗКА":i==1?"ОБРАТНАЯ СВЯЗЬ":"ТИХАЯ ЗОНА"),x+21,298,14,Ink,207);
            for(int j=0;j<2;j++){
                float xx=x+59+121*j;
                Dot(xx,356,53,Tile);Dot(xx,356,39,c);Dot(xx,356,22,Ink);
                for(int k=0;k<6;k++){
                    float a=PI*k/3+(on&&flashes==1?Real:0);
                    Dot(xx+Cos(a)*12,356+Sin(a)*12,6,Ink);
                }
            }
            RectInk(x+93,347,53,17,Tile);RectInk(x+99,352,41,7,Ink);
            for(int k=0;k<10;k++)RectInk(x+75+10*k,408,6,9,Tile);
            Shine(x+55,298,131,c,on?.8f:0);
            TextAt(i==0?"Урон по области   72":i==1?"До +42 ОЗ за разряд":"Стазис   3,5 с",x,455,17,c,232);
            TextAt((i==0?"3,7":i==1?"4":"5,6")+" м    /    "+(delay67[i]-(wins>=2?3:0))+" с",x,482,15,Muted,232);
            if(Button(on?"В деке":echoLife>0?"Идёт повтор":"Вставить",x,518,239,on)&&echoLife<=0)tape=i;
        }
        TextAt("Задень разрядом двух врагов за раз, чтобы получить 25 душ и сократить откат на 5 с.",394,598,15,Muted,741);
    }
}
