using UnityEngine;
using System.Collections;

public partial class Night52 {
    readonly Vector3[] landmarks={new Vector3(0,8.94f,31.85f),new Vector3(0,3.54f,-19.5f),new Vector3(44.06f,7.2f,26)};
    readonly Vector3[] angles={new Vector3(0,0,18),new Vector3(0,0,-10),new Vector3(34,0,26)};
    readonly string[] subject={"Электричка","Ворота храма","Красный крест"};
    readonly Texture2D[] photos=new Texture2D[3];
    int courier,focus=-1;
    bool cameraOn,fullRoll;
    readonly string[] route={"Рэн   /   Магазин пластинок","Ая   /   Приёмный покой","Исао   /   Крытый рынок","Рэн   /   Магазин пластинок","Плеер Рэна   /   +5 ОЗ за аптечку"};
    readonly string[] speech={
        "Рэн   /   Мать спрятала голос брата на кассете. Отнесёшь Ае?",
        "Ая   /   Он очнулся. Найди его отца, Исао. Он на западном рынке.",
        "Исао   /   Два стука по батарее — значит, дома. Передай Рэну, что я иду.",
        "Рэн   /   Два раза… Я уже забыл этот звук. Плеер оставь себе."
    };
    readonly int[] errands=new int[2];
    readonly string[,] errandsText={
        {"Ая    /    Приёмный покой","Забрать бинты в аптеке","Вернуть бинты Ае","Чистая повязка"},
        {"Исао    /    Крытый рынок","Найти тетрадь в раменной","Отдать тетрадь Исао","Последний заказ"}
    };
    int FinishedErrands()=> (errands[0]==3?1:0)+(errands[1]==3?1:0);
    void OfferErrand(int i){
        if(errands[i]==0){
            errands[i]=1;
            var at=i==0?new Vector3(-8.85f,0,23):new Vector3(8.85f,0,14);
            Track=i+10;SetPin(at,i==0?"Бинты":"Тетрадь");
            var obj=new GameObject(i==0?"Бинты":"Тетрадь");obj.transform.position=at;
            var t=obj.transform;
            var s=new Site{p=at,id=i,type=14,obj=obj};
            nodes.Add(s);temporary.Add(obj);
            Detail(t,new Vector3(0,.09f,0),new Vector3(.46f,.16f,.56f),Cream);
            if(i==0){
                Detail(t,new Vector3(0,.25f,0),new Vector3(.46f,.19f,.56f),Cream);
                Detail(t,new Vector3(0,.35f,0),new Vector3(.09f,.02f,.33f),Red);
                Detail(t,new Vector3(0,.35f,0),new Vector3(.32f,.02f,.09f),Red);
            }else{
                Detail(t,new Vector3(0,.18f,0),new Vector3(.49f,.025f,.59f),Orange);
                Detail(t,new Vector3(-.18f,.2f,0),new Vector3(.032f,.027f,.59f),Ink);
            }
            s.ring=Ring(at,.54f,Gold,0);s.ring.transform.SetParent(t,true);
        }
        if(errands[i]==2){
            errands[i]=3;souls+=i==0?45:55;if(i==0)meds++;
            OpenText(-1,i==0?"Ая   /   Теперь хватит до утра. Эту аптечку возьми с собой.   +45 душ":"Исао   /   Вот он, адрес. Я ещё успею доставить ужин.   +55 душ");Sound("seal");return;
        }
        OpenText(-1,i==0?"Ая   /   В аптеке к западу от перехода остались бинты. Принесёшь упаковку?":"Исао   /   Я оставил тетрадь с адресами у входа в раменную. Найдёшь её?");
    }
    void TakeErrand(Site s){
        var npc=nodes.Find(w=>w.type==4&&w.id==s.id+1);
        if(npc!=null)SetPin(npc.p,s.id==0?"Ая":"Исао");
        Track=s.id+10;s.done=true;errands[s.id]=2;s.obj.SetActive(false);Sound("click");Tell(errandsText[s.id,2]);
    }
    void Talk(Site s){
        if(s.id>=1&&s.id<=2&&errands[s.id-1]!=3&&(s.id!=courier%3||courier==4||errands[s.id-1]==2)){OfferErrand(s.id-1);return;}
        if(courier==4||s.id!=courier%3){Tell(route[courier]);return;}
        OpenText(-1,speech[courier++]);
        souls+=courier==4?90:35;
        if(courier==4)meds++;
        Sound("click");
    }
    void CameraTick(){
        bool was=cameraOn;
        cameraOn=Input.GetKey(KeyCode.F)&&!depot;
        if(was&&!cameraOn&&focus>=0&&!depot)StartCoroutine(Photo(focus));
        focus=-1;
        if(!cameraOn)return;
        for(int i=0;i<3;i++){
            var v=cam.WorldToViewportPoint(landmarks[i]);
            if(v.z<=0||Flat(pos-angles[i]).magnitude>=(i==0?7:i==1?6.5f:6))continue;
            if(new Vector2((v.x-.5f)*1280,(v.y-.5f)*720).sqrMagnitude>106*106)continue;
            var direction=landmarks[i]-cam.transform.position;
            if(Physics.Raycast(cam.transform.position,direction.normalized,Mathf.Max(0,direction.magnitude-.42f),1))continue;
            focus=i;break;
        }
    }
    IEnumerator Photo(int i){
        yield return new WaitForEndOfFrame();
        int w=Screen.width,h=Screen.height;
        float scale=Mathf.Min(w/1280f,h/720f);
        int width=Mathf.RoundToInt(634*scale),height=Mathf.RoundToInt(354*scale);
        var t=new Texture2D(width,height,TextureFormat.RGB24,false);
        t.ReadPixels(new Rect((w-width)/2,(h-height)/2,width,height),0,0);
        t.Apply(false,true);StorePhoto(i,t);
    }
    void StorePhoto(int i,Texture2D t){
        if(photos[i])Destroy(photos[i]);photos[i]=t;Sound("click");
        if(!fullRoll&&photos[0]&&photos[1]&&photos[2]){
            fullRoll=true;souls+=90;Tell("Три кадра    /    +90 душ    •    Бег тратит на 25% меньше сил");
        }else Tell(subject[i]+"   /   Кадр в инвентаре");
    }
    void Viewfinder(){
        RectInk(318,179,644,2,Cream);RectInk(318,539,644,2,Cream);
        RectInk(318,179,2,360,Cream);RectInk(960,179,2,360,Cream);
        Panel(322,565,638,48,true);
        TextAt(focus>=0?"Отпусти F   /   "+subject[focus]:"Наведи на электричку, ворота храма или крест больницы",343,572,17,Gold);
    }
}
