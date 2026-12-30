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
        RectInk(x,y,w,h-corner,c);
        for(int i=0;i<corner;i++)RectInk(x,y+h-corner+i,w-i-1,1,c);
    }
    void Panel(float x,float y,float w,float h,bool compact=false){
        CutPanel(x,y,w,h,compact?new Color(.035f,.072f,.096f,.89f):PanelColor);
        RectInk(x,y,compact?3:w,compact?h:2,Accent);
        if(!compact)RectInk(x+32,y+75,w-64,1,Tile);
    }
    bool Click(Rect r)=>GUI.Button(r,GUIContent.none,GUIStyle.none);
    bool Hot(Rect r)=>r.Contains(Event.current.mousePosition);
    void Heading(string s,float x,float y,int size,Color c,float width=600){
        type.fontStyle=FontStyle.Bold;
        TextAt(s,x,y,size,c,width);
        type.fontStyle=FontStyle.Normal;
    }
    void Departure(){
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
            RectInk(x,101,92,111,Tile);
            RectInk(x,101,92,1,Muted);
            type.alignment=TextAnchor.MiddleCenter;
            Heading("0317"[j].ToString(),x,76,96,White,92);
            type.alignment=TextAnchor.UpperLeft;
            RectInk(x,155,92,4,Ink);
        }
        RectInk(280,134,9,9,ac);RectInk(280,171,9,9,ac);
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
            RectInk(x+16,273,13,13,c);RectInk(x+19,276,7,7,Ink);
            CutPanel(x,302,166,82,active||Hot(hit)?Tile:PanelColor);
            RectInk(x,302,166,active?3:1,c);
            RectInk(x+12,319,22,22,c);Heading((j+1).ToString(),x+17,318,14,Ink);
            Heading(Names[j].ToUpper(),x+45,312,19,active?ac:White,120);
            TextAt(Roles[j],x+45,347,15,active?White:Muted,119);
            if(Click(hit)&&hero!=j)Select(j);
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
        TextAt(Hot(hunt)?"Перехват   /   3 цели на время. До 210 душ.":"4   Эхо отвлекает врагов. Нажми ещё раз для взрыва.",98,486,15,Gold,484);
        var play=new Rect(80,540,257,56);
        CutPanel(80,540,257,56,Hot(play)?ac:White);RectInk(80,540,4,56,ac);
        Heading("В ГОРОД",101,549,21,Ink);Heading("ENTER   ›",237,553,16,Ink);
        if(Click(play)){StartCity(false);return;}
        CutPanel(349,540,247,56,Hot(hunt)?Gold:new Color(.19f,.15f,.11f,.97f));
        RectInk(349,540,247,2,Gold);
        Heading("ПЕРЕХВАТ",365,550,20,Hot(hunt)?Ink:Gold);
        TextAt("ПРОБЕЛ",506,554,15,Hot(hunt)?Ink:White);
        if(Click(hunt)){StartCity(true);return;}
        if(Button("F2   Настройки",80,608,166,false,39)){fromStart=true;Menu(Page.Options);}
        if(Button("F3   Движения",255,608,166,previewMode!=0,39))CyclePreview();
        if(Button("Выйти",430,608,166,false,39))Application.Quit();
        TextAt("1 – 3    Выбор          ЛКМ    Вращать          Колесо    Зум",81,666,15,Muted);
        CutPanel(746,652,389,39,PanelColor);
        TextAt(previewMode==2?"Бег    /    F3    Стойка":previewMode==1?"Ходьба    /    F3    Бег":"ПКМ    Сброс ракурса     /     F3    Ходьба",764,659,15,White,364);
        TextAt("0.56",1193,659,15,Muted);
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
        return GUI.Button(rect,GUIContent.none,GUIStyle.none);
    }
    void OnGUI(){
        if(arc==null)return;
        if(type==null)type=new GUIStyle(GUI.skin.label){font=Font.CreateDynamicFontFromOSFont(new[]{"Segoe UI","Arial"},24),wordWrap=false};
        float k=Min(Screen.width/1280f,Screen.height/720f);
        GUI.matrix=Matrix4x4.TRS(new Vector3((Screen.width-k*1280)/2,(Screen.height-k*720)/2,0),Quaternion.identity,Vector3.one*k);
        if(page==Page.Read){DrawText();return;}
        if(page==Page.Play){Hud();return;}
        if(page==Page.Select){Departure();return;}
        RectInk(0,0,1280,720,new Color(.03f,.06f,.09f,.69f));
        Panel(188,63,904,592);
        TextAt("03:17   /   "+Names[hero]+"    •    УР. "+Level+"    •    "+souls+" ДУШ",226,88,22,White);
        if(page==Page.End){
            TextAt(won?"ПОЕЗД ОСТАНОВЛЕН":"ПЕТЛЯ ЗАМКНУЛАСЬ",225,183,43,White);
            TextAt("Убийства   "+kills+"    /    Тайники   "+looted.Count+"    /    Засады   "+wins,225,279,20,White);
            TextAt("Спасено жителей   "+helpedCount+"    /    Сигналы   "+completedCalls,225,332,19,Jade);
            if(Button(won?"Новая игра":"К переходу   /   сохранить прокачку",226,431,433))Begin(won);
            if(Button("К выбору героини",674,431,349))Main();
            return;
        }
        if(page==Page.Options){
            TextAt("ГРОМКОСТЬ",228,181,30,White);
            volume=GUI.HorizontalSlider(new Rect(232,270,553,32),volume,0,1);
            TextAt(RoundToInt(volume*100)+"%",821,254,22,White);
            TextAt("ЧУВСТВИТЕЛЬНОСТЬ МЫШИ",228,338,24,White);
            sensitivity=GUI.HorizontalSlider(new Rect(232,414,553,32),sensitivity,.25f,2f);
            TextAt(RoundToInt(sensitivity*100)+"%",821,398,22,White);
            if(Button("Назад",228,532,255))Menu(fromStart?Page.Select:Page.Pause);
            return;
        }
        if(Button("I   Инвентарь",228,154,187,page==Page.Bag))Menu(Page.Bag);
        if(Button("L   Развитие",430,154,181,page==Page.Stats))Menu(Page.Stats);
        if(Button("T   Кассеты",626,154,178,page==Page.Tapes))Menu(Page.Tapes);
        if(Button("Esc   В город",819,154,230))Menu(Page.Play);
        if(page==Page.Pause){
            TextAt(Objective(),230,243,24,White);
            TextAt("E   Осмотр    /    Q   Стоп-кадр    /    4   Эхо    /    M   Карта",230,300,18,White);
            TextAt("Shift   Бег    /    Пробел   Прыжок    /    V   Удар    /    H   Аптечка",230,338,18,White);
            if(Button("Настройки",230,425,270)){fromStart=false;Menu(Page.Options);}
            if(Button(returnConfirm?"Подтверди сброс прогресса":"К выбору героини",512,425,505)){
                if(returnConfirm)Main();else returnConfirm=true;
            }
        }else if(page==Page.Bag){
            TextAt("СНАРЯЖЕНИЕ",230,241,24,White);
            TextAt("Тайники  "+looted.Count+" / 17      Стоп-кадр  "+(phones==7&&!freezeSpent?"готов":"нет заряда")+"      Засады  "+wins,230,295,19,White);
            for(int j=0;j<3;j++)TextAt("ZXC"[j]+"   "+Moves[hero,j],230+j*248,359,20,White);
            for(int j=0;j<3;j++)if(photos[j])GUI.DrawTexture(new Rect(232+j*136,521,125,70),photos[j]);
            TextAt(route[courier],230,406,17,White);Journal();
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
                Panel(x,244,253,150,true);
                RectInk(x+16,267,221,41,Ink);
                for(int s=0;s<2;s++)RectInk(x+36+s*137,326,42,38,Gold);
                TextAt(new[]{"72 урона","Лечение при ударе","Стазис 3,5 с"}[j],x+28,273,16,White);
                if(Button(new[]{"Перегрузка","Обратная связь","Тихая зона"}[j],x,420,254,tape==j)&&echoLife<=0)tape=j;
            }
        }
        TextAt("КИСАРАГИ   •   ЛИНИЯ 03     /     03:17",230,588,16,White);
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
            RectInk(x+80+d.x*4-size*.5f,y+60-d.z*4-size*.5f,size,size,c);
        }
        foreach(var s in nodes)if(!s.done&&s.type!=0&&s.type!=3&&s.type!=8)Mark(s.p,s.type==1||s.type==7?Jade:Gold,6);
        foreach(var m in mobs)if(m.hp>0)Mark(m.pos,Red,5);
        var old=GUI.matrix;GUIUtility.RotateAroundPivot(yaw,new Vector2(x+80,y+60));
        for(int j=0;j<5;j++)RectInk(x+79-j,y+53+2*j,2+j*2,2,Cream);
        GUI.matrix=old;
        TextAt("M     КИСАРАГИ",1097,166,14,Muted,149);
        TextAt("С",1223,50,12,White,17);
    }
    void Hud(){
        if(huntTarget!=null&&!mapHeld)DrawHunt();
        if(cameraOn&&!mapHeld){Viewfinder();return;}
        if(!mapHeld){Radar();DrawCall();}
        Panel(27,25,287,68,true);
        TextAt(CeilToInt(hp)+"  /  "+baseHealth+"     •    H   ×"+meds+"     •    "+souls,43,29,17,Cream);
        RectInk(43,60,243,8,Ink);RectInk(43,60,243*hp/baseHealth,8,Red);
        RectInk(43,74,243*energy/MaxEnergy,4,Jade);
        for(int i=0;i<3;i++)if(cd[i]>0||clock<5){
            Panel(29+i*146,637,134,48,true);
            TextAt("ZXC"[i]+"   "+(cd[i]>0?CeilToInt(cd[i])+" c":Moves[hero,i]),42+i*146,646,16,Cream);
        }
        Panel(1018,635,228,47,true);
        TextAt(hero==2?"R   Сюрикены":reload>0?"Перезарядка":ammo+" / "+MaxAmmo+"    •    R",1034,644,16,Cream);
        if(near!=null){Panel(511,578,286,45,true);TextAt("E   "+Hint(near),531,585,17,Jade,252);}
        if(signalTime>0){Panel(328,497,661,45,true);TextAt(notice,344,505,16,Cream);}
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
            Panel(412,116,458,41,true);
            TextAt(s.fuse<0?"4   Заманить   +90   /   E у щитка   +35":"Выйди из круга!   "+s.fuse.ToString("F1")+" с",444,122,18,Gold);
        }
        if(mapHeld){
            Panel(256,40,773,645);
            TextAt(Objective(),291,61,21,White);
            if(Button(showTasks?"Tab    Карта":"Tab    Задания",825,54,170,false,38))showTasks=!showTasks;
            if(showTasks){
                string[] titles={"Запитать два узла западного порта","Победить Смотрителя","Открыть камеру 12","Убить 6 врагов    /    "+kills,"Ответить на три звонка","Собрать фотоплёнку","Прочитать записку у перехода"};
                bool[] done={(flags&3)==3,(flags&8)!=0,(flags&4)!=0,kills>=6,phones==7,fullRoll,read};
                for(int i=0;i<titles.Length;i++){
                    int y=123+63*i;
                    RectInk(294,y,29,29,Tile);
                    if(done[i]){
                        var old=GUI.matrix;
                        GUIUtility.RotateAroundPivot(45,new Vector2(307,y+19));RectInk(297,y+17,12,4,Jade);GUI.matrix=old;
                        GUIUtility.RotateAroundPivot(-48,new Vector2(307,y+19));RectInk(306,y+17,17,4,Jade);GUI.matrix=old;
                    }
                    TextAt(titles[i],345,y-2,20,White);
                }
                TextAt("Спасено жителей   "+helpedCount+" / 5      •      Сигналы   "+completedCalls+" / 9",291,579,18,Jade);
                TextAt("Отпусти M, чтобы продолжить",291,619,16,Muted);
                return;
            }
            if(!chart)Chart();
            GUI.DrawTextureWithTexCoords(new Rect(278,125,729,442),chart,new Rect((128-342/3.48f)/256,(128-129/3.48f)/256,729/3.48f/256,442/3.48f/256));
            foreach(var s in nodes)if(!s.done&&s.type!=0&&s.type!=3&&s.type!=8){
                float x=620+s.p.x*3.48f,y=438-s.p.z*3.48f;
                if(s.type==7){var c=calls[s.id];RectInk(x,y,9,9,Jade);if(c.seen)TextAt(incidentNames[(int)c.kind],x+12,y-8,14,Jade);continue;}
                RectInk(x,y,10,10,White);TextAt(new[]{"","Будка","Щиток","","Житель","Депо","Записка"}[s.type],x+12,y-8,14,White);
            }
            RectInk(620+pos.x*3.48f,438-pos.z*3.48f,13,13,Red);
            TextAt(route[courier],616,598,16,White);
            TextAt("Ты   •   красный      Сигналы   •   бирюза",290,598,16,White,307);
        }
    }
}