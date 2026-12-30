using UnityEngine;
using static UnityEngine.Mathf;

public partial class Night52 {
    static readonly string[] Venues={
        "Игровой зал",
        "Ветклиника",
        "Винил «Эхо»",
        "Прачечная",
        "Фотолаборатория",
        "Раменная"
    };
    static readonly string[] Chapters={
        "Последний кредит",
        "Бирка № 8",
        "Сторона Б",
        "Красный шарф",
        "Кадр 36",
        "Седьмая миска"
    };
    static readonly string[] Relics={
        "Жетон близнецов",
        "Полевая сумка",
        "Латунный медиатор",
        "Шарф курьера",
        "Тросик затвора",
        "Талон ночной смены"
    };
    static readonly string[] Bonuses={
        "Перезарядка способности Z на 2 с короче",
        "Аптечка восстанавливает ещё 10 ОЗ",
        "Способность C действует на 1 с дольше",
        "Максимум выносливости +12",
        "Перезарядка способности на X на 1 с короче",
        "За обычного врага ещё 3 души"
    };
    static readonly string[] Clues={
        "Крайний автомат",
        "Клетка № 8",
        "Проигрыватель",
        "Барабан с шарфом",
        "Ванночка с отпечатком",
        "Остывшая миска"
    };
    static readonly string[] Letters={
        "На обороте таблицы рекордов",
        "Рэн, я снова выбил наши инициалы. Вдвоём было проще. Ты держал рычаг, я бил по кнопкам. Жетон спрятал наверху в крайнем автомате под фиолетовой вывеской, у левой стены.",
        "Тетрадь техника",
        "После закрытия из зала опять доносился стук. Выдернул вилку. Стук продолжался. Потом понял, что мальчишка из подвала выстукивает комбинацию для второго игрока. Нашёл лом.",
        "Лист приёма",
        "Пёс из восьмой клетки отказывался идти с нами. Каждые несколько шагов оборачивался. Я отпустила поводок. Он потащил меня к автоматам через дорогу.",
        "Записка на бинте",
        "Из подвала вывели двоих. Мальчик обнял брата, а пёс наконец уснул. Моя сумка осталась за крайней левой клеткой, на ней ещё висит восьмой номер.",
        "Вкладыш в конверт",
        "На стороне А только шипение. Переверни. На стороне Б слышно, как отец настраивает гитару и ворчит на меня за раннее вступление. Ключ от студии на втором этаже я оставила в двери.",
        "Чек за ремонт",
        "Заменил иглу и ремень. Под правым проигрывателем нашёл латунный медиатор с выцарапанной буквой. Оставил под крышкой. Хозяйка просила не стирать шум перед первой песней.",
        "Объявление у двери",
        "Машинка с красным шарфом всё ещё крутится. Курьер занёс его сушиться и ушёл за девочкой на велостоянку. Обещал вернуться через семь минут.",
        "Список выдачи",
        "Отдал девочке сухую куртку и ключ от заднего выхода. Шарф брать не стала. Сказала, что папа по нему найдёт дорогу. Он в первом барабане справа.",
        "Заказ на проявку",
        "В тёмную комнату на втором этаже. Проявить все тридцать шесть. Даже засвеченные. На последнем, если присмотреться, в стекле трамвая видно того, кто держит камеру. У нас ни одной общей фотографии.",
        "Карандашом на полях",
        "Я вытянул тени. В отражении вы оба смеётесь. Снимок сохнет над столом. Тросик затвора положил под крайнюю левую ванночку, чтобы не потерять.",
        "Кухонный журнал",
        "Последний автобус привёз шестерых. Я поставил семь мисок. Они сказали, что водитель уже уехал. Через десять минут он вернулся за следующей группой.",
        "Талон с жирным пятном",
        "Каждый рейс он спрашивал, не остыл ли суп. Каждый раз я варил заново. Талон для него лежит под седьмой миской у левого края стойки. За последним автобусом больше никто не пришёл."
    };
    static readonly Vector3[] shops={
        new Vector3(-11,0,-13),new Vector3(11,0,-13),new Vector3(-11,0,-4),
        new Vector3(11,0,-4),new Vector3(-11,0,14),new Vector3(11,0,14)};
    static readonly float[] desk={-2.36f,-2.52f,1.98f,2.76f,.04f,-1.92f};
    static readonly Vector3[] luggage={
        new Vector3(3.43f,0,12),new Vector3(-3.38f,0,23.9f),new Vector3(3.54f,0,45.1f),new Vector3(-16.24f,0,34),
        new Vector3(19.46f,0,7),new Vector3(30,0,-18.7f),new Vector3(-29,0,-19.38f),new Vector3(56,0,32)};
    static readonly Vector3[] hiding={
        new Vector3(-2.44f,1.08f,3.22f),new Vector3(2.42f,.97f,-3.22f),new Vector3(2.4f,.95f,3.22f),
        new Vector3(-2.42f,1.03f,-3.22f),new Vector3(-2.44f,1.04f,3.22f),new Vector3(2.42f,1.03f,-3.22f)};
    int readLetters,relics,searched,chapter;
    int Venue(Vector3 p){
        for(int i=0;i<6;i++)if(Abs(p.x-shops[i].x)<4.03f&&Abs(p.z-shops[i].z)<4.42f)return i;
        return -1;
    }
    bool Indoors(Vector3 p)=>depot||Venue(p)>=0||Abs(Abs(p.x)-11)<3.95f&&(Abs(p.z-23)<4.4f||Abs(p.z-41)<4.4f);
    bool Own(int id)=>(relics&(1<<id))!=0;
    void Stairs(){
        for(int i=0;i<6;i+=2){
            float sign=i==2?-1:1;
            for(int j=0;j<=17;j++){
                float h=(Min(j,16)+1)*3.36f/17;
                var step=new GameObject(Venues[i]+" / ступень").AddComponent<BoxCollider>();
                step.center=shops[i]+new Vector3(sign*(j==17?2.98f:-2.17f+(j+.5f)*4.34f/17),h*.5f,-3.366f);
                step.size=new Vector3(j==17?1.62f:4.34f/17,h,1.846f);
            }
            var roof=new GameObject(Venues[i]+" / крыша").AddComponent<BoxCollider>();
            roof.center=shops[i]+Vector3.up*6.52f;roof.size=new Vector3(8,.26f,8.83f);
        }
    }
    void PlaceStories(bool fresh){
        if(fresh)readLetters=relics=searched=chapter=0;
        for(int i=0;i<6;i++){
            bool upper=i%2==0;
            Vector3 floor=shops[i]+Vector3.up*(upper?3.36f:0);
            if((readLetters&(1<<(2*i)))==0)AddSite(9,2*i,shops[i]+new Vector3(.32f,1.02f,3.10f));
            if((readLetters&(2<<(2*i)))==0)AddSite(9,2*i+1,floor+new Vector3(desk[i]+(upper?0:i==3?-.75f:.75f),.816f,upper?-1.38f:-1.97f));
            if(!Own(i))AddSite(10,i,floor+hiding[i]);
        }
        for(int i=0;i<8;i++)if((searched&(1<<i))==0)AddSite(11,i,luggage[i]+Vector3.up*.742f);
    }
    void StoryMarker(Site s,Vector3 at){
        var t=s.obj=new GameObject(Hint(s));t.transform.position=at;
        if(s.type==9){
            Detail(t.transform,Vector3.zero,new Vector3(.214f,.238f,.02f),Cream);
            for(int i=0;i<3;i++)Detail(t.transform,Vector3.up*(.052f-i*.043f),new Vector3(.14f,.011f,.023f),Ink);
        }else if(s.type==10){
            for(int i=0;i<4;i++){
                float a=i*PI/2;
                var bar=Detail(t.transform,new Vector3(Cos(a),Sin(a),0)*.087f,new Vector3(.033f,.18f,.035f),Jade);
                bar.transform.localRotation=Quaternion.Euler(0,0,i*90+45);
            }
        }else{
            Detail(t.transform,Vector3.zero,new Vector3(.208f,.07f,.221f),Gold);
            Detail(t.transform,Vector3.forward*.153f,new Vector3(.153f,.032f,.17f),Cream);
            for(int i=0;i<3;i++)Detail(t.transform,new Vector3(0,.02f,.123f+.037f*i),new Vector3(.115f,.011f,.016f),Ink);
        }
    }
    bool StoryReach(Site s){
        Vector3 spot=s.obj.transform.position;
        if(s.type!=11&&Venue(pos)!=(s.type==9?s.id/2:s.id))return false;
        if(Abs(spot.y-pos.y-1)>.93f||Flat(spot-pos).magnitude>(s.type==9?2.18f:s.type==10?1.94f:1.81f))return false;
        return !Physics.Linecast(pos+Vector3.up*1.48f,spot+Vector3.up*(s.type==9?.6f:.26f),1);
    }
    void TakeStory(Site s){
        Finish(s);
        int i=s.id;
        if(s.type==9){
            readLetters|=1<<i;chapter=i/2;Sound("click");OpenText(-2);return;
        }
        if(s.type==10){
            relics|=1<<i;if(i==3)energy=Min(MaxEnergy,energy+12);
            Tell(Relics[i]+"   /   "+Bonuses[i]);Sound("fork");return;
        }
        searched|=1<<i;Sound("mag");
        if(i%4==0){meds++;Tell("Аптечка   +1");}
        else if(i%4==2){hp=Min(baseHealth,hp+30);souls+=25;Tell("Паёк    /    до +30 ОЗ     +25 душ");}
        else{souls+=45;Tell("Кошелёк    /    +45 душ");}
    }
    void StoryBook(){
        RectInk(0,0,1280,720,new Color(.016f,.035f,.055f,.73f));Panel(122,76,1036,566);
        Heading((chapter+1).ToString("00")+"    /    "+Venues[chapter]+"     •     "+Chapters[chapter],161,100,24,White,845);
        TextAt("ПАУЗА    II",1011,103,16,Jade);
        for(int j=0;j<2;j++){
            int k=chapter*2+j;bool found=(readLetters&(1<<k))!=0;
            int x=162+j*506;
            Heading(found?Letters[k*2]:"Лист "+(j+1)+"    /    Не найден",x,190,20,found?Gold:Muted,432);
            type.wordWrap=true;type.fontSize=20;type.normal.textColor=found?White:Muted;
            GUI.Label(new Rect(x,241,431,201),found?Letters[2*k+1]:"Проверь стол и стойку.",type);
            type.wordWrap=false;
        }
        RectInk(638,186,1,242,Tile);
        RectInk(161,461,956,1,Tile);
        TextAt(Own(chapter)?Relics[chapter]+"    /    "+Bonuses[chapter]:"Находка ещё в здании. В записях есть подсказка.",161,485,19,Jade,950);
        if(Button("←   Назад",162,554,198))chapter=(chapter+5)%6;
        if(Button("Дальше   →",375,554,198))chapter=(chapter+1)%6;
        if(Button("E   Закрыть",905,554,208,true))CloseText();
    }
}

