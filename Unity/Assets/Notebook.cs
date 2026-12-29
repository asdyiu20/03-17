using UnityEngine;
using static UnityEngine.Mathf;

public partial class Night52 {
    static readonly string[] Names={"Курису","Лейн","Акаме"};
    static readonly string[] Roles={"Инженер","Маг сети","Ловкач"};
    static readonly string[,] Moves={{"Турель","Импульс","Форсаж"},{"Цепь","Стазис","Резонанс"},{"Вихрь","Тень","Азарт"}};
    static readonly string[] Attributes={"Здоровье","Выносливость","Оружие","Сила","Техника","Защита"};
    static readonly Color Ink=new Color(.065f,.102f,.136f), Cream=new Color(.98f,.933f,.814f);
    GUIStyle type;
    void RectInk(float x,float y,float w,float h,Color c,Texture tex=null){
        GUI.color=c;GUI.DrawTexture(new Rect(x,y,w,h),tex?tex:Texture2D.whiteTexture);GUI.color=Color.white;
    }
    void Paper(float x,float y,float w,float h,bool dark=false){
        RectInk(x+4,y+6,w-5,h-2,new Color(0,0,0,.53f));
        Color c=dark?new Color(.12f,.18f,.24f):Color.white;
        RectInk(x,y,w,h,c,arc.paper);
        for(int i=0;i<32;i++){
            int t=(i*97+53)%5+1;
            RectInk(x+i*w/32,y+h-1,w/32+1,t,c,arc.paper);
            RectInk(x-t*.6f,y+i*h/32,t,h/32+1,c,arc.paper);
        }
    }
    // Tape and carbon copies only on full pages, never over the crosshair.
    void Tape(float x,float y,float tilt){
        var old=GUI.matrix;
        GUIUtility.RotateAroundPivot(tilt,new Vector2(x,y));
        RectInk(x-61,y-15,122,31,new Color(.87f,.73f,.48f,.65f));
        for(int i=0;i<6;i++)RectInk(x-62+i%3,y-15+5*i,125-i%4,2,new Color(.97f,.88f,.71f,.38f));
        RectInk(x-58,y-12,112,1,new Color(1,1,1,.42f));
        GUI.matrix=old;
    }
    void FilePage(float x,float y,float w,float h){
        var old=GUI.matrix;
        GUIUtility.RotateAroundPivot(1.7f,new Vector2(x+w*.5f,y+h*.5f));
        RectInk(x+5,y+5,w,h,new Color(.46f,.43f,.39f),arc.paper);
        RectInk(x+w*.64f,y-16,138,29,new Color(.58f,.18f,.12f));
        GUI.matrix=old;
        Paper(x,y,w,h);
        Tape(x+62,y+2,-9);
        Tape(x+w-56,y+h-4,-12);
        float t=Time.unscaledTime;
        if(Repeat(t,4.7f)<.12f){
            float line=Floor(Repeat(t*31,1)*h);
            RectInk(x-7,y+line,w,3,new Color(.15f,.7f,.73f,.17f));
            RectInk(x+6,y+line+4,w,2,new Color(.75f,.07f,.02f,.19f));
        }
    }
    void TextAt(string s,float x,float y,int size,Color c,float w=820){
        type.fontSize=size;type.normal.textColor=c;
        GUI.Label(new Rect(x,y,w,size*1.6f),s,type);
    }
    bool Button(string s,float x,float y,float w,bool active=false,float h=48){
        var rect=new Rect(x,y,w,h);
        var hover=rect.Contains(Event.current.mousePosition);
        RectInk(x,y,w,h,hover?Gold:active?Red:Ink);
        RectInk(x,y,4,h,active?Cream:Red);
        TextAt(s,x+14,y+(h-26)/2,17,active||hover?Ink:Cream,w-18);
        return GUI.Button(rect,GUIContent.none,GUIStyle.none);
    }
    void OnGUI(){
        if(arc==null)return;
        if(type==null)type=new GUIStyle(GUI.skin.label){font=arc.font,wordWrap=false};
        float k=Min(Screen.width/1280f,Screen.height/720f);
        GUI.matrix=Matrix4x4.TRS(new Vector3((Screen.width-k*1280)/2,(Screen.height-k*720)/2,0),Quaternion.identity,Vector3.one*k);
        if(page==Page.Play){Hud();return;}
        if(page==Page.Select){
            GUIUtility.RotateAroundPivot(-1,new Vector2(335,360));
            FilePage(49,54,557,614);
            for(int j=0;j<13;j++)RectInk(62,78+j*45,7,9,Ink);
            TextAt("КИСАРАГИ    /    ТОКИО   •   2004",87,82,18,Ink);
            RectInk(445,78,123,36,new Color(.58f,.18f,.12f));TextAt("АРХИВ   03",458,82,18,Cream);
            for(int j=0;j<4;j++){
                float x=87+118*j+(j>1?18:0);RectInk(x,132,108,112,Ink);
                TextAt("0317"[j].ToString(),x+28,110,93,Cream,92);
                RectInk(x,184,108,4,Ink);
            }
            TextAt("ПОСЛЕДНИЙ ПОЕЗД",85,247,36,Ink);
            for(int j=0;j<3;j++)if(Button((j+1)+"   "+Names[j],87+j*164,320,154,hero==j))Select(j);
            Paper(87,389,477,116,true);
            TextAt(Roles[hero]+"   /   "+new[]{"Пистолет и обрез","Луч и веер","Катана и сюрикены"}[hero],102,400,19,Gold);
            for(int j=0;j<3;j++)TextAt("ZXC"[j]+"   "+Moves[hero,j],105+j*150,453,17,Cream);
            if(Button("В ГОРОД                       ENTER   ›",87,532,296))Begin(true);
            if(Button("Настройки",394,532,170)){Menu(Page.Options);fromStart=true;}
            TextAt("Не садись в последний поезд.",90,603,18,Ink);
            if(Button("Выход",448,598,116,false,39))Application.Quit();
            return;
        }
        RectInk(0,0,1280,720,new Color(.03f,.06f,.09f,.69f));
        FilePage(188,63,904,592);
        TextAt("03:17   /   "+Names[hero]+"    •    УР. "+Level+"    •    "+souls+" ДУШ",226,88,22,Ink);
        if(page==Page.End){
            TextAt(won?"ПОЕЗД ОСТАНОВЛЕН":"ПЕТЛЯ ЗАМКНУЛАСЬ",225,183,43,Ink);
            TextAt("Убийства   "+kills+"    /    Тайники   "+looted.Count+"    /    Засады   "+wins,225,279,20,Ink);
            if(Button(won?"Новая игра":"К переходу   /   сохранить прокачку",226,431,433))Begin(won);
            if(Button("К выбору героини",674,431,349))Main();
            return;
        }
        if(page==Page.Options){
            TextAt("ГРОМКОСТЬ",228,181,30,Ink);
            volume=GUI.HorizontalSlider(new Rect(232,270,553,32),volume,0,1);
            TextAt(RoundToInt(volume*100)+"%",821,254,22,Ink);
            TextAt("ЧУВСТВИТЕЛЬНОСТЬ МЫШИ",228,338,24,Ink);
            sensitivity=GUI.HorizontalSlider(new Rect(232,414,553,32),sensitivity,.25f,2f);
            TextAt(RoundToInt(sensitivity*100)+"%",821,398,22,Ink);
            if(Button("Назад",228,532,255))Menu(fromStart?Page.Select:Page.Pause);
            return;
        }
        if(Button("I   Инвентарь",228,154,187,page==Page.Bag))Menu(Page.Bag);
        if(Button("L   Развитие",430,154,181,page==Page.Stats))Menu(Page.Stats);
        if(Button("T   Кассеты",626,154,178,page==Page.Tapes))Menu(Page.Tapes);
        if(Button("Esc   В город",819,154,230))Menu(Page.Play);
        if(page==Page.Pause){
            TextAt(Objective(),230,243,24,Ink);
            TextAt("E   Осмотр    /    Q   Стоп-кадр    /    4   Эхо    /    M   Карта",230,300,18,Ink);
            TextAt("Shift   Бег    /    Пробел   Прыжок    /    V   Удар    /    H   Аптечка",230,338,18,Ink);
            if(Button("Настройки",230,425,270)){fromStart=false;Menu(Page.Options);}
            if(Button(returnConfirm?"Подтверди сброс прогресса":"К выбору героини",512,425,505)){
                if(returnConfirm)Main();else returnConfirm=true;
            }
        }else if(page==Page.Bag){
            TextAt("СНАРЯЖЕНИЕ",230,241,24,Ink);
            TextAt("Тайники  "+looted.Count+" / 17      Стоп-кадр  "+(phones==7&&!freezeSpent?"готов":"нет заряда")+"      Засады  "+wins,230,295,19,Ink);
            for(int j=0;j<3;j++)TextAt("ZXC"[j]+"   "+Moves[hero,j],230+j*248,359,20,Ink);
            for(int j=0;j<3;j++)if(photos[j])GUI.DrawTexture(new Rect(232+j*142,511,128,72),photos[j]);
            TextAt(route[courier],230,406,17,Ink);
            if(Button("Аптечка   ×"+meds,230,456,304))Heal();
            if(hero!=2&&Button("Сменить оружие",552,456,315)){shortGun=!shortGun;Equip();}
        }else if(page==Page.Stats){
            for(int j=0;j<6;j++){
                int cost=55+35*ranks[j];
                if(Button(Attributes[j]+"    "+ranks[j]+" / 10      "+(ranks[j]>=10?"МАКС":cost+" душ"),229+(j%2)*415,247+j/2*90,394,false,69)&&souls>=cost&&ranks[j]<10){
                    ranks[j]++;souls-=cost;if(j==0){baseHealth+=15;hp+=15;}Sound("click");
                }
            }
        }else{
            for(int j=0;j<3;j++){
                float x=226+j*279;
                Paper(x,244,253,150,true);
                RectInk(x+16,267,221,41,Cream);
                for(int s=0;s<2;s++)RectInk(x+36+s*137,326,42,38,Gold);
                TextAt(new[]{"72 урона","Лечение при ударе","Стазис 3,5 с"}[j],x+28,273,16,Ink);
                if(Button(new[]{"Перегрузка","Обратная связь","Тихая зона"}[j],x,420,254,tape==j)&&echoLife<=0)tape=j;
            }
        }
        TextAt("КИСАРАГИ   •   ДЕЖУРНЫЙ ЛИСТ     /     03:17",230,588,16,Ink);
    }
    bool fromStart;
    void Hud(){
        if(cameraOn&&!mapHeld){Viewfinder();return;}
        Paper(27,25,287,68,true);
        TextAt(CeilToInt(hp)+"  /  "+baseHealth+"     •    H   ×"+meds+"     •    "+souls,43,29,17,Cream);
        RectInk(43,60,243,8,Ink);RectInk(43,60,243*hp/baseHealth,8,Red);
        RectInk(43,74,243*energy/MaxEnergy,4,Jade);
        for(int i=0;i<3;i++)if(cd[i]>0||clock<5){
            Paper(29+i*146,637,134,48,true);
            TextAt("ZXC"[i]+"   "+(cd[i]>0?CeilToInt(cd[i])+" c":Moves[hero,i]),42+i*146,646,16,Cream);
        }
        Paper(1018,635,228,47,true);
        TextAt(hero==2?"R   Сюрикены":reload>0?"Перезарядка":ammo+" / "+MaxAmmo+"    •    R",1034,644,16,Cream);
        if(near!=null){Paper(511,578,286,45,true);TextAt("E   "+actions[near.type],538,585,17,Jade);}
        if(signalTime>0){Paper(328,497,661,45,true);TextAt(notice,344,505,16,Cream);}
        foreach(var m in mobs)if(m.hp>0){
            var v=cam.WorldToViewportPoint(m.pos+Vector3.up*(m.big?3:2.1f));
            if(v.z<=0||v.z>18)continue;
            float x=(v.x*Screen.width-(Screen.width-1280*GUI.matrix.m00)/2)/GUI.matrix.m00;
            float y=((1-v.y)*Screen.height-(Screen.height-720*GUI.matrix.m11)/2)/GUI.matrix.m11;
            RectInk(x-30,y,60,4,Ink);RectInk(x-30,y,60*m.hp/m.max,4,Red);
        }
        RectInk(632,359,16,2,Cream);RectInk(639,352,2,16,Cream);
        if(hero==1||reload>0){
            float fill=reload>0?1-reload/(shortGun?1.58f:.95f):(float)ammo/MaxAmmo;
            RectInk(605,381,70,5,Ink);
            RectInk(606,382,68*Clamp01(fill),3,reload>0?Gold:Jade);
        }
        if(echoWait>0||echoLife>0)TextAt("4    Эхо   "+CeilToInt(Max(echoLife,echoWait)),494,648,17,Jade);
        foreach(var s in nodes)if(!s.done&&s.type==3&&(s.p-pos).magnitude<5){
            Paper(412,116,458,41,true);
            TextAt(s.fuse<0?"4   Заманить   +90   /   E у щитка   +35":"Выйди из круга!   "+s.fuse.ToString("F1")+" с",444,122,18,Gold);
        }
        if(mapHeld){
            FilePage(256,40,773,645);
            TextAt(Objective(),291,61,21,Ink);
            if(Button(showTasks?"Tab    Карта":"Tab    Задания",825,54,170,false,38))showTasks=!showTasks;
            if(showTasks){
                string[] titles={"Запитать два узла западного порта","Победить Смотрителя","Открыть камеру 12","Убить 6 врагов    /    "+kills,"Ответить на три звонка","Собрать фотоплёнку","Прочитать записку у перехода"};
                bool[] done={(flags&3)==3,(flags&8)!=0,(flags&4)!=0,kills>=6,phones==7,fullRoll,read};
                for(int i=0;i<titles.Length;i++){
                    int y=123+63*i;
                    RectInk(294,y,29,29,Ink);
                    if(done[i]){
                        var old=GUI.matrix;
                        GUIUtility.RotateAroundPivot(45,new Vector2(307,y+19));RectInk(297,y+17,12,4,Jade);GUI.matrix=old;
                        GUIUtility.RotateAroundPivot(-48,new Vector2(307,y+19));RectInk(306,y+17,17,4,Jade);GUI.matrix=old;
                    }
                    TextAt(titles[i],345,y-2,20,Ink);
                }
                TextAt("Отпусти M, чтобы продолжить",291,598,17,Ink);
                return;
            }
            foreach(var s in nodes)if(!s.done&&s.type!=0&&s.type!=3){
                float x=620+s.p.x*3.48f,y=438-s.p.z*3.48f;
                RectInk(x,y,10,10,Ink);TextAt(new[]{"","Будка","Щиток","","Житель","Депо","Записка"}[s.type],x+12,y-8,14,Ink);
            }
            RectInk(620+pos.x*3.48f,438-pos.z*3.48f,13,13,Red);
            TextAt(route[courier],616,598,16,Ink);
            TextAt("КРАСНЫЙ   /   ТЫ",290,598,17,Ink);
        }
    }
}