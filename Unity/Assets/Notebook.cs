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
    static readonly Color PanelColor=new Color(.057f,.105f,.141f,.97f),Tile=new Color(.13f,.181f,.212f,.93f),
        White=new Color(1,.95f,.856f),Muted=new Color(.69f,.76f,.76f),Orange=new Color(1,.488f,.247f);
    Color Accent=>hero==0?Orange:hero==1?Jade:new Color(1,.36f,.42f);
    void CutPanel(float x,float y,float w,float h,Color c,int corner=8){
        RectInk(x,y,w,h,c,edge58);
    }
    void Panel(float x,float y,float w,float h,bool compact=false){
        CutPanel(x,y,w,h,compact?new Color(.035f,.072f,.096f,.89f):PanelColor);
        RectInk(x,y,compact?3:w,compact?h:2,Accent);
        if(!compact){
            TexturePanel(new Rect(x+8,y+6,w-16,h-12),.6f);
            Shine(x+28+Repeat(Real*.108f,1)*(w-56),y+1,174,Accent,.87f);
            RectInk(x+32,y+75,w-64,1,Tile);
        }
    }
    bool Click(Rect r)=>GUI.Button(r,GUIContent.none,GUIStyle.none);
    bool Hot(Rect r)=>r.Contains(Event.current.mousePosition);
    void Heading(string s,float x,float y,int size,Color c,float width=600){
        type.fontStyle=FontStyle.Bold;
        TextAt(s,x,y,size,c,width);
        type.fontStyle=FontStyle.Normal;
    }
    void Departure(){
        if(lobby68){RoomCard68();return;}
        var ac=Accent;
        for(int i=0;i<48;i++)RectInk(i*16,0,16,720,new Color(.012f,.026f,.044f,.90f*(1-Pow(i/48f,3.8f))));
        RectInk(80,40,40,40,ac);
        RectInk(89,47,22,22,Ink);RectInk(92,50,16,8,ac);
        RectInk(92,63,4,3,ac);RectInk(104,63,4,3,ac);
        RectInk(91,70,3,4,Ink);RectInk(105,70,3,4,Ink);
        Heading("КИСАРАГИ    /    ТОКИО",135,36,16,White);
        TextAt("ЛИНИЯ   03       •       2004",135,60,13,Muted);
        for(int i=0;i<34;i++){
            float amp=3+21*Pow(.5f+.5f*Cos(.32f*i+Time.unscaledTime*1.14f),4)*(.68f+.32f*Sin(i*13.8f));
            RectInk(463+i*4,61-amp*.5f,1.8f,amp,ac);
        }
        CutPanel(1030,41,168,39,PanelColor);
        RectInk(1046,56,8,8,ac);TextAt("КАМЕРА   /   0"+(hero+1),1065,47,15,White);
        for(int j=0;j<4;j++){
            float x=80+98*j+(j>1?24:0);
            CutPanel(x,101,92,111,Tile);
            RectInk(x,101,92,1,Muted);
            type.alignment=TextAnchor.MiddleCenter;
            Heading("0317"[j].ToString(),x,76,96,White,92);
            type.alignment=TextAnchor.UpperLeft;
            RectInk(x,155,92,4,Ink);
        }
        Dot(284,139,10,ac);Dot(284,175,10,ac);
        Shine(284,157,94,ac,.46f+.22f*Sin(Real*3));
        Sweep(new Rect(80,101,410,111),Repeat(Real*.125f,1),.6f);
        CutPanel(496,101,100,111,ac);
        Heading("ПУТЬ",524,107,16,Ink,80);Heading("03",512,120,60,Ink,85);
        Heading("ПОСЛЕДНИЙ ПОЕЗД",78,215,32,White,360);
        for(int i=0;i<37;i++)RectInk(447+i*4,226,(i*7%5)*.49f+.8f,i%4==0?27:21,Muted);
        RectInk(86,279,501,1,Muted);
        for(int j=0;j<3;j++){
            float x=80+j*174;
            var hit=new Rect(x,302,166,82);
            bool active=hero==j;
            var c=active?ac:Hot(hit)?White:Muted;
            Dot(x+22,279,15,c);Dot(x+22,279,8,Ink);if(active)Shine(x+22,279,82,c,.89f);
            CutPanel(x,302,166,82,active||Hot(hit)?Tile:PanelColor);
            RectInk(x,302,166,active?3:1,c);
            RectInk(x+12,319,22,22,c);Heading((j+1).ToString(),x+17,318,14,Ink);
            Heading(Names[j].ToUpper(),x+45,312,19,active?ac:White,120);
            TextAt(Roles[j],x+45,347,15,active?White:Muted,119);
            if(active)Sweep(hit,Repeat(Real*.22f,1),.4f);if(Click(hit)&&hero!=j)Select(j);
        }
        Panel(80,397,516,126,true);
        Heading(hero==2?"Катана    /    Сюрикены":hero==1?(shortGun?"Веер    /    Луч":"Луч    /    Веер"):(shortGun?"Обрез    /    Пистолет":"Пистолет    /    Обрез"),98,403,17,White);
        if(hero!=2){
            TextAt("Tab    Сменить",459,405,15,ac,132);
            if(Click(new Rect(450,403,141,34)))SwapPreview();
        }
        RectInk(98,437,476,1,Tile);
        for(int i=0;i<3;i++){
            int x=98+i*156;
            RectInk(x,449,25,24,Tile);Heading("ZXC"[i].ToString(),x+6,448,15,ac);
            TextAt(Moves[hero,i],x+34,447,16,White,125);
        }
        var hunt=new Rect(349,540,247,56);
        TextAt(Hot(hunt)?"Перехват   /   3 цели на время. До 210 душ.":"F1    Цель      U    Задания      4    Эхо      O    Ночной эфир",98,486,15,Gold,484);
        var play=new Rect(80,540,257,56);
        CutPanel(80,540,257,56,Hot(play)?ac:White);RectInk(80,540,4,56,ac);
        Heading("В ГОРОД",101,549,21,Ink);Heading("ENTER   ›",237,553,16,Ink);
        Shine(94+226*Repeat(Real*.18f,1),541,142,White,.84f);if(Click(play)){StartCity(false);return;}
        CutPanel(349,540,247,56,Hot(hunt)?Gold:new Color(.19f,.15f,.11f,.97f));
        RectInk(349,540,247,2,Gold);
        Heading("ПЕРЕХВАТ",365,550,20,Hot(hunt)?Ink:Gold);
        TextAt("ПРОБЕЛ",506,554,15,Hot(hunt)?Ink:White);
        if(Click(hunt)){StartCity(true);return;}
        if(Button("F2   Настройки",80,608,166,false,39)){fromStart=true;Menu(Page.Options);}
        if(Button("F3   Движения",255,608,166,previewMode!=0,39))CyclePreview();
        if(Button("F6   Вдвоём",430,608,166,false,39))OpenRoom68();
        if(Button("Выйти",605,608,112,false,39))Application.Quit();
        TextAt("1 – 3    Выбор          ЛКМ    Вращать          Колесо    Зум",81,666,15,Muted);
        CutPanel(746,652,389,39,PanelColor);
        TextAt(previewMode==2?"Бег    /    F3    Стойка":previewMode==1?"Ходьба    /    F3    Бег":"ПКМ    Сброс ракурса     /     F3    Ходьба",764,659,15,White,364);
        TextAt("F8    Помехи",589,666,15,Muted);TextAt("0.68",1193,659,15,Muted);
    }
    void TextAt(string s,float x,float y,int size,Color c,float w=820){
        type.fontSize=size;type.normal.textColor=c;
        if(w<820){
            float width=type.CalcSize(new GUIContent(s)).x;
            if(width>w) type.fontSize=Max(10,FloorToInt(size*(w-3)/width));
        }
        GUI.Label(new Rect(x,y,w,size*1.6f),s,type);
    }
    bool Button(string s,float x,float y,float w,bool active=false,float h=48){
        var rect=new Rect(x,y,w,h);
        var hover=rect.Contains(Event.current.mousePosition);
        CutPanel(x,y,w,h,hover?Gold:active?Accent:Tile);
        RectInk(x,y,4,h,active?Cream:Accent);
        TextAt(s,x+14,y+(h-26)/2,17,active||hover?Ink:Cream,w-18);
        if(hover)Sweep(rect,Repeat(Real*.68f,1),.78f);
        return GUI.Button(rect,GUIContent.none,GUIStyle.none);
    }
    void OnGUI(){
        if(arc==null)return;
        if(type==null)type=new GUIStyle(GUI.skin.label){font=Font.CreateDynamicFontFromOSFont(new[]{"Segoe UI","Arial"},24),wordWrap=false};
        float k=Min(Screen.width/1280f,Screen.height/720f);
        GUI.matrix=Matrix4x4.TRS(new Vector3((Screen.width-k*1280)/2,(Screen.height-k*720)/2,0),Quaternion.identity,Vector3.one*k);
        RefreshUI();
        if(page!=Page.Play||mapHeld)Tube();
    }
    bool fromStart;
    Texture2D chart;
    void Chart(){
        const int n=512;
        var pixels=new Color32[n*n];
        for(int i=0;i<pixels.Length;i++)pixels[i]=(i%n%32==0||i/n%32==0)?Tile:PanelColor;
        foreach(var b in arc.outlines){
            if(b.max.y<.34f||b.min.y>2||b.size.x+b.size.z<.9f)continue;
            int x0=Clamp((int)((b.min.x+128)*2),0,n-1),x1=Clamp((int)((b.max.x+128)*2),0,n-1);
            int y0=Clamp((int)((b.min.z+128)*2),0,n-1),y1=Clamp((int)((b.max.z+128)*2),0,n-1);
            Color32 fill=b.size.y>2.2f?new Color32(61,81,92,255):new Color32(44,61,73,255);
            for(int y=y0;y<=y1;y++)for(int x=x0;x<=x1;x++)pixels[y*n+x]=fill;
        }
        chart=new Texture2D(n,n,TextureFormat.RGBA32,false);
        chart.SetPixels32(pixels);chart.Apply(false,true);chart.filterMode=FilterMode.Bilinear;
    }
    void Radar(){
        if(depot)return;
        if(!chart)Chart();
        const float x=1086,y=47,w=160;
        RectInk(x-3,y-3,w+6,150,Ink);
        GUI.DrawTextureWithTexCoords(new Rect(x,y,w,120),chart,new Rect((pos.x+108)/256,(pos.z+113)/256,40f/256,30f/256));
        void Mark(Vector3 p,Color c,int size){
            Vector3 d=p-pos;
            if(Abs(d.x)>19||Abs(d.z)>14)return;
            Dot(x+80+d.x*4,y+60-d.z*4,size,c);
        }
        foreach(var s in nodes)if(!s.done&&s.type!=0&&s.type!=3&&s.type<8&&(s.type!=1||PhoneLive(s.id)))Mark(s.p,s.type==1||s.type==7?Jade:Gold,6);
        foreach(var m in mobs)if(m.hp>0)Mark(m.pos,Red,5);
        var old=GUI.matrix;GUIUtility.RotateAroundPivot(yaw,new Vector2(x+80,y+60));
        for(int j=0;j<5;j++)RectInk(x+79-j,y+53+2*j,2+j*2,2,Cream);
        GUI.matrix=old;
        TextAt("M     "+DistrictName(),1097,166,14,Muted,149);
        TextAt("С",1223,50,12,White,17);PinOnRadar();
    }
    void Hud(){
        if(mapHeld){Atlas58();return;}
        if(Hunting&&!mapHeld)DrawHunt();
        if(cameraOn&&!mapHeld){Viewfinder();return;}
        if(!Duo68){if(showRadar)Radar();GuideHud();if(!carrying&&!BossNear58())DrawCall();FeedHint();CarHint();}
        if(!Hunting&&!carrying)BossBar();
        Panel(27,25,287,68,true);
          if(!mapHeld){
              if(chain>1){Panel(27,101,127,40,true);Heading("×"+chain+"   /   "+(chain%3==0?"+18 душ":"Серия"),39,107,15,Jade,110);RectInk(31,137,119*chainTime/12,2,Jade);}
              if(Pending()>=0){Panel(160,101,154,36,true);TextAt("O     "+bands[Pending()]+" FM   +",173,105,16,Gold);}
          }
        TextAt(CeilToInt(hp)+"  /  "+baseHealth+"     •    H   ×"+meds+"     •    "+souls,43,29,17,Cream);
        RectInk(43,60,243,8,Ink);RectInk(43,60,243*hp/baseHealth,8,Red);
        RectInk(43,74,243*energy/MaxEnergy,4,Jade);
        for(int i=0;i<3;i++)if(cd[i]>0||clock<5){
            Panel(29+i*146,637,134,48,true);
            TextAt("ZXC"[i]+"   "+(cd[i]>0?CeilToInt(cd[i])+" c":Moves[hero,i]),42+i*146,646,16,Cream);
        }
        Panel(1018,635,228,47,true);
        TextAt(hero==2?(starDelay>0?"R    "+starDelay.ToString("F1")+" с":"R   Сюрикены"):reload>0?"Перезарядка":hero==1?(shortGun?"Веер   "+ammo+" / 2":"Луч   "+ammo+"%")+"   •   R":ammo+" / "+MaxAmmo+"    •    R",1034,640,16,Cream);
        int cells=hero==1&&!shortGun?20:hero==2?1:MaxAmmo;
        float portion=reload>0?1-reload/(shortGun?1.58f:.95f):hero==2?1-Clamp01(starDelay/2.4f):(float)ammo/MaxAmmo;
        for(int k=0;k<cells;k++)RectInk(1034+196f*k/cells,671,196f/cells-2,4,k<portion*cells?Accent:Tile);
        if(Duo68){DuoHud68();if(result68!=0)return;}else ActionPrompt();
        if(near!=null&&near.type==12&&near.id>=7){
            int index=near.id-7;
            RectInk(494,548,322,17,Ink);RectInk(496+318*(targetBand[index]-.114f),550,72,13,Jade);
            RectInk(495+318*Needle(index),546,4,21,jam>0?Red:White);
        }
        if(signalTime>0){Panel(328,497,661,45,true);TextAt(notice,344,505,16,Cream);}
        foreach(var m in mobs)if(m.hp>0&&!m.big){
            var v=cam.WorldToViewportPoint(m.pos+Vector3.up*(m.big?3:2.1f));
            if(v.z<=0||v.z>18)continue;
            float x=(v.x*Screen.width-(Screen.width-1280*GUI.matrix.m00)/2)/GUI.matrix.m00;
            float y=((1-v.y)*Screen.height-(Screen.height-720*GUI.matrix.m11)/2)/GUI.matrix.m11;
            if(m.mark>0){Dot(x,y-8,8,Jade);Dot(x,y-8,4,Ink);}
            RectInk(x-30,y,60,4,Ink);RectInk(x-30,y,60*m.hp/m.max,4,Red);
        }
        if(counterDelay>0)Heading("ЛКМ    Контрудар",563,403,17,Gold,180);
        float gap=4+Clamp01(fire*5)*5;
        RectInk(639,359,2,2,Cream);
        for(int sign=-1;sign<=1;sign+=2){
            RectInk(638+sign*(gap+2),359,4,1.6f,Cream);
            RectInk(639,358+sign*(gap+2),1.6f,4,Cream);
        }
        if(hero==1||reload>0){
            float fill=reload>0?1-reload/(shortGun?1.58f:.95f):(float)ammo/MaxAmmo;
            RectInk(605,381,70,5,Ink);
            RectInk(606,382,68*Clamp01(fill),3,reload>0?Gold:Jade);
        }
        if(FrameCount>0||phones==7&&stasis>0)TextAt(stasis>0?"Q    "+stasis.ToString("F1")+" с":"Q   Стоп-кадр   ×"+FrameCount,777,648,16,Jade,213);
        if(echoWait>0||echoLife>0)TextAt("4    Эхо   "+CeilToInt(Max(echoLife,echoWait)),494,648,17,Jade);
        foreach(var s in nodes)if(!s.done&&s.type==3&&(s.p-pos).magnitude<5){
            Panel(412,116,458,41,true);
            TextAt(s.fuse<0?"4   Заманить   +90   /   E у щитка   +35":"Выйди из круга!   "+s.fuse.ToString("F1")+" с",444,122,18,Gold);
        }
    }
    bool BossNear58(){
        foreach(var m in mobs)if(m.big&&m.hp>0&&(m.pos-pos).sqrMagnitude<=400&&m.duel.missed<=0)return true;
        return false;
    }
    bool pinOn;
    Vector3 pinAt;
    string pinTitle;
    static readonly Color lilac58=new Color(.83f,.68f,1);
    void SetPin(Vector3 p,string label){
        pinOn=true;pinAt=Flat(p);pinTitle=label;
    }
    void PinOnRadar(){
        if(!pinOn)return;
        Vector3 d=pinAt-Flat(pos);
        float zoom=Min(4,Min(69/Max(.01f,Abs(d.x)),49/Max(.01f,Abs(d.z))));
        float x=1166+d.x*zoom,y=107-d.z*zoom;
        Dot(x,y,15,Ink);Dot(x,y,11,Gold);Dot(x,y,5,Ink);
        Heading(pinTitle+"    "+CeilToInt(d.magnitude)+" м",1087,197,15,Gold,159);
    }
    void Atlas58(){
        Backdrop();
        Panel(256,40,773,645);
        Heading(Objective(),291,61,21,White,522);
        if(Button(showTasks?"Tab    Карта":"Tab    Задания",825,54,170,false,38))showTasks=!showTasks;
        CutPanel(38,40,206,645,PanelColor);
        TexturePanel(new Rect(47,54,183,594),.77f);
        Stamp(58,63,Accent);
        Heading("КИСАРАГИ",99,66,18,Cream,134);
        TextAt("ЛИНИЯ  03    •    03:17",57,111,14,Muted,168);
        RectInk(58,146,164,1,Muted);
        string[] labels={"Твоя позиция","Жители","Сигнал","Будка","Записка","Щиток","Депо","Реле моста","Письма Мио","Поручение","Метка"};
        Color[] hues={Red,Gold,Jade,Jade,White,Orange,Red,lilac58,lilac58,Gold,Gold};
        for(int i=0;i<labels.Length;i++){
            int y=176+34*i;
            Dot(69,y,16,hues[i]);Dot(69,y,i==0?4:11,Ink);
            if(i>0&&i<10)Heading(" Ж!ТЗЩДРМ+"[i].ToString(),64,y-9,11,hues[i],13);
            TextAt(labels[i],87,y-13,16,Cream,145);
        }
        TextAt("F1    Цель",58,536,15,Cream);TextAt("F4    Мини-карта",58,565,15,Muted);TextAt(bookHeld?"U    Вернуться":"M     Вернуться",58,615,16,Muted);
        CutPanel(1041,40,200,645,PanelColor);
        Heading("РАЙОН",1060,65,16,Accent);
        TextAt(DistrictName(),1060,100,18,Cream,162);
        TextAt("Жители     "+helpedCount+" / 5",1060,148,16,Jade,158);
        TextAt("Сигналы    "+completedCalls+" / 9",1060,180,16,Jade,158);
        TextAt("Доставки   "+FinishedErrands()+" / 2",1060,212,16,Jade,158);
        RectInk(1060,264,156,1,Tile);
        Heading("МАРШРУТ",1060,289,15,Accent);
        TextAt(pinOn?pinTitle:"Без метки",1060,321,18,Cream,155);
        if(pinOn)Heading(CeilToInt((pinAt-Flat(pos)).magnitude)+" м",1060,358,25,Gold);
        if(pinOn&&Button("Снять метку",1058,423,162,false,42)){Track=-1;pinOn=false;}
        TextAt(showTasks?"Tab    На карту":"ЛКМ    Отметить",1060,534,15,Cream);
        if(!showTasks)TextAt("ПКМ    Снять",1060,564,15,Cream);
        TextAt("Север    ↑",1060,621,15,Muted);
            if(showTasks){
                string[] titles={"Запитать два узла западного порта","Победить Смотрителя","Открыть камеру 12","Убить 6 врагов    /    "+kills,"Ответить на три звонка","Собрать фотоплёнку","Прочитать записку у перехода","Письма Мио    /    Последний журавль","Замкнуть три реле на мостах","N    Истории шести зданий",errandsText[0,errands[0]],errandsText[1,errands[1]],"Сторона А    /    "+route[courier],"Сигналы на улицах    /    "+completedCalls+" из 9","Победить Утопленника"};
                bool[] done={(flags&3)==3,(flags&8)!=0,(flags&4)!=0,kills>=6,phones==7,fullRoll,read,Paper(6),relays==7,relics==63&&readLetters==4095,errands[0]==3,errands[1]==3,courier==4,completedCalls==9,bellRelic};
                for(int i=0;i<titles.Length;i++){
                    int y=120+31*i;
                    var row=new Rect(291,y,690,30);
                    bool selectable=!done[i]||i==4&&Callback;
                    if(selectable&&(Hot(row)||Track==i))RectInk(291,y,690,30,Tile,edge58);
                    if(selectable&&Click(row))TrackGoal(i);
                    RectInk(294,y,29,29,Tile);
                    if(done[i]){
                        var old=GUI.matrix;
                        GUIUtility.RotateAroundPivot(45,new Vector2(307,y+19));RectInk(297,y+17,12,4,Jade);GUI.matrix=old;
                        GUIUtility.RotateAroundPivot(-48,new Vector2(307,y+19));RectInk(306,y+17,17,4,Jade);GUI.matrix=old;
                    }
                    TextAt(i==4&&Callback?"Линия 00    /    Вернуться на перекрёсток":titles[i],345,y-1,18,selectable?Cream:Muted,610);
                }
                TextAt("Выбери задание мышью, чтобы вести его на карте.",291,595,17,Jade);
                TextAt(bookHeld?"U    Вернуться в город":"Отпусти M, чтобы продолжить",291,619,16,Muted);
                return;
            }
            if(!chart)Chart();
            var area=new Rect(278,125,729,442);
            GUI.BeginGroup(area);area=new Rect(0,0,729,442);
            float z=Scale59,left=zoom59==0?342:364.5f-mapCenter.x*z,bottom=zoom59==0?313:221+mapCenter.y*z;
            GUI.DrawTextureWithTexCoords(area,chart,new Rect((128-left/z)/256,(128-(442-bottom)/z)/256,729/z/256,442/z/256));
            var cursor=Event.current.mousePosition;
            float best=18*18;
            string tip="";
            Vector3 atPoint=new Vector3(Clamp((cursor.x-left)/z,-85,89),0,Clamp((bottom-cursor.y)/z,-33,84));
            void Icon(Vector3 p,string t,int id){
                float x=left+p.x*z,y=bottom-p.z*z;
                float dist=(cursor-new Vector2(x,y)).sqrMagnitude;
                if(dist<best){best=dist;atPoint=p;tip=t;}
                Dot(x,y,18,Ink);Dot(x,y,15,hues[id]);Dot(x,y,12,Ink);
                Heading(" Ж!ТЗЩДРМ+"[id].ToString(),x-5,y-9,11,hues[id],13);
            }
            foreach(var s in nodes){
                if(s.done)continue;
                switch(s.type){
                    case 1:if(PhoneLive(s.id))Icon(s.p,Callback?"Линия 00":"Будка",3);break;
                    case 2:Icon(s.p,s.id==2?"Камера 12":s.id==0?"Щиток 01":"Щиток 02",5);break;
                    case 4:Icon(s.p,s.id==0?"Рэн":s.id==1?"Ая":"Исао",1);break;
                    case 5:Icon(s.p,"Депо",6);break;
                    case 6:Icon(s.p,"Записка",4);break;
                    case 7:var c=calls[s.id];Icon(s.p,c.seen?incidentNames[(int)c.kind]:"Сигнал",2);break;
                    case 12:if(s.id>=7)Icon(s.p,"Реле",7);else if(s.id<4&&(s.id==0||Paper(0)))Icon(s.p,"Письма Мио",8);break;
                    case 14:Icon(s.p,s.obj.name,9);break;
                }
            }
            if(carrying)Icon(feed[circuit],circuit==0?"Больница":"Диспетчерская",9);
            VenueLabels(left,bottom,z);
            float px=left+pos.x*z,py=bottom-pos.z*z;
            Spot(px,py,57,57,Fade(Red,.54f));Dot(px,py,15,Red);Dot(px,py,6,Cream);
            if(pinOn){
                float tx=left+pinAt.x*z,ty=bottom-pinAt.z*z;
                float length=Max(1,Vector2.Distance(new Vector2(px,py),new Vector2(tx,ty)));
                for(float step=12;step<length-9;step+=8)Dot(Lerp(px,tx,step/length),Lerp(py,ty,step/length),3,Gold);
                Dot(tx,ty,22,Gold);Dot(tx,ty,17,Ink);Dot(tx,ty,7,Gold);
            }
            if(area.Contains(cursor)){
                RectInk(cursor.x-10,cursor.y,21,1,White);RectInk(cursor.x,cursor.y-10,1,21,White);
                if(tip.Length>0){
                    float x=Min(cursor.x+18,516),y=Max(1,cursor.y-42);
                    CutPanel(x,y,210,35,Ink);TextAt(tip,x+10,y+5,16,Gold,188);
                }
                if(Event.current.type==EventType.MouseDown){
                    Track=-1;if(Event.current.button==0)SetPin(atPoint,tip.Length>0?tip:"Моя метка");
                    if(Event.current.button==1)pinOn=false;
                }
            }
            GUI.EndGroup();
            TextAt("Масштаб   "+(zoom59+1)+" / 3       Колесо   + / −       WASD   Сдвиг       Пробел   К героине",295,589,16,Cream,683);
            TextAt("Shift    Заведения      •      U    Журнал      •      Наведи курсор на значок для подсказки",295,628,15,Muted,682);
    }
}