public partial class Night52 {
    System.Collections.IEnumerator ShopTest(){
        Begin(true);
        var errors="";
        for(int i=0;i<6;i+=2){
            float turn=i==2?-1:1;
            Warp(shops[i]+new Vector3(-3*turn,0,-3.36f));
            for(int j=0;j<100;j++){
                body.Move(new Vector3(.06f*turn,-.033f,0));
            }
            Debug.Log("Climb "+Venues[i]+" "+pos);
            if(pos.y<3.32f)errors+=" stairs"+i;
            for(int j=0;j<33;j++)body.Move(new Vector3(0,-.045f,.06f));
            if(pos.y<3.32f||pos.z<shops[i].z-2)errors+=" landing"+i;
            if(i==0){
                cam.transform.SetPositionAndRotation(pos+Vector3.up*1.52f,Quaternion.Euler(12,-36,0));
                arc.UpdateSigns(cam,pos);
                avatar.SetActive(false);yield return Frame("Arcade57");avatar.SetActive(true);
            }
        }
        foreach(var s in nodes){
            if(s.type<9||s.type>11)continue;
            bool ok=false;
            for(int k=0;k<32&&!ok;k++){
                var spot=s.obj.transform.position;
                var standing=Flat(spot)+Vector3.up*(spot.y>3?3.36f:0)+Quaternion.Euler(0,k*45,0)*Vector3.forward*(.67f+.35f*(k/8));
                if(Physics.CheckCapsule(standing+Vector3.up*.29f,standing+Vector3.up*1.42f,.23f,1))continue;
                Warp(standing);
                if(!Reach(s))continue;
                near=s;Interact();
                if(page==Page.Read){if(Time.timeScale!=0)errors+=" pause";CloseText();}
                ok=s.done;
            }
            if(!ok)errors+=" unreachable "+s.type+"/"+s.id;
        }
        if(errors!=""||searched!=255||readLetters!=4095||relics!=63){
            Debug.LogError("Shop regression "+errors+" "+searched+" "+readLetters+" "+relics);
            Application.Quit(2);yield break;
        }
        Debug.Log("SHOPS OK / 3 upper floors, 12 letters, six relics and eight bags");
        Main();Select(0);Menu(Page.Select);
    }
}
